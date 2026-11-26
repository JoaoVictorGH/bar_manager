import 'package:drift/drift.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/shared/services/database_service.dart';
import 'package:bar_manager/shared/services/failure.dart';
import 'package:bar_manager/features/cardapio/domain/repositories/cardapio_repository.dart';

class CardapioRepositoryImpl implements CardapioRepository {
  final DatabaseService _databaseService;

  CardapioRepositoryImpl(this._databaseService);

  Future<bool> _diaPossuiOperacao(String data) async {
    final row =
        await _databaseService.db
            .customSelect(
              'SELECT COUNT(*) AS total FROM caixa '
              'WHERE SUBSTR(data_abertura, 1, 10) = ?',
              variables: [Variable.withString(data)],
            )
            .getSingle();
    return row.read<int>('total') > 0;
  }

  Future<bool> _itemFoiUsadoNoDia(ItensCardapioData item) async {
    final cardapios =
        await _databaseService.cardapios
            .filter((c) => c.id.equals(item.cardapioId))
            .get();
    if (cardapios.isEmpty) return false;
    final row =
        await _databaseService.db
            .customSelect(
              '''
          SELECT COUNT(*) AS total
          FROM itens_pedido ip
          JOIN pedidos p ON p.id = ip.pedido_id
          JOIN caixa cx ON cx.id = p.caixa_id
          WHERE ip.produto_id = ?
            AND SUBSTR(cx.data_abertura, 1, 10) = ?
          ''',
              variables: [
                Variable.withInt(item.produtoId),
                Variable.withString(cardapios.first.data),
              ],
            )
            .getSingle();
    return row.read<int>('total') > 0;
  }

  @override
  Future<List<Cardapio>> getCardapios() async {
    try {
      return (_databaseService.db.select(_databaseService.db.cardapios)
        ..orderBy([
          (cardapio) => OrderingTerm.desc(cardapio.data),
          (cardapio) => OrderingTerm.desc(cardapio.id),
        ])).get();
    } catch (e) {
      throw DatabaseFailure('Erro ao buscar cardÃ¡pios', exception: e);
    }
  }

  @override
  Future<Cardapio?> getCardapioById(int id) async {
    try {
      final result =
          await _databaseService.cardapios.filter((f) => f.id.equals(id)).get();
      return result.isNotEmpty ? result.first : null;
    } catch (e) {
      throw DatabaseFailure('Erro ao buscar cardÃ¡pio', exception: e);
    }
  }

  @override
  Future<Cardapio?> getCardapioAtivo() async {
    try {
      // O caixa aberto representa o dia operacional. Assim, um cardapio
      // iniciado antes da meia-noite continua ativo ate o fechamento.
      final caixas =
          await _databaseService.db
              .customSelect(
                "SELECT data_abertura FROM caixa WHERE status = 'aberto' LIMIT 1",
              )
              .get();
      final agora = DateTime.now();
      final hoje =
          caixas.isNotEmpty
              ? caixas.first.read<String>('data_abertura').substring(0, 10)
              : '${agora.year.toString().padLeft(4, '0')}-'
                  '${agora.month.toString().padLeft(2, '0')}-'
                  '${agora.day.toString().padLeft(2, '0')}';
      final result =
          await _databaseService.cardapios
              .filter((f) => f.ativo.equals(true))
              .filter((f) => f.data.equals(hoje))
              .get();
      if (result.isNotEmpty) return result.first;
      return null;
    } catch (e) {
      throw DatabaseFailure('Erro ao buscar cardÃ¡pio ativo', exception: e);
    }
  }

  @override
  Future<Cardapio> createCardapio(String nome, String data) async {
    try {
      final existente =
          await _databaseService.cardapios
              .filter((f) => f.data.equals(data))
              .get();
      if (existente.isNotEmpty) {
        final atual = existente.first;
        if (atual.arquivado || !atual.ativo) {
          if (await _diaPossuiOperacao(data)) {
            throw const ValidationFailure(
              'Este dia operacional jÃ¡ foi iniciado e o cardÃ¡pio nÃ£o pode ser reaberto.',
            );
          }
          await _databaseService.cardapios
              .filter((cardapio) => cardapio.id.equals(atual.id))
              .update(
                (cardapio) => cardapio(
                  nome: Value(nome),
                  ativo: const Value(true),
                  arquivado: const Value(false),
                  updatedAt: Value(DateTime.now()),
                ),
              );
          return (await _databaseService.cardapios
                  .filter((cardapio) => cardapio.id.equals(atual.id))
                  .get())
              .first;
        }
        throw const ValidationFailure(
          'JÃ¡ existe um cardÃ¡pio para esta data. Abra o registro existente para editÃ¡-lo.',
        );
      }
      final id = await _databaseService.cardapios.create(
        (c) => c(nome: nome, data: data),
      );
      final result =
          await _databaseService.cardapios.filter((f) => f.id.equals(id)).get();
      return result.first;
    } on Failure {
      rethrow;
    } catch (e) {
      throw DatabaseFailure('Erro ao criar cardÃ¡pio', exception: e);
    }
  }

