import 'package:drift/drift.dart';
import 'package:bar_manager/core/constants/enums.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/shared/services/database_service.dart';
import 'package:bar_manager/shared/services/failure.dart';
import 'package:bar_manager/shared/services/historico_service.dart';
import 'package:bar_manager/features/estoque/domain/repositories/estoque_repository.dart';
import 'package:bar_manager/features/pedidos/domain/repositories/pedido_repository.dart';
import 'package:bar_manager/core/utils/money.dart';

class PedidoRepositoryImpl implements PedidoRepository {
  final DatabaseService _databaseService;
  final EstoqueRepository _estoqueRepository;
  final HistoricoService? _historico;

  PedidoRepositoryImpl(
    this._databaseService,
    this._estoqueRepository, [
    this._historico,
  ]);

  Future<Pedido> _getPedidoEmAndamento(int id) async {
    final pedido = await getPedidoById(id);
    if (pedido.status != PedidoStatus.emAndamento.value) {
      throw ValidationFailure(
        'Somente pedidos em andamento podem ser alterados.',
      );
    }
    return pedido;
  }

  Future<void> _ajustarDisponibilidadeCardapio(
    int produtoId,
    double delta,
  ) async {
    final rows =
        await _databaseService.db
            .customSelect(
              '''
      SELECT ic.id, ic.quantidade_disponivel
      FROM itens_cardapio ic
      JOIN cardapios c ON c.id = ic.cardapio_id
      JOIN caixa cx ON cx.status = 'aberto'
        AND c.data = SUBSTR(cx.data_abertura, 1, 10)
      WHERE c.ativo = 1 AND ic.produto_id = ?
      LIMIT 1
      ''',
              variables: [Variable.withInt(produtoId)],
            )
            .get();
    if (rows.isEmpty) {
      if (delta > 0) return;
      throw ValidationFailure(
        'Produto nÃ£o estÃ¡ disponÃ­vel no cardÃ¡pio do dia.',
      );
    }
    final atual = (rows.first.data['quantidade_disponivel'] as num).toDouble();
    final nova = atual + delta;
    if (nova < 0) {
      throw ValidationFailure(
        'Quantidade indisponÃ­vel no cardÃ¡pio. Restam ${atual.toInt()} unidade(s).',
      );
    }
    await _databaseService.db.customUpdate(
      'UPDATE itens_cardapio SET quantidade_disponivel = ?, updated_at = ? WHERE id = ?',
      variables: [
        Variable.withReal(nova),
        Variable.withDateTime(DateTime.now()),
        Variable.withInt(rows.first.read<int>('id')),
      ],
      updates: {_databaseService.db.itensCardapio},
    );
  }

  Future<double> _recalcularTotal(int pedidoId) async {
    final row =
        await _databaseService.db
            .customSelect(
              'SELECT COALESCE(SUM(subtotal), 0) AS total '
              'FROM itens_pedido WHERE pedido_id = ?',
              variables: [Variable.withInt(pedidoId)],
            )
            .getSingle();
    final total = (row.data['total'] as num).toDouble();
    await _databaseService.pedidos
        .filter((f) => f.id.equals(pedidoId))
        .update((c) => c(valorTotal: Value(total)));
    return total;
  }

  Future<double> _custoAtivoDoItem(int itemPedidoId) async {
    final row = await _databaseService.db.customSelect(
      '''
      SELECT COALESCE(
        SUM((quantidade_consumida - quantidade_devolvida) * custo_unitario_snapshot),
        0
      ) AS custo_total,
      COALESCE(SUM(quantidade_consumida - quantidade_devolvida), 0) AS quantidade
      FROM alocacoes_lote_pedido
      WHERE item_pedido_id = ?
        AND quantidade_consumida > quantidade_devolvida
      ''',
      variables: [Variable.withInt(itemPedidoId)],
      readsFrom: {_databaseService.db.alocacoesLotePedido},
    ).getSingle();
    final quantidade = (row.data['quantidade'] as num).toDouble();
    if (quantidade <= 0) return 0;
    final custoTotal = (row.data['custo_total'] as num).toDouble();
    return double.parse((custoTotal / quantidade).toStringAsFixed(6));
  }

