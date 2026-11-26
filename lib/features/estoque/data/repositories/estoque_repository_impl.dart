import 'package:drift/drift.dart';
import 'package:bar_manager/core/constants/enums.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/shared/services/database_service.dart';
import 'package:bar_manager/shared/services/failure.dart';
import 'package:bar_manager/features/estoque/domain/repositories/estoque_repository.dart';

class EstoqueRepositoryImpl implements EstoqueRepository {
  final DatabaseService _databaseService;

  EstoqueRepositoryImpl(this._databaseService);

  @override
  Future<List<EstoqueData>> getEstoques() async {
    try {
      return await _databaseService.estoque.get();
    } catch (e) {
      throw DatabaseFailure('Erro ao buscar estoques', exception: e);
    }
  }

  @override
  Future<EstoqueData?> getEstoqueByProdutoId(int produtoId) async {
    try {
      final result =
          await _databaseService.estoque
              .filter((f) => f.produtoId.id.equals(produtoId))
              .get();
      return result.isNotEmpty ? result.first : null;
    } catch (e) {
      throw DatabaseFailure('Erro ao buscar estoque do produto', exception: e);
    }
  }

  @override
  Future<List<MovimentacoesEstoqueData>> getMovimentacoes(int produtoId) async {
    try {
      return (_databaseService.db.select(
              _databaseService.db.movimentacoesEstoque,
            )
            ..where((movimento) => movimento.produtoId.equals(produtoId))
            ..orderBy([
              (movimento) => OrderingTerm.desc(movimento.createdAt),
              (movimento) => OrderingTerm.desc(movimento.id),
            ]))
          .get();
    } catch (e) {
      throw DatabaseFailure(
        'Erro ao buscar movimentaÃ§Ãµes do estoque',
        exception: e,
      );
    }
  }

  @override
  Future<List<LotesEstoqueData>> getLotes(int produtoId) async {
    try {
      return (_databaseService.db.select(_databaseService.db.lotesEstoque)
            ..where((lote) => lote.produtoId.equals(produtoId))
            ..orderBy([
              (lote) => OrderingTerm.desc(lote.dataEntrada),
              (lote) => OrderingTerm.desc(lote.id),
            ]))
          .get();
    } catch (e) {
      throw DatabaseFailure('Erro ao buscar lotes do estoque', exception: e);
    }
  }

  @override
  Future<EstoqueData> ajustarEstoque(
    int produtoId,
    String tipo,
    double quantidade,
    String? observacao, {
    double? quantidadeMinima,
    int? pedidoId,
    OrigemEntradaEstoque origem = OrigemEntradaEstoque.producao,
    double? valorTotalEntrada,
  }) async {
    if (!quantidade.isFinite || quantidade <= 0) {
      throw const ValidationFailure('A quantidade deve ser maior que zero.');
    }
    if (quantidade % 1 != 0) {
      throw const ValidationFailure(
        'O estoque de produtos finais deve usar unidades inteiras.',
      );
    }
    if (tipo != MovimentacaoTipo.entrada.value &&
        tipo != MovimentacaoTipo.saida.value) {
      throw const ValidationFailure('Tipo de movimentaÃ§Ã£o invÃ¡lido.');
    }
    if (quantidadeMinima != null &&
        (!quantidadeMinima.isFinite || quantidadeMinima < 0)) {
      throw const ValidationFailure(
        'A quantidade mÃ­nima nÃ£o pode ser negativa.',
      );
    }
    if (quantidadeMinima != null && quantidadeMinima % 1 != 0) {
      throw const ValidationFailure(
        'A quantidade mÃ­nima deve usar unidades inteiras.',
      );
    }
    if (valorTotalEntrada != null &&
        (!valorTotalEntrada.isFinite || valorTotalEntrada < 0)) {
      throw const ValidationFailure(
        'O valor total da entrada nÃ£o pode ser negativo.',
      );
    }
    if (tipo == MovimentacaoTipo.saida.value && valorTotalEntrada != null) {
      throw const ValidationFailure(
        'O valor da compra sÃ³ pode ser informado em uma entrada.',
      );
    }
    if (tipo == MovimentacaoTipo.entrada.value &&
        origem == OrigemEntradaEstoque.compraPronta &&
        (valorTotalEntrada == null || valorTotalEntrada <= 0)) {
      throw const ValidationFailure(
        'Informe o valor total pago pelos produtos comprados prontos.',
      );
    }
    try {
      return await _databaseService.db.transaction(() async {
        final produtos =
            await _databaseService.produtos
                .filter((produto) => produto.id.equals(produtoId))
                .get();
        if (produtos.isEmpty) {
          throw const NotFoundFailure('Produto nÃ£o encontrado.');
        }
        final produto = produtos.first;
        if (!produto.ativo && pedidoId == null) {
          throw const ValidationFailure(
            'Reative o produto antes de movimentar seu estoque.',
          );
        }
        final existing =
            await _databaseService.estoque
                .filter((f) => f.produtoId.id.equals(produtoId))
                .get();

        final saldoAnterior =
            existing.isEmpty ? 0.0 : existing.first.quantidadeAtual;
        if (tipo == MovimentacaoTipo.saida.value &&
            saldoAnterior < quantidade) {
          throw ValidationFailure(
            await _mensagemEstoqueInsuficiente(
              produtoId,
              saldoAnterior,
              quantidade,
            ),
          );
        }

        if (tipo == MovimentacaoTipo.entrada.value) {
          final custoUnitario = valorTotalEntrada == null
              ? produto.precoCusto
              : valorTotalEntrada / quantidade;
          await _criarLote(
            produtoId: produtoId,
            quantidade: quantidade,
            origem: origem.value,
            custoUnitario: custoUnitario,
            valorTotal: valorTotalEntrada ?? (custoUnitario * quantidade),
            observacao: observacao,
          );
        } else {
          await _consumirLotesFifo(produtoId, quantidade);
        }

        await _salvarSaldoEMovimento(
          produtoId: produtoId,
          tipo: tipo,
          quantidade: quantidade,
          saldoAnterior: saldoAnterior,
          observacao: observacao,
          pedidoId: pedidoId,
          quantidadeMinima: quantidadeMinima,
        );
        return (await _databaseService.estoque
                .filter((f) => f.produtoId.id.equals(produtoId))
                .get())
            .first;
      });
    } on Failure {
      rethrow;
    } catch (e) {
      throw DatabaseFailure('Erro ao ajustar estoque', exception: e);
    }
  }