  @override
  Future<Cardapio> updateCardapio(int id, {required String nome}) async {
    try {
      final existentes =
          await _databaseService.cardapios
              .filter((cardapio) => cardapio.id.equals(id))
              .get();
      if (existentes.isEmpty) {
        throw const NotFoundFailure('CardÃ¡pio nÃ£o encontrado');
      }
      if (!existentes.first.ativo || existentes.first.arquivado) {
        throw const ValidationFailure(
          'CardÃ¡pios arquivados nÃ£o podem ser alterados.',
        );
      }
      await _databaseService.cardapios
          .filter((f) => f.id.equals(id))
          .update(
            (c) => c(nome: Value(nome), updatedAt: Value(DateTime.now())),
          );
      final result =
          await _databaseService.cardapios.filter((f) => f.id.equals(id)).get();
      if (result.isEmpty) throw NotFoundFailure('CardÃ¡pio nÃ£o encontrado');
      return result.first;
    } on Failure {
      rethrow;
    } catch (e) {
      throw DatabaseFailure('Erro ao atualizar cardÃ¡pio', exception: e);
    }
  }

  @override
  Future<Cardapio> copiarUltimoCardapio({
    required String nome,
    required String data,
  }) async {
    try {
      return await _databaseService.db.transaction(() async {
        final existente =
            await _databaseService.cardapios
                .filter((cardapio) => cardapio.data.equals(data))
                .get();
        if (existente.isNotEmpty) {
          throw ValidationFailure(
            'JÃ¡ existe um cardÃ¡pio para esta data. Abra o cardÃ¡pio existente para editÃ¡-lo.',
          );
        }
        final anteriores =
            await _databaseService.db
                .customSelect(
                  'SELECT id, data, ativo FROM cardapios WHERE data < ? '
                  'ORDER BY data DESC LIMIT 1',
                  variables: [Variable.withString(data)],
                )
                .get();
        if (anteriores.isEmpty) {
          throw const ValidationFailure(
            'NÃ£o existe um cardÃ¡pio anterior para copiar. Crie o cardÃ¡pio manualmente.',
          );
        }
        final anteriorId = anteriores.first.read<int>('id');
        final elegiveis =
            await _databaseService.db
                .customSelect(
                  '''
                  SELECT COUNT(*) AS total
                  FROM itens_cardapio ic
                  JOIN produtos p ON p.id = ic.produto_id AND p.ativo = 1
                  JOIN estoque e
                    ON e.produto_id = p.id AND e.quantidade_atual > 0
                  WHERE ic.cardapio_id = ?
                  ''',
                  variables: [Variable.withInt(anteriorId)],
                )
                .getSingle();
        if (elegiveis.read<int>('total') == 0) {
          throw const ValidationFailure(
            'O Ãºltimo cardÃ¡pio nÃ£o possui produtos ativos com estoque. Nenhum cardÃ¡pio foi criado.',
          );
        }

        final novo = await createCardapio(nome, data);
        await _databaseService.db.customStatement(
          '''
          INSERT INTO itens_cardapio
            (cardapio_id, produto_id, quantidade_disponivel, preco)
          SELECT ?, p.id, e.quantidade_atual, p.preco
          FROM itens_cardapio ic
          JOIN produtos p ON p.id = ic.produto_id AND p.ativo = 1
          JOIN estoque e ON e.produto_id = p.id AND e.quantidade_atual > 0
          WHERE ic.cardapio_id = ?
          ''',
          [novo.id, anteriorId],
        );

        final dataAnterior = anteriores.first.read<String>('data');
        final caixaAbertoAnterior =
            await _databaseService.db
                .customSelect(
                  '''
                  SELECT COUNT(*) AS total
                  FROM caixa
                  WHERE status = 'aberto'
                    AND SUBSTR(data_abertura, 1, 10) = ?
                  ''',
                  variables: [Variable.withString(dataAnterior)],
                )
                .getSingle();
        if (anteriores.first.read<int>('ativo') == 1 &&
            caixaAbertoAnterior.read<int>('total') == 0) {
          await _databaseService.cardapios
              .filter((cardapio) => cardapio.id.equals(anteriorId))
              .update(
                (cardapio) => cardapio(
                  ativo: const Value(false),
                  arquivado: const Value(true),
                  updatedAt: Value(DateTime.now()),
                ),
              );
        }
        return novo;
      });
    } on Failure {
      rethrow;
    } catch (e) {
      throw DatabaseFailure(
        'Erro ao copiar o Ãºltimo cardÃ¡pio: $e',
        exception: e,
      );
    }
  }