  @override
  Future<List<Pedido>> getPedidos({String? status}) async {
    try {
      if (status != null) {
        return await _databaseService.pedidos
            .filter((f) => f.status.equals(status))
            .get();
      }
      return await _databaseService.pedidos.get();
    } catch (e) {
      throw DatabaseFailure('Erro ao buscar pedidos', exception: e);
    }
  }

  @override
  Future<List<Pedido>> getPedidosByDate(String data, {String? status}) async {
    try {
      final statusClause = status == null ? '' : 'AND p.status = ?';
      final rows =
          await _databaseService.db
              .customSelect(
                '''
        SELECT p.*
        FROM pedidos p
        LEFT JOIN caixa c ON c.id = p.caixa_id
        WHERE (
          SUBSTR(c.data_abertura, 1, 10) = ?
          OR (
            p.caixa_id IS NULL
            AND SUBSTR(p.data_abertura, 1, 10) = ?
          )
        )
        $statusClause
        ORDER BY p.data_abertura DESC, p.id DESC
        ''',
                variables: [
                  Variable.withString(data),
                  Variable.withString(data),
                  if (status != null) Variable.withString(status),
                ],
                readsFrom: {
                  _databaseService.db.pedidos,
                  _databaseService.db.caixa,
                },
              )
              .get();
      return rows
          .map((row) => _databaseService.db.pedidos.map(row.data))
          .toList();
    } catch (e) {
      throw DatabaseFailure('Erro ao buscar pedidos por data', exception: e);
    }
  }

  @override
  Future<Pedido> getPedidoById(int id) async {
    try {
      final result =
          await _databaseService.pedidos.filter((f) => f.id.equals(id)).get();
      if (result.isEmpty) throw NotFoundFailure('Pedido nÃ£o encontrado');
      return result.first;
    } on NotFoundFailure {
      rethrow;
    } catch (e) {
      throw DatabaseFailure('Erro ao buscar pedido', exception: e);
    }
  }

  @override
  Future<List<ItensPedidoData>> getItensByPedidoId(int pedidoId) async {
    try {
      return await _databaseService.itensPedido
          .filter((f) => f.pedidoId.id.equals(pedidoId))
          .get();
    } catch (e) {
      throw DatabaseFailure('Erro ao buscar itens do pedido', exception: e);
    }
  }

  @override
  Future<Pedido> createPedido({
    String? mesa,
    required String dataAbertura,
    String? observacoes,
  }) async {
    try {
      final caixas =
          await _databaseService.caixa
              .filter((f) => f.status.equals(CaixaStatus.aberto.value))
              .get();
      if (caixas.isEmpty) {
        throw ValidationFailure(
          'Abra o caixa e inicie o dia antes de criar pedidos.',
        );
      }
      final id = await _databaseService.pedidos.create(
        (c) => c(
          mesa: Value(mesa),
          status: PedidoStatus.emAndamento.value,
          valorTotal: Value(0),
          dataAbertura: dataAbertura,
          observacoes: Value(observacoes),
          caixaId: Value(caixas.first.id),
        ),
      );
      await _historico?.registrar(
        entidade: 'Pedido',
        entidadeId: id,
        acao: HistoricoAcao.criar,
        dadosNovos: {'mesa': mesa, 'dataAbertura': dataAbertura},
      );
      return await getPedidoById(id);
    } on Failure {
      rethrow;
    } catch (e) {
      throw DatabaseFailure('Erro ao criar pedido', exception: e);
    }
  }

  @override
  Future<Pedido> createPedidoComItens({
    String? mesa,
    required String dataAbertura,
    String? observacoes,
    required Map<int, double> quantidadesPorProduto,
  }) async {
    try {
      return await _databaseService.db.transaction(() async {
        final pedido = await createPedido(
          mesa: mesa,
          dataAbertura: dataAbertura,
          observacoes: observacoes,
        );
        for (final entry in quantidadesPorProduto.entries) {
          await _addItemInterno(pedido.id, entry.key, entry.value);
        }
        await _recalcularTotal(pedido.id);
        return getPedidoById(pedido.id);
      });
    } on Failure {
      rethrow;
    } catch (e) {
      throw DatabaseFailure('Erro ao criar pedido', exception: e);
    }
  }