  Future<void> _criarLote({
    required int produtoId,
    required double quantidade,
    required String origem,
    required double custoUnitario,
    required double valorTotal,
    String? observacao,
  }) async {
    await _databaseService.lotesEstoque.create(
      (c) => c(
        produtoId: produtoId,
        origem: origem,
        quantidadeInicial: quantidade,
        quantidadeDisponivel: quantidade,
        custoUnitario: Value(custoUnitario),
        valorTotal: Value(valorTotal),
        observacao: Value(observacao),
        dataEntrada: DateTime.now(),
      ),
    );
  }

  Future<List<ConsumoLoteEstoque>> _consumirLotesFifo(
    int produtoId,
    double quantidade,
  ) async {
    final lotes = await (_databaseService.db.select(
      _databaseService.db.lotesEstoque,
    )
          ..where(
            (lote) =>
                lote.produtoId.equals(produtoId) &
                lote.quantidadeDisponivel.isBiggerThanValue(0),
          )
          ..orderBy([
            (lote) => OrderingTerm.asc(lote.dataEntrada),
            (lote) => OrderingTerm.asc(lote.id),
          ]))
        .get();
    var restante = quantidade;
    final consumos = <ConsumoLoteEstoque>[];
    for (final lote in lotes) {
      if (restante <= 0) break;
      final consumida =
          lote.quantidadeDisponivel < restante
              ? lote.quantidadeDisponivel
              : restante;
      await _databaseService.lotesEstoque
          .filter((f) => f.id.equals(lote.id))
          .update(
            (c) => c(
              quantidadeDisponivel: Value(
                lote.quantidadeDisponivel - consumida,
              ),
              updatedAt: Value(DateTime.now()),
            ),
          );
      consumos.add(
        ConsumoLoteEstoque(
          loteId: lote.id,
          quantidade: consumida,
          custoUnitario: lote.custoUnitario,
        ),
      );
      restante -= consumida;
    }
    if (restante > 0.000001) {
      throw const ValidationFailure(
        'Os lotes do estoque estÃ£o inconsistentes com o saldo disponÃ­vel.',
      );
    }
    return consumos;
  }