  @override
  Future<ItensCardapioData> addItemToCardapio(
    int cardapioId,
    int produtoId,
    double quantidadeDisponivel,
    double preco,
  ) async {
    try {
      final cardapios =
          await _databaseService.cardapios
              .filter((cardapio) => cardapio.id.equals(cardapioId))
              .get();
      if (cardapios.isEmpty ||
          !cardapios.first.ativo ||
          cardapios.first.arquivado) {
        throw const ValidationFailure(
          'Somente o cardÃ¡pio operacional pode ser alterado.',
        );
      }
      final produtos =
          await _databaseService.produtos
              .filter((f) => f.id.equals(produtoId))
              .get();
      if (produtos.isEmpty || !produtos.first.ativo) {
        throw ValidationFailure('Produto inativo ou inexistente');
      }
      final produto = produtos.first;
      if (!quantidadeDisponivel.isFinite || quantidadeDisponivel <= 0) {
        throw ValidationFailure('Informe uma quantidade maior que zero.');
      }
      final saldos =
          await _databaseService.estoque
              .filter((f) => f.produtoId.id.equals(produtoId))
              .get();
      if (saldos.isEmpty || saldos.first.quantidadeAtual <= 0) {
        throw const ValidationFailure(
          'Produto sem estoque nÃ£o pode ser incluÃ­do no cardÃ¡pio.',
        );
      }
      if (quantidadeDisponivel > saldos.first.quantidadeAtual) {
        throw const ValidationFailure(
          'A quantidade do cardÃ¡pio nÃ£o pode ser maior que o estoque.',
        );
      }
      final existing =
          await _databaseService.itensCardapio
              .filter((f) => f.cardapioId.id.equals(cardapioId))
              .filter((f) => f.produtoId.id.equals(produtoId))
              .get();

      if (existing.isNotEmpty) {
        final item = existing.first;
        await _databaseService.itensCardapio
            .filter((f) => f.id.equals(item.id))
            .update(
              (c) => c(
                quantidadeDisponivel: Value(quantidadeDisponivel),
                preco: Value(produto.preco),
                updatedAt: Value(DateTime.now()),
              ),
            );
        final result =
            await _databaseService.itensCardapio
                .filter((f) => f.id.equals(item.id))
                .get();
        return result.first;
      }

      final itemId = await _databaseService.itensCardapio.create(
        (c) => c(
          cardapioId: cardapioId,
          produtoId: produtoId,
          quantidadeDisponivel: quantidadeDisponivel,
          preco: produto.preco,
        ),
      );
      final result =
          await _databaseService.itensCardapio
              .filter((f) => f.id.equals(itemId))
              .get();
      return result.first;
    } on Failure {
      rethrow;
    } catch (e) {
      throw DatabaseFailure('Erro ao adicionar item ao cardÃ¡pio', exception: e);
    }
  }