  @override
  Future<ItensPedidoData> addItemToPedido(
    int pedidoId,
    int produtoId,
    double quantidade,
    double precoUnitario,
  ) async {
    try {
      return await _databaseService.db.transaction(() async {
        await _getPedidoEmAndamento(pedidoId);
        final item = await _addItemInterno(pedidoId, produtoId, quantidade);
        await _recalcularTotal(pedidoId);
        return item;
      });
    } on Failure {
      rethrow;
    } catch (e) {
      throw DatabaseFailure('Erro ao adicionar item ao pedido', exception: e);
    }
  }

  @override
  Future<List<ItensPedidoData>> addItensToPedido(
    int pedidoId,
    Map<int, double> quantidadesPorProduto,
  ) async {
    if (quantidadesPorProduto.isEmpty) return const [];
    try {
      return await _databaseService.db.transaction(() async {
        await _getPedidoEmAndamento(pedidoId);
        final itens = <ItensPedidoData>[];
        for (final entry in quantidadesPorProduto.entries) {
          itens.add(await _addItemInterno(pedidoId, entry.key, entry.value));
        }
        await _recalcularTotal(pedidoId);
        return itens;
      });
    } on Failure {
      rethrow;
    } catch (e) {
      throw DatabaseFailure('Erro ao adicionar itens ao pedido', exception: e);
    }
  }

  Future<ItensPedidoData> _addItemInterno(
    int pedidoId,
    int produtoId,
    double quantidade,
  ) async {
    if (!quantidade.isFinite ||
        quantidade <= 0 ||
        quantidade != quantidade.truncateToDouble()) {
      throw ValidationFailure(
        'A quantidade deve ser um nÃºmero inteiro positivo.',
      );
    }
    final produtos =
        await _databaseService.db
            .customSelect(
              '''
      SELECT p.nome, p.tipo, p.preco, p.preco_custo, p.markup_percentual,
             c.nome AS categoria_nome
      FROM produtos p
      JOIN categorias c ON c.id = p.categoria_id
      WHERE p.id = ? AND p.ativo = 1
      ''',
              variables: [Variable.withInt(produtoId)],
            )
            .get();
    if (produtos.isEmpty) {
      throw ValidationFailure('Produto indisponÃ­vel.');
    }

    final snapshot = produtos.first;
    final nome = snapshot.read<String>('nome');
    final categoria = snapshot.read<String>('categoria_nome');
    final tipo = snapshot.read<String>('tipo');
    final preco = Money.normalize((snapshot.data['preco'] as num).toDouble());
    final markup = Money.normalize(
      (snapshot.data['markup_percentual'] as num).toDouble(),
    );

    await _ajustarDisponibilidadeCardapio(produtoId, -quantidade);
    final consumo = await _estoqueRepository.consumirFifoParaPedido(
      produtoId,
      quantidade,
      pedidoId,
    );
    final custo = double.parse(
      consumo.custoUnitarioMedio.toStringAsFixed(6),
    );

    final equivalentes =
        await _databaseService.db
            .customSelect(
              '''
      SELECT * FROM itens_pedido
      WHERE pedido_id = ? AND produto_id = ? AND preco_unitario = ?
        AND custo_unitario_snapshot = ? AND produto_nome_snapshot = ?
        AND categoria_nome_snapshot = ? AND produto_tipo_snapshot = ?
        AND markup_snapshot = ? AND observacao IS NULL
      LIMIT 1
      ''',
              variables: [
                Variable.withInt(pedidoId),
                Variable.withInt(produtoId),
                Variable.withReal(preco),
                Variable.withReal(custo),
                Variable.withString(nome),
                Variable.withString(categoria),
                Variable.withString(tipo),
                Variable.withReal(markup),
              ],
              readsFrom: {_databaseService.db.itensPedido},
            )
            .get();

    late final int itemId;
    if (equivalentes.isNotEmpty) {
      final existente = _databaseService.db.itensPedido.map(
        equivalentes.first.data,
      );
      final novaQuantidade = existente.quantidade + quantidade;
      await _databaseService.itensPedido
          .filter((f) => f.id.equals(existente.id))
          .update(
            (c) => c(
              quantidade: Value(novaQuantidade),
              subtotal: Value(Money.normalize(novaQuantidade * preco)),
            ),
          );
      itemId = existente.id;
    } else {
      itemId = await _databaseService.itensPedido.create(
        (c) => c(
          pedidoId: pedidoId,
          produtoId: produtoId,
          quantidade: quantidade,
          precoUnitario: preco,
          subtotal: Money.normalize(quantidade * preco),
          produtoNomeSnapshot: Value(nome),
          categoriaNomeSnapshot: Value(categoria),
          produtoTipoSnapshot: Value(tipo),
          custoUnitarioSnapshot: Value(custo),
          markupSnapshot: Value(markup),
        ),
      );
    }

    await _estoqueRepository.vincularConsumoAoItem(
      itemPedidoId: itemId,
      pedidoId: pedidoId,
      produtoId: produtoId,
      consumo: consumo,
    );

    await _historico?.registrar(
      entidade: 'Pedido',
      entidadeId: pedidoId,
      acao: HistoricoAcao.atualizar,
      dadosNovos: {
        'acao': 'addItem',
        'produtoId': produtoId,
        'quantidade': quantidade,
        'consolidado': equivalentes.isNotEmpty,
      },
    );
    return (await _databaseService.itensPedido
            .filter((f) => f.id.equals(itemId))
            .get())
        .first;
  }