  Future<void> _salvarSaldoEMovimento({
    required int produtoId,
    required String tipo,
    required double quantidade,
    required double saldoAnterior,
    required String? observacao,
    required int? pedidoId,
    double? quantidadeMinima,
  }) async {
    final saldoPosterior = tipo == MovimentacaoTipo.entrada.value
        ? saldoAnterior + quantidade
        : saldoAnterior - quantidade;
    final existing =
        await _databaseService.estoque
            .filter((f) => f.produtoId.id.equals(produtoId))
            .get();
    if (existing.isEmpty) {
      await _databaseService.estoque.create(
        (c) => c(
          produtoId: produtoId,
          quantidadeAtual: Value(saldoPosterior),
          quantidadeMinima: Value(quantidadeMinima ?? 0),
        ),
      );
    } else {
      await _databaseService.estoque
          .filter((f) => f.produtoId.id.equals(produtoId))
          .update(
            (c) => c(
              quantidadeAtual: Value(saldoPosterior),
              quantidadeMinima: quantidadeMinima == null
                  ? const Value.absent()
                  : Value(quantidadeMinima),
              updatedAt: Value(DateTime.now()),
            ),
          );
    }
    await _databaseService.movimentacoesEstoque.create(
      (c) => c(
        produtoId: produtoId,
        tipo: tipo,
        quantidade: quantidade,
        saldoAnterior: saldoAnterior,
        saldoPosterior: saldoPosterior,
        observacao: Value(observacao),
        pedidoId: pedidoId == null ? const Value.absent() : Value(pedidoId),
      ),
    );
  }

  @override
  Future<ResultadoConsumoEstoque> consumirFifoParaPedido(
    int produtoId,
    double quantidade,
    int pedidoId,
  ) async {
    if (!quantidade.isFinite ||
        quantidade <= 0 ||
        quantidade != quantidade.truncateToDouble()) {
      throw const ValidationFailure('Informe uma quantidade inteira positiva.');
    }
    try {
      return await _databaseService.db.transaction(() async {
        final estoque = await getEstoqueByProdutoId(produtoId);
        final saldo = estoque?.quantidadeAtual ?? 0;
        if (saldo < quantidade) {
          throw ValidationFailure(
            await _mensagemEstoqueInsuficiente(produtoId, saldo, quantidade),
          );
        }
        final consumos = await _consumirLotesFifo(produtoId, quantidade);
        await _salvarSaldoEMovimento(
          produtoId: produtoId,
          tipo: MovimentacaoTipo.saida.value,
          quantidade: quantidade,
          saldoAnterior: saldo,
          observacao: 'Pedido #$pedidoId',
          pedidoId: pedidoId,
        );
        return ResultadoConsumoEstoque(consumos);
      });
    } on Failure {
      rethrow;
    } catch (e) {
      throw DatabaseFailure('Erro ao consumir lotes do estoque', exception: e);
    }
  }

  @override
  Future<void> vincularConsumoAoItem({
    required int itemPedidoId,
    required int pedidoId,
    required int produtoId,
    required ResultadoConsumoEstoque consumo,
  }) async {
    for (final alocacao in consumo.alocacoes) {
      await _databaseService.alocacoesLotePedido.create(
        (c) => c(
          itemPedidoId: itemPedidoId,
          pedidoId: pedidoId,
          produtoId: produtoId,
          loteId: alocacao.loteId,
          quantidadeConsumida: alocacao.quantidade,
          custoUnitarioSnapshot: alocacao.custoUnitario,
        ),
      );
    }
  }