  @override
  Future<ItensCardapioData> updateItemInCardapio(
    int itemId, {
    double? quantidadeDisponivel,
    double? preco,
  }) async {
    try {
      final atual =
          await _databaseService.itensCardapio
              .filter((f) => f.id.equals(itemId))
              .get();
      if (atual.isEmpty) throw NotFoundFailure('Item nÃ£o encontrado');
      final cardapios =
          await _databaseService.cardapios
              .filter((cardapio) => cardapio.id.equals(atual.first.cardapioId))
              .get();
      if (cardapios.isEmpty ||
          !cardapios.first.ativo ||
          cardapios.first.arquivado) {
        throw const ValidationFailure(
          'Somente o cardÃ¡pio operacional pode ser alterado.',
        );
      }
      if (quantidadeDisponivel != null) {
        if (!quantidadeDisponivel.isFinite || quantidadeDisponivel <= 0) {
          throw ValidationFailure('Informe uma quantidade maior que zero.');
        }
        final saldos =
            await _databaseService.estoque
                .filter((f) => f.produtoId.id.equals(atual.first.produtoId))
                .get();
        final produtos =
            await _databaseService.produtos
                .filter((produto) => produto.id.equals(atual.first.produtoId))
                .get();
        if (produtos.isEmpty || !produtos.first.ativo) {
          throw const ValidationFailure(
            'Reative o produto antes de disponibilizÃ¡-lo no cardÃ¡pio.',
          );
        }
        if (saldos.isEmpty ||
            quantidadeDisponivel > saldos.first.quantidadeAtual) {
          throw ValidationFailure(
            'A quantidade do cardÃ¡pio nÃ£o pode ser maior que o estoque.',
          );
        }
      }
      double? precoAtual;
      if (preco != null) {
        final produtos =
            await _databaseService.produtos
                .filter((produto) => produto.id.equals(atual.first.produtoId))
                .get();
        if (produtos.isEmpty) {
          throw const ValidationFailure('Produto nÃ£o encontrado.');
        }
        precoAtual = produtos.first.preco;
      }
      await _databaseService.itensCardapio
          .filter((f) => f.id.equals(itemId))
          .update(
            (c) => c(
              quantidadeDisponivel:
                  quantidadeDisponivel != null
                      ? Value(quantidadeDisponivel)
                      : const Value.absent(),
              preco:
                  precoAtual != null ? Value(precoAtual) : const Value.absent(),
              updatedAt: Value(DateTime.now()),
            ),
          );
      final result =
          await _databaseService.itensCardapio
              .filter((f) => f.id.equals(itemId))
              .get();
      return result.first;
    } on Failure {
      rethrow;
    } catch (e) {
      throw DatabaseFailure('Erro ao atualizar item do cardÃ¡pio', exception: e);
    }
  }

  @override
  Future<void> salvarItensCardapio(
    int cardapioId,
    Map<int, double> quantidadesPorProduto,
  ) async {
    try {
      await _databaseService.db.transaction(() async {
        final cardapios =
            await _databaseService.cardapios
                .filter((cardapio) => cardapio.id.equals(cardapioId))
                .get();
        if (cardapios.isEmpty ||
            !cardapios.first.ativo ||
            cardapios.first.arquivado) {
          throw const ValidationFailure(
            'Somente o cardÃ¡pio operacional pode ser alterado.',
          );
        }

        final existentes =
            await _databaseService.itensCardapio
                .filter((item) => item.cardapioId.id.equals(cardapioId))
                .get();
        final existentesPorProduto = {
          for (final item in existentes) item.produtoId: item,
        };
        final produtosValidados = <int, Produto>{};

        for (final entry in quantidadesPorProduto.entries) {
          final quantidade = entry.value;
          final existente = existentesPorProduto[entry.key];
          if (!quantidade.isFinite || quantidade < 0 || quantidade % 1 != 0) {
            throw const ValidationFailure(
              'Use uma quantidade inteira e nÃ£o negativa no cardÃ¡pio.',
            );
          }
          if (quantidade == 0 && existente == null) {
            throw const ValidationFailure(
              'Um novo item do cardÃ¡pio precisa ter ao menos uma unidade.',
            );
          }
          final produtos =
              await _databaseService.produtos
                  .filter((produto) => produto.id.equals(entry.key))
                  .get();
          if (produtos.isEmpty ||
              (!produtos.first.ativo &&
                  (existente == null || quantidade > 0))) {
            throw const ValidationFailure(
              'HÃ¡ um produto inativo ou inexistente na seleÃ§Ã£o.',
            );
          }
          final estoques =
              await _databaseService.estoque
                  .filter((estoque) => estoque.produtoId.id.equals(entry.key))
                  .get();
          final saldo = estoques.firstOrNull?.quantidadeAtual ?? 0;
          if (quantidade > saldo) {
            throw ValidationFailure(
              '${produtos.first.nome}: solicitado ${quantidade.toInt()}, mas hÃ¡ ${saldo.toInt()} em estoque.',
            );
          }
          produtosValidados[entry.key] = produtos.first;
        }

        for (final item in existentes) {
          if (!quantidadesPorProduto.containsKey(item.produtoId)) {
            if (await _itemFoiUsadoNoDia(item)) {
              throw const ValidationFailure(
                'Um produto jÃ¡ usado em pedido nÃ£o pode ser removido do cardÃ¡pio. Mantenha-o como esgotado.',
              );
            }
            await _databaseService.itensCardapio
                .filter((registro) => registro.id.equals(item.id))
                .delete();
          }
        }

        for (final entry in quantidadesPorProduto.entries) {
          final existente = existentesPorProduto[entry.key];
          final produto = produtosValidados[entry.key]!;
          if (existente != null) {
            await _databaseService.itensCardapio
                .filter((item) => item.id.equals(existente.id))
                .update(
                  (item) => item(
                    quantidadeDisponivel: Value(entry.value),
                    preco: Value(produto.preco),
                    updatedAt: Value(DateTime.now()),
                  ),
                );
          } else {
            await _databaseService.itensCardapio.create(
              (item) => item(
                cardapioId: cardapioId,
                produtoId: entry.key,
                quantidadeDisponivel: entry.value,
                preco: produto.preco,
              ),
            );
          }
        }
      });
    } on Failure {
      rethrow;
    } catch (e) {
      throw DatabaseFailure('Erro ao salvar itens do cardÃ¡pio', exception: e);
    }
  }

