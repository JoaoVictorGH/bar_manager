import 'package:drift/drift.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/shared/services/database_service.dart';
import 'package:bar_manager/shared/services/failure.dart';
import 'package:bar_manager/features/insumos/domain/repositories/produto_insumo_repository.dart';
import 'package:bar_manager/core/utils/money.dart';

class ProdutoInsumoRepositoryImpl implements ProdutoInsumoRepository {
  final DatabaseService _db;

  ProdutoInsumoRepositoryImpl(this._db);

  @override
  Future<List<ProdutoInsumo>> getInsumosByProduto(int produtoId) async {
    try {
      final rows =
          await _db.db
              .customSelect(
                'SELECT * FROM produto_insumos WHERE produto_id = ?',
                variables: [Variable.withInt(produtoId)],
              )
              .get();
      return rows
          .map(
            (row) => ProdutoInsumo(
              id: row.data['id'] as int,
              produtoId: row.data['produto_id'] as int,
              insumoId: row.data['insumo_id'] as int,
              quantidade: (row.data['quantidade'] as num).toDouble(),
              createdAt: row.read<DateTime>('created_at'),
              updatedAt: row.read<DateTime?>('updated_at'),
            ),
          )
          .toList();
    } catch (e) {
      throw DatabaseFailure('Erro ao buscar insumos do produto', exception: e);
    }
  }

  @override
  Future<ProdutoInsumo?> getProdutoInsumoById(int id) async {
    try {
      final result =
          await _db.produtoInsumos.filter((f) => f.id.equals(id)).get();
      return result.isNotEmpty ? result.first : null;
    } catch (e) {
      throw DatabaseFailure(
        'Erro ao buscar vÃ­nculo produto-insumo',
        exception: e,
      );
    }
  }

  @override
  Future<ProdutoInsumo> addInsumoToProduto(
    int produtoId,
    int insumoId,
    double quantidade,
  ) async {
    if (!quantidade.isFinite || quantidade <= 0) {
      throw const ValidationFailure('A quantidade deve ser maior que zero.');
    }
    try {
      return _db.db.transaction(() async {
        await _validarCadastrosAtivos(produtoId, insumoId);
        final existing =
            await _db.db
                .customSelect(
                  'SELECT COUNT(*) as cnt FROM produto_insumos WHERE produto_id = ? AND insumo_id = ?',
                  variables: [
                    Variable.withInt(produtoId),
                    Variable.withInt(insumoId),
                  ],
                )
                .get();
        if ((existing.first.data['cnt'] as int) > 0) {
          throw const ValidationFailure(
            'Este insumo jÃ¡ estÃ¡ vinculado a este produto. Atualize a quantidade.',
          );
        }

        final id = await _db.produtoInsumos.create(
          (c) => c(
            produtoId: produtoId,
            insumoId: insumoId,
            quantidade: quantidade,
          ),
        );
        final result =
            await _db.produtoInsumos.filter((f) => f.id.equals(id)).get();

        await _atualizarPrecoCustoProduto(produtoId);
        return result.first;
      });
    } on Failure {
      rethrow;
    } catch (e) {
      throw DatabaseFailure(
        'Erro ao adicionar insumo ao produto',
        exception: e,
      );
    }
  }

  @override
  Future<ProdutoInsumo> updateProdutoInsumo(
    int id, {
    double? quantidade,
    int? insumoId,
  }) async {
    if (quantidade != null && (!quantidade.isFinite || quantidade <= 0)) {
      throw const ValidationFailure('A quantidade deve ser maior que zero.');
    }
    try {
      return _db.db.transaction(() async {
        final existing =
            await _db.produtoInsumos.filter((f) => f.id.equals(id)).get();
        if (existing.isEmpty) throw NotFoundFailure('VÃ­nculo nÃ£o encontrado');
        final produtoId = existing.first.produtoId;
        if (insumoId != null && insumoId != existing.first.insumoId) {
          await _validarCadastrosAtivos(produtoId, insumoId);
          final duplicados =
              await _db.produtoInsumos
                  .filter((vinculo) => vinculo.produtoId.id.equals(produtoId))
                  .filter((vinculo) => vinculo.insumoId.id.equals(insumoId))
                  .get();
          if (duplicados.isNotEmpty) {
            throw const ValidationFailure(
              'Este insumo jÃ¡ estÃ¡ vinculado a este produto.',
            );
          }
        }

        await _db.produtoInsumos
            .filter((f) => f.id.equals(id))
            .update(
              (c) => c(
                quantidade:
                    quantidade != null
                        ? Value(quantidade)
                        : const Value.absent(),
                insumoId:
                    insumoId != null ? Value(insumoId) : const Value.absent(),
                updatedAt: Value(DateTime.now()),
              ),
            );
        final result =
            await _db.produtoInsumos.filter((f) => f.id.equals(id)).get();
        if (result.isEmpty) throw NotFoundFailure('VÃ­nculo nÃ£o encontrado');

        await _atualizarPrecoCustoProduto(produtoId);
        return result.first;
      });
    } on Failure {
      rethrow;
    } catch (e) {
      throw DatabaseFailure('Erro ao atualizar vÃ­nculo', exception: e);
    }
  }