  @override
  Future<Pedido> finalizarPedido(
    int id,
    String dataFechamento,
    double valorTotal, {
    String? tipoPagamento,
    double receitaPix = 0,
    double receitaCartao = 0,
    double receitaDinheiro = 0,
    double troco = 0,
    double desconto = 0,
  }) async {
    try {
      return await _databaseService.db.transaction(() async {
        final pedido = await _getPedidoEmAndamento(id);
        final totalBruto = await _recalcularTotal(id);
        if (totalBruto <= 0) {
          throw ValidationFailure('Adicione pelo menos um item ao pedido.');
        }
        desconto = Money.normalize(desconto);
        if (!desconto.isFinite || desconto < 0 || desconto > totalBruto) {
          throw ValidationFailure(
            'O desconto deve estar entre zero e o total do pedido.',
          );
        }
        final totalCalculado = Money.normalize(totalBruto - desconto);
        if ([
          receitaPix,
          receitaCartao,
          receitaDinheiro,
          troco,
        ].any((valor) => !valor.isFinite || valor < 0)) {
          throw ValidationFailure(
            'Valores de pagamento nÃ£o podem ser negativos.',
          );
        }
        receitaPix = Money.normalize(receitaPix);
        receitaCartao = Money.normalize(receitaCartao);
        receitaDinheiro = Money.normalize(receitaDinheiro);
        troco = Money.normalize(troco);
        if (troco > receitaDinheiro) {
          throw ValidationFailure(
            'O troco nÃ£o pode ser maior que o dinheiro recebido.',
          );
        }
        final tipoNormalizado = switch (tipoPagamento?.trim().toLowerCase()) {
          'pix' => 'Pix',
          'cartÃ£o' || 'cartao' => 'CartÃ£o',
          'dinheiro' => 'Dinheiro',
          'misto' => 'Misto',
          _ => null,
        };
        if (tipoNormalizado == null) {
          throw ValidationFailure('Selecione uma forma de pagamento vÃ¡lida.');
        }
        final recebidoLiquido =
            Money.fromDouble(receitaPix) +
            Money.fromDouble(receitaCartao) +
            Money.fromDouble(receitaDinheiro) -
            Money.fromDouble(troco);
        if (recebidoLiquido.cents != Money.fromDouble(totalCalculado).cents) {
          throw ValidationFailure(
            'A soma dos pagamentos, descontado o troco, deve ser igual ao total.',
          );
        }
        final fontesUsadas =
            [
              receitaPix,
              receitaCartao,
              receitaDinheiro,
            ].where((valor) => valor > 0).length;
        if (totalCalculado > 0 &&
            tipoNormalizado == 'Pix' &&
            (receitaPix != totalCalculado || fontesUsadas != 1 || troco != 0)) {
          throw ValidationFailure('O pagamento Pix deve cobrir todo o total.');
        }
        if (totalCalculado > 0 &&
            tipoNormalizado == 'CartÃ£o' &&
            (receitaCartao != totalCalculado ||
                fontesUsadas != 1 ||
                troco != 0)) {
          throw ValidationFailure(
            'O pagamento em cartÃ£o deve cobrir todo o total.',
          );
        }
        if (totalCalculado > 0 &&
            tipoNormalizado == 'Dinheiro' &&
            (receitaDinheiro - troco != totalCalculado ||
                receitaPix != 0 ||
                receitaCartao != 0)) {
          throw ValidationFailure(
            'Informe corretamente o dinheiro recebido e o troco.',
          );
        }
        if (totalCalculado > 0 &&
            tipoNormalizado == 'Misto' &&
            fontesUsadas < 2) {
          throw ValidationFailure(
            'O pagamento misto deve usar pelo menos duas formas.',
          );
        }
        final caixas =
            await _databaseService.caixa
                .filter((f) => f.status.equals(CaixaStatus.aberto.value))
                .get();
        if (caixas.isEmpty) {
          throw ValidationFailure(
            'NÃ£o hÃ¡ caixa aberto para finalizar a venda.',
          );
        }
        if (pedido.caixaId != null && pedido.caixaId != caixas.first.id) {
          throw ValidationFailure(
            'Este pedido pertence a outro dia operacional.',
          );
        }
        await _databaseService.pedidos
            .filter((f) => f.id.equals(id))
            .update(
              (c) => c(
                status: Value(PedidoStatus.finalizado.value),
                dataFechamento: Value(dataFechamento),
                valorTotal: Value(totalCalculado),
                desconto: Value(desconto),
                tipoPagamento: Value(tipoNormalizado),
                receitaPix: Value(receitaPix),
                receitaCartao: Value(receitaCartao),
                receitaDinheiro: Value(receitaDinheiro),
                troco: Value(troco),
                caixaId: Value(caixas.first.id),
              ),
            );

        await _historico?.registrar(
          entidade: 'Pedido',
          entidadeId: id,
          acao: HistoricoAcao.finalizar,
          dadosNovos: {
            'valorBruto': totalBruto,
            'desconto': desconto,
            'valorTotal': totalCalculado,
            'tipoPagamento': tipoNormalizado,
          },
        );

        return await getPedidoById(id);
      });
    } on NotFoundFailure {
      rethrow;
    } on Failure {
      rethrow;
    } catch (e) {
      throw DatabaseFailure('Erro ao finalizar pedido', exception: e);
    }
  }