  @override
  Future<List<ItensCardapioData>> getCardapioItens(int cardapioId) async {
    try {
      return await _databaseService.itensCardapio
          .filter((f) => f.cardapioId.id.equals(cardapioId))
          .get();
    } catch (e) {
      throw DatabaseFailure('Erro ao buscar itens do cardÃ¡pio', exception: e);
    }
  }

  @override
  Future<void> removeItemFromCardapio(int itemId) async {
    try {
      final itens =
          await _databaseService.itensCardapio
              .filter((item) => item.id.equals(itemId))
              .get();
      if (itens.isEmpty) throw const NotFoundFailure('Item nÃ£o encontrado.');
      final item = itens.first;
      final cardapios =
          await _databaseService.cardapios
              .filter((cardapio) => cardapio.id.equals(item.cardapioId))
              .get();
      if (cardapios.isEmpty ||
          !cardapios.first.ativo ||
          cardapios.first.arquivado) {
        throw const ValidationFailure(
          'Somente o cardÃ¡pio operacional pode ser alterado.',
        );
      }
      if (await _itemFoiUsadoNoDia(item)) {
        throw const ValidationFailure(
          'Este produto jÃ¡ foi usado em pedido e deve permanecer no histÃ³rico do cardÃ¡pio.',
        );
      }
      await _databaseService.itensCardapio
          .filter((f) => f.id.equals(itemId))
          .delete();
    } on Failure {
      rethrow;
    } catch (e) {
      throw DatabaseFailure('Erro ao remover item do cardÃ¡pio', exception: e);
    }
  }

  @override
  Future<Cardapio> arquivarCardapio(int id) async {
    try {
      final existentes =
          await _databaseService.cardapios
              .filter((cardapio) => cardapio.id.equals(id))
              .get();
      if (existentes.isEmpty) {
        throw const NotFoundFailure('CardÃ¡pio nÃ£o encontrado.');
      }
      final caixaAberto =
          await _databaseService.db
              .customSelect(
                '''
                SELECT COUNT(*) AS total
                FROM caixa
                WHERE status = 'aberto'
                  AND SUBSTR(data_abertura, 1, 10) = ?
                ''',
                variables: [Variable.withString(existentes.first.data)],
              )
              .getSingle();
      if (caixaAberto.read<int>('total') > 0) {
        throw const ValidationFailure(
          'O cardÃ¡pio do dia em andamento nÃ£o pode ser arquivado. Encerre o dia primeiro.',
        );
      }
      await _databaseService.cardapios
          .filter((f) => f.id.equals(id))
          .update(
            (c) => c(
              ativo: Value(false),
              arquivado: Value(true),
              updatedAt: Value(DateTime.now()),
            ),
          );
      final result =
          await _databaseService.cardapios.filter((f) => f.id.equals(id)).get();
      return result.first;
    } on Failure {
      rethrow;
    } catch (e) {
      throw DatabaseFailure('Erro ao arquivar cardÃ¡pio', exception: e);
    }
  }

  @override
  Future<void> deleteCardapio(int id) async {
    try {
      final cardapios =
          await _databaseService.cardapios
              .filter((cardapio) => cardapio.id.equals(id))
              .get();
      if (cardapios.isEmpty) {
        throw const NotFoundFailure('CardÃ¡pio nÃ£o encontrado.');
      }
      if (await _diaPossuiOperacao(cardapios.first.data)) {
        throw const ValidationFailure(
          'Este cardÃ¡pio pertence a um dia operacional e deve permanecer no histÃ³rico.',
        );
      }
      await _databaseService.itensCardapio
          .filter((f) => f.cardapioId.id.equals(id))
          .delete();
      await _databaseService.cardapios.filter((f) => f.id.equals(id)).delete();
    } on Failure {
      rethrow;
    } catch (e) {
      throw DatabaseFailure('Erro ao excluir cardÃ¡pio', exception: e);
    }
  }
}