  @override
  Future<void> devolverConsumoDoItem({
    required int itemPedidoId,
    required int pedidoId,
    required int produtoId,
    required double quantidade,
    required String observacao,
  }) async {
    if (!quantidade.isFinite || quantidade <= 0) {
      throw const ValidationFailure('Quantidade de devoluÃ§Ã£o invÃ¡lida.');
    }
    try {
      await _databaseService.db.transaction(() async {
        final estoque = await getEstoqueByProdutoId(produtoId);
        if (estoque == null) {
          throw const ValidationFailure('Controle de estoque nÃ£o encontrado.');
        }
        final alocacoes = await (_databaseService.db.select(
          _databaseService.db.alocacoesLotePedido,
        )
              ..where(
                (a) =>
                    a.itemPedidoId.equals(itemPedidoId) &
                    a.pedidoId.equals(pedidoId) &
                    a.produtoId.equals(produtoId),
              )
              ..orderBy([(a) => OrderingTerm.desc(a.id)]))
            .get();
        // Pedidos criados antes da versÃ£o 15 nÃ£o possuÃ­am alocaÃ§Ãµes. Nessa
        // situaÃ§Ã£o, recuperamos o saldo com o custo jÃ¡ congelado no item.
        if (alocacoes.isEmpty) {
          final itens =
              await _databaseService.itensPedido
                  .filter((f) => f.id.equals(itemPedidoId))
                  .get();
          if (itens.isEmpty) {
            throw const ValidationFailure(
              'Item de origem da devoluÃ§Ã£o nÃ£o encontrado.',
            );
          }
          final custo = itens.first.custoUnitarioSnapshot;
          await _criarLote(
            produtoId: produtoId,
            quantidade: quantidade,
            origem: OrigemEntradaEstoque.legado.value,
            custoUnitario: custo,
            valorTotal: custo * quantidade,
            observacao: observacao,
          );
          await _salvarSaldoEMovimento(
            produtoId: produtoId,
            tipo: MovimentacaoTipo.entrada.value,
            quantidade: quantidade,
            saldoAnterior: estoque.quantidadeAtual,
            observacao: observacao,
            pedidoId: pedidoId,
          );
          return;
        }
        var restante = quantidade;
        for (final alocacao in alocacoes) {
          if (restante <= 0) break;
          final aindaConsumida =
              alocacao.quantidadeConsumida - alocacao.quantidadeDevolvida;
          if (aindaConsumida <= 0) continue;
          final devolver = aindaConsumida < restante ? aindaConsumida : restante;
          final lotes =
              await _databaseService.lotesEstoque
                  .filter((f) => f.id.equals(alocacao.loteId))
                  .get();
          if (lotes.isEmpty) {
            throw const ValidationFailure('Lote de origem nÃ£o encontrado.');
          }
          final lote = lotes.first;
          await _databaseService.lotesEstoque
              .filter((f) => f.id.equals(lote.id))
              .update(
                (c) => c(
                  quantidadeDisponivel: Value(
                    lote.quantidadeDisponivel + devolver,
                  ),
                  updatedAt: Value(DateTime.now()),
                ),
              );
          await _databaseService.alocacoesLotePedido
              .filter((f) => f.id.equals(alocacao.id))
              .update(
                (c) => c(
                  quantidadeDevolvida: Value(
                    alocacao.quantidadeDevolvida + devolver,
                  ),
                  updatedAt: Value(DateTime.now()),
                ),
              );
          restante -= devolver;
        }
        if (restante > 0.000001) {
          throw const ValidationFailure(
            'A quantidade jÃ¡ foi devolvida ou nÃ£o possui lote de origem.',
          );
        }
        await _salvarSaldoEMovimento(
          produtoId: produtoId,
          tipo: MovimentacaoTipo.entrada.value,
          quantidade: quantidade,
          saldoAnterior: estoque.quantidadeAtual,
          observacao: observacao,
          pedidoId: pedidoId,
        );
      });
    } on Failure {
      rethrow;
    } catch (e) {
      throw DatabaseFailure('Erro ao devolver lotes ao estoque', exception: e);
    }
  }

  Future<String> _mensagemEstoqueInsuficiente(
    int produtoId,
    double disponivel,
    double solicitada,
  ) async {
    final produtos =
        await _databaseService.produtos
            .filter((f) => f.id.equals(produtoId))
            .get();
    final nome =
        produtos.isNotEmpty ? produtos.first.nome : 'produto #$produtoId';
    return 'Estoque insuficiente para $nome: $disponivel disponÃ­vel, $solicitada solicitada';
  }

  @override
  Future<EstoqueData> updateQuantidadeMinima(
    int produtoId,
    double quantidadeMinima,
  ) async {
    if (!quantidadeMinima.isFinite || quantidadeMinima < 0) {
      throw const ValidationFailure(
        'A quantidade mÃ­nima nÃ£o pode ser negativa.',
      );
    }
    if (quantidadeMinima % 1 != 0) {
      throw const ValidationFailure(
        'A quantidade mÃ­nima deve usar unidades inteiras.',
      );
    }
    try {
      await _databaseService.estoque
          .filter((f) => f.produtoId.id.equals(produtoId))
          .update(
            (c) => c(
              quantidadeMinima: Value(quantidadeMinima),
              updatedAt: Value(DateTime.now()),
            ),
          );
      final result =
          await _databaseService.estoque
              .filter((f) => f.produtoId.id.equals(produtoId))
              .get();
      if (result.isEmpty) {
        throw NotFoundFailure('Produto ainda nÃ£o possui controle de estoque.');
      }
      return result.first;
    } on Failure {
      rethrow;
    } catch (e) {
      throw DatabaseFailure(
        'Erro ao atualizar quantidade mÃ­nima',
        exception: e,
      );
    }
  }

  @override
  Future<void> deleteEstoque(int produtoId) async {
    try {
      final movimentos = await getMovimentacoes(produtoId);
      if (movimentos.isNotEmpty) {
        throw const ValidationFailure(
          'O estoque jÃ¡ possui movimentaÃ§Ãµes e nÃ£o pode ser excluÃ­do. Zere o saldo por correÃ§Ã£o e inative o produto, se necessÃ¡rio.',
        );
      }
      final deleted =
          await _databaseService.estoque
              .filter((f) => f.produtoId.id.equals(produtoId))
              .delete();
      if (deleted == 0) {
        throw NotFoundFailure('Controle de estoque nÃ£o encontrado.');
      }
    } on Failure {
      rethrow;
    } catch (e) {
      throw DatabaseFailure('Erro ao excluir estoque', exception: e);
    }
  }
}