  @override
  Future<Pedido> cancelarPedido(int id, String dataFechamento) async {
    try {
      await _databaseService.db.transaction(() async {
        await _getPedidoEmAndamento(id);
        await _databaseService.pedidos
            .filter((f) => f.id.equals(id))
            .update(
              (c) => c(
                status: Value(PedidoStatus.cancelado.value),
                dataFechamento: Value(dataFechamento),
              ),
            );

        await _historico?.registrar(
          entidade: 'Pedido',
          entidadeId: id,
          acao: HistoricoAcao.cancelar,
        );

        final itens =
            await _databaseService.itensPedido
                .filter((f) => f.pedidoId.id.equals(id))
                .get();
        for (final item in itens) {
          await _estoqueRepository.devolverConsumoDoItem(
            itemPedidoId: item.id,
            pedidoId: id,
            produtoId: item.produtoId,
            quantidade: item.quantidade,
            observacao: 'Cancelamento Pedido #$id',
          );
          await _ajustarDisponibilidadeCardapio(
            item.produtoId,
            item.quantidade,
          );
        }
      });

      return await getPedidoById(id);
    } on NotFoundFailure {
      rethrow;
    } on Failure {
      rethrow;
    } catch (e) {
      throw DatabaseFailure('Erro ao cancelar pedido', exception: e);
    }
  }

