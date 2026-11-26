import 'package:drift/drift.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/features/produtos/domain/repositories/categoria_repository.dart';
import 'package:bar_manager/shared/services/database_service.dart';
import 'package:bar_manager/shared/services/failure.dart';

class CategoriaRepositoryImpl implements CategoriaRepository {
  final DatabaseService _databaseService;

  CategoriaRepositoryImpl(this._databaseService);

  @override
  Future<List<Categoria>> getCategorias() async {
    try {
      return await _databaseService.categorias.get();
    } catch (e) {
      throw DatabaseFailure('Erro ao buscar categorias', exception: e);
    }
  }

  @override
  Future<Categoria> getCategoriaById(int id) async {
    try {
      final result =
          await _databaseService.categorias
              .filter((f) => f.id.equals(id))
              .get();
      if (result.isEmpty) {
        throw NotFoundFailure('Categoria nÃ£o encontrada');
      }
      return result.first;
    } on Failure {
      rethrow;
    } catch (e) {
      throw DatabaseFailure('Erro ao buscar categoria', exception: e);
    }
  }

  @override
  Future<Categoria> createCategoria(
    String nome, {
    String? descricao,
    double? precoPadrao,
  }) async {
    try {
      final nomeNormalizado = nome.trim();
      if (nomeNormalizado.isEmpty) {
        throw const ValidationFailure('Informe o nome da categoria.');
      }
      if (precoPadrao != null && (!precoPadrao.isFinite || precoPadrao < 0)) {
        throw const ValidationFailure('O preÃ§o padrÃ£o nÃ£o pode ser negativo.');
      }
      final duplicado =
          (await getCategorias())
              .where(
                (categoria) =>
                    categoria.nome.trim().toLowerCase() ==
                    nomeNormalizado.toLowerCase(),
              )
              .firstOrNull;
      if (duplicado != null) {
        throw ValidationFailure(
          duplicado.ativo
              ? 'JÃ¡ existe uma categoria com este nome.'
              : 'Esta categoria estÃ¡ inativa. Reative e edite o cadastro existente.',
        );
      }

      final id = await _databaseService.categorias.create(
        (c) => c(
          nome: nomeNormalizado,
          descricao: Value(descricao),
          precoPadrao: Value(precoPadrao ?? 0),
        ),
      );
      return await getCategoriaById(id);
    } on Failure {
      rethrow;
    } catch (e) {
      throw DatabaseFailure('Erro ao criar categoria', exception: e);
    }
  }

  @override
  Future<Categoria> updateCategoria(
    int id, {
    String? nome,
    String? descricao,
    bool? ativo,
    double? precoPadrao,
  }) async {
    try {
      final atual = await getCategoriaById(id);
      final proximoNome = (nome ?? atual.nome).trim();
      if (proximoNome.isEmpty) {
        throw const ValidationFailure('Informe o nome da categoria.');
      }
      if (precoPadrao != null && (!precoPadrao.isFinite || precoPadrao < 0)) {
        throw const ValidationFailure('O preÃ§o padrÃ£o nÃ£o pode ser negativo.');
      }
      if (ativo == false && atual.ativo) {
        final produtosAtivos =
            await _databaseService.produtos
                .filter((produto) => produto.categoriaId.id.equals(id))
                .filter((produto) => produto.ativo.equals(true))
                .get();
        if (produtosAtivos.isNotEmpty) {
          throw ValidationFailure(
            'Inative os ${produtosAtivos.length} produto(s) desta categoria antes de inativÃ¡-la.',
          );
        }
      }
      final duplicado =
          (await getCategorias())
              .where(
                (categoria) =>
                    categoria.id != id &&
                    categoria.nome.trim().toLowerCase() ==
                        proximoNome.toLowerCase(),
              )
              .firstOrNull;
      if (duplicado != null) {
        throw ValidationFailure(
          duplicado.ativo
              ? 'JÃ¡ existe uma categoria com este nome.'
              : 'JÃ¡ existe uma categoria inativa com este nome. Reative-a em vez de duplicar.',
        );
      }

      await _databaseService.categorias
          .filter((f) => f.id.equals(id))
          .update(
            (c) => c(
              nome: nome != null ? Value(proximoNome) : const Value.absent(),
              descricao:
                  descricao != null ? Value(descricao) : const Value.absent(),
              ativo: ativo != null ? Value(ativo) : const Value.absent(),
              precoPadrao:
                  precoPadrao != null
                      ? Value(precoPadrao)
                      : const Value.absent(),
            ),
          );
      return await getCategoriaById(id);
    } on Failure {
      rethrow;
    } catch (e) {
      throw DatabaseFailure('Erro ao atualizar categoria', exception: e);
    }
  }

  @override
  Future<void> deleteCategoria(int id) async {
    try {
      await _databaseService.db.transaction(() async {
        final categoria =
            await _databaseService.categorias
                .filter((f) => f.id.equals(id))
                .get();
        if (categoria.isEmpty) {
          throw NotFoundFailure('Categoria nÃ£o encontrada');
        }

        final possuiProdutos =
            (await _databaseService.produtos
                    .filter((f) => f.categoriaId.id.equals(id))
                    .get())
                .isNotEmpty;
        if (possuiProdutos) {
          throw const ValidationFailure(
            'Categoria vinculada a produtos. Inative-a para preservar os dados.',
          );
        }

        await _databaseService.categorias
            .filter((f) => f.id.equals(id))
            .delete();
      });
    } on Failure {
      rethrow;
    } catch (e) {
      throw DatabaseFailure('Erro ao deletar categoria', exception: e);
    }
  }
}