  @override
  Future<void> removeInsumoFromProduto(int id) async {
    try {
      await _db.db.transaction(() async {
        final existing =
            await _db.produtoInsumos.filter((f) => f.id.equals(id)).get();
        if (existing.isEmpty) throw NotFoundFailure('VÃ­nculo nÃ£o encontrado');
        final produtoId = existing.first.produtoId;
        await _db.produtoInsumos.filter((f) => f.id.equals(id)).delete();
        await _atualizarPrecoCustoProduto(produtoId);
      });
    } on Failure {
      rethrow;
    } catch (e) {
      throw DatabaseFailure('Erro ao remover insumo do produto', exception: e);
    }
  }

  @override
  Future<void> removeAllInsumosFromProduto(int produtoId) async {
    try {
      await _db.db.transaction(() async {
        await _db.db.customStatement(
          'DELETE FROM produto_insumos WHERE produto_id = ?',
          [produtoId],
        );
        await _atualizarPrecoCustoProduto(produtoId);
      });
    } on Failure {
      rethrow;
    } catch (e) {
      throw DatabaseFailure('Erro ao remover insumos do produto', exception: e);
    }
  }

  @override
  Future<double> calcularCustoProduto(int produtoId) async {
    try {
      final vinculos = await getInsumosByProduto(produtoId);
      if (vinculos.isEmpty) return 0;

      double custoTotal = 0;
      for (final vinculo in vinculos) {
        final insumos =
            await _db.insumos
                .filter((f) => f.id.equals(vinculo.insumoId))
                .get();
        if (insumos.isNotEmpty) {
          custoTotal += insumos.first.precoAtual * vinculo.quantidade;
        }
      }
      final produtos =
          await _db.produtos.filter((f) => f.id.equals(produtoId)).get();
      final rendimento =
          produtos.isEmpty || produtos.first.rendimentoLote <= 0
              ? 1.0
              : produtos.first.rendimentoLote;
      return Money.normalize(custoTotal / rendimento);
    } catch (e) {
      throw DatabaseFailure('Erro ao calcular custo do produto', exception: e);
    }
  }

  Future<void> _validarCadastrosAtivos(int produtoId, int insumoId) async {
    final produtos =
        await _db.produtos
            .filter((produto) => produto.id.equals(produtoId))
            .get();
    if (produtos.isEmpty || !produtos.first.ativo) {
      throw const ValidationFailure('O produto estÃ¡ inativo ou nÃ£o existe.');
    }
    final insumos =
        await _db.insumos.filter((insumo) => insumo.id.equals(insumoId)).get();
    if (insumos.isEmpty || !insumos.first.ativo) {
      throw const ValidationFailure('O insumo estÃ¡ inativo ou nÃ£o existe.');
    }
  }

  Future<void> _atualizarPrecoCustoProduto(int produtoId) async {
    try {
      final custo = await calcularCustoProduto(produtoId);
      await (_db.db.update(_db.db.produtos)
        ..where((t) => t.id.equals(produtoId))).write(
        ProdutosCompanion(
          precoCusto: Value(custo),
          updatedAt: Value(DateTime.now()),
        ),
      );
    } catch (e) {
      throw DatabaseFailure(
        'Erro ao atualizar preÃ§o de custo do produto',
        exception: e,
      );
    }
  }
}