  @override
  Future<void> removeItemFromPedido(int itemId, int pedidoId) async {
    try {
      await _databaseService.db.transaction(() async {
        await _getPedidoEmAndamento(pedidoId);
        final itens =
            await _databaseService.itensPedido
                .filter((f) => f.id.equals(itemId))
                .get();
        if (itens.isEmpty) throw NotFoundFailure('Item nÃ£o encontrado');
        final item = itens.first;
        if (item.pedidoId != pedidoId) {
          throw const ValidationFailure(
            'Este item nÃ£o pertence ao pedido informado.',
          );
        }

        await _estoqueRepository.devolverConsumoDoItem(
          itemPedidoId: item.id,
          pedidoId: pedidoId,
          produtoId: item.produtoId,
          quantidade: item.quantidade,
          observacao: 'RemoÃ§Ã£o de item do Pedido #$pedidoId',
        );
        await _ajustarDisponibilidadeCardapio(item.produtoId, item.quantidade);

        await _databaseService.itensPedido
            .filter((f) => f.id.equals(itemId))
            .delete();

        await _recalcularTotal(pedidoId);

        await _historico?.registrar(
          entidade: 'Pedido',
          entidadeId: pedidoId,
          acao: HistoricoAcao.atualizar,
          dadosNovos: {
            'acao': 'removeItem',
            'itemId': itemId,
            'produtoId': item.produtoId,
            'subtotal': item.subtotal,
          },
        );
      });
    } on NotFoundFailure {
      rethrow;
    } on Failure {
      rethrow;
    } catch (e) {
      throw DatabaseFailure('Erro ao remover item do pedido', exception: e);
    }
  }

  @override
  Future<void> updateItemQuantidade(
    int itemId,
    int pedidoId,
    double novaQuantidade,
    double precoUnitario,
  ) async {
    try {
      await _databaseService.db.transaction(() async {
        await _getPedidoEmAndamento(pedidoId);
        if (!novaQuantidade.isFinite ||
            novaQuantidade <= 0 ||
            novaQuantidade != novaQuantidade.truncateToDouble()) {
          throw ValidationFailure(
            'A quantidade deve ser um nÃºmero inteiro positivo.',
          );
        }
        final itens =
            await _databaseService.itensPedido
                .filter((f) => f.id.equals(itemId))
                .get();
        if (itens.isEmpty) throw NotFoundFailure('Item nÃ£o encontrado');
        final item = itens.first;
        if (item.pedidoId != pedidoId) {
          throw const ValidationFailure(
            'Este item nÃ£o pertence ao pedido informado.',
          );
        }

        final diff = novaQuantidade - item.quantidade;

        if (diff > 0) {
          final produtos =
              await _databaseService.produtos
                  .filter((produto) => produto.id.equals(item.produtoId))
                  .get();
          if (produtos.isEmpty || !produtos.first.ativo) {
            throw const ValidationFailure(
              'O produto estÃ¡ inativo. VocÃª pode reduzir ou remover o item, mas nÃ£o aumentar sua quantidade.',
            );
          }
          await _ajustarDisponibilidadeCardapio(item.produtoId, -diff);
          final consumo = await _estoqueRepository.consumirFifoParaPedido(
            item.produtoId,
            diff,
            pedidoId,
          );
          await _estoqueRepository.vincularConsumoAoItem(
            itemPedidoId: item.id,
            pedidoId: pedidoId,
            produtoId: item.produtoId,
            consumo: consumo,
          );
        } else if (diff < 0) {
          await _estoqueRepository.devolverConsumoDoItem(
            itemPedidoId: item.id,
            pedidoId: pedidoId,
            produtoId: item.produtoId,
            quantidade: diff.abs(),
            observacao: 'AtualizaÃ§Ã£o de quantidade do Pedido #$pedidoId',
          );
          await _ajustarDisponibilidadeCardapio(item.produtoId, diff.abs());
        }

        final novoSubtotal = Money.normalize(
          novaQuantidade * item.precoUnitario,
        );
        final novoCusto = await _custoAtivoDoItem(item.id);
        await _databaseService.itensPedido
            .filter((f) => f.id.equals(itemId))
            .update(
              (c) => c(
                quantidade: Value(novaQuantidade),
                precoUnitario: Value(item.precoUnitario),
                subtotal: Value(novoSubtotal),
                custoUnitarioSnapshot: Value(novoCusto),
              ),
            );

        await _recalcularTotal(pedidoId);

        await _historico?.registrar(
          entidade: 'Pedido',
          entidadeId: pedidoId,
          acao: HistoricoAcao.atualizar,
          dadosNovos: {
            'acao': 'updateItemQuantidade',
            'itemId': itemId,
            'novaQuantidade': novaQuantidade,
            'novoSubtotal': novoSubtotal,
          },
        );
      });
    } on NotFoundFailure {
      rethrow;
    } on Failure {
      rethrow;
    } catch (e) {
      throw DatabaseFailure(
        'Erro ao atualizar quantidade do item',
        exception: e,
      );
    }
  }

  @override
  Future<Pedido> estornarPedido(int id, String dataEstorno) async {
    try {
      return await _databaseService.db.transaction(() async {
        final pedido = await getPedidoById(id);
        if (pedido.status != PedidoStatus.finalizado.value) {
          throw ValidationFailure(
            'Somente pedidos finalizados podem ser estornados.',
          );
        }
        if (pedido.caixaId != null) {
          final caixas =
              await _databaseService.caixa
                  .filter((f) => f.id.equals(pedido.caixaId!))
                  .filter((f) => f.status.equals(CaixaStatus.aberto.value))
                  .get();
          if (caixas.isEmpty) {
            throw ValidationFailure(
              'O estorno sÃ³ pode ser feito antes de fechar o dia operacional.',
            );
          }
        }
        final itens = await getItensByPedidoId(id);
        for (final item in itens) {
          await _estoqueRepository.devolverConsumoDoItem(
            itemPedidoId: item.id,
            pedidoId: id,
            produtoId: item.produtoId,
            quantidade: item.quantidade,
            observacao: 'Estorno do Pedido #$id',
          );
          await _ajustarDisponibilidadeCardapio(
            item.produtoId,
            item.quantidade,
          );
        }
        await _databaseService.pedidos
            .filter((f) => f.id.equals(id))
            .update(
              (c) => c(
                status: Value(PedidoStatus.estornado.value),
                dataFechamento: Value(dataEstorno),
                updatedAt: Value(DateTime.now()),
              ),
            );
        await _historico?.registrar(
          entidade: 'Pedido',
          entidadeId: id,
          acao: HistoricoAcao.estornar,
          dadosAnteriores: {'status': PedidoStatus.finalizado.value},
          dadosNovos: {'status': PedidoStatus.estornado.value},
        );
        return getPedidoById(id);
      });
    } on Failure {
      rethrow;
    } catch (e) {
      throw DatabaseFailure('Erro ao estornar pedido', exception: e);
    }
  }

  @override
  Future<void> deletePedido(int id) async {
    try {
      await _databaseService.db.transaction(() async {
        final pedido = await getPedidoById(id);
        final itens =
            await _databaseService.itensPedido
                .filter((f) => f.pedidoId.id.equals(id))
                .get();
        if (itens.isNotEmpty ||
            pedido.status != PedidoStatus.emAndamento.value) {
          throw ValidationFailure(
            'Pedidos que jÃ¡ tiveram operaÃ§Ã£o devem permanecer no histÃ³rico.',
          );
        }
        await _databaseService.pedidos.filter((f) => f.id.equals(id)).delete();

        await _historico?.registrar(
          entidade: 'Pedido',
          entidadeId: id,
          acao: HistoricoAcao.deletar,
          dadosAnteriores: {
            'mesa': pedido.mesa,
            'valorTotal': pedido.valorTotal,
            'status': pedido.status,
          },
        );
      });
    } on Failure {
      rethrow;
    } catch (e) {
      throw DatabaseFailure('Erro ao deletar pedido', exception: e);
    }
  }
}

