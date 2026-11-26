import 'package:drift/drift.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/features/produtos/domain/repositories/produto_repository.dart';
import 'package:bar_manager/shared/services/database_service.dart';
import 'package:bar_manager/shared/services/failure.dart';
import 'package:bar_manager/core/utils/money.dart';

class ProdutoRepositoryImpl implements ProdutoRepository {
  final DatabaseService _databaseService;

  ProdutoRepositoryImpl(this._databaseService);

  void _validarDados({
    required String nome,
    required double preco,
    required double precoCusto,
    required double markupPercentual,
    required double rendimentoLote,
    required String tipo,
  }) {
    if (nome.trim().isEmpty) {
      throw const ValidationFailure('Informe o nome do produto.');
    }
    if (!preco.isFinite || preco < 0) {
      throw const ValidationFailure('O preÃ§o de venda nÃ£o pode ser negativo.');
    }
    if (!precoCusto.isFinite || precoCusto < 0) {
      throw const ValidationFailure('O preÃ§o de custo nÃ£o pode ser negativo.');
    }
    if (!markupPercentual.isFinite || markupPercentual < 0) {
      throw const ValidationFailure('O markup nÃ£o pode ser negativo.');
    }
    if (!rendimentoLote.isFinite || rendimentoLote <= 0) {
      throw const ValidationFailure('O rendimento do lote deve ser positivo.');
    }
    if (tipo != 'EC' && tipo != 'M') {
      throw const ValidationFailure('O responsÃ¡vel deve ser EC ou M.');
    }
  }

  Future<void> _validarCategoria(int categoriaId) async {
    final categorias =
        await _databaseService.categorias
            .filter((categoria) => categoria.id.equals(categoriaId))
            .get();
    if (categorias.isEmpty || !categorias.first.ativo) {
      throw const ValidationFailure(
        'Selecione uma categoria ativa para o produto.',
      );
    }
  }

  @override
  Future<List<Produto>> getProdutos({int? categoriaId}) async {
    try {
      if (categoriaId != null) {
        return await _databaseService.produtos
            .filter((f) => f.categoriaId.id.equals(categoriaId))
            .get();
      }
      return await _databaseService.produtos.get();
    } catch (e) {
      throw DatabaseFailure('Erro ao buscar produtos', exception: e);
    }
  }

  @override
  Future<Produto> getProdutoById(int id) async {
    try {
      final result =
          await _databaseService.produtos.filter((f) => f.id.equals(id)).get();
      if (result.isEmpty) {
        throw NotFoundFailure('Produto nÃ£o encontrado');
      }
      return result.first;
    } on Failure {
      rethrow;
    } catch (e) {
      throw DatabaseFailure('Erro ao buscar produto', exception: e);
    }
  }

  @override
  Future<Produto> createProduto({
    required String nome,
    String? descricao,
    required int categoriaId,
    required double preco,
    double precoCusto = 0,
    double markupPercentual = 100,
    double rendimentoLote = 1,
    required String tipo,
    bool ativo = true,
    bool controlaEstoque = false,
    String? observacoes,
  }) async {
    try {
      final nomeNormalizado = nome.trim();
      _validarDados(
        nome: nomeNormalizado,
        preco: preco,
        precoCusto: precoCusto,
        markupPercentual: markupPercentual,
        rendimentoLote: rendimentoLote,
        tipo: tipo,
      );
      await _validarCategoria(categoriaId);
      final existentes = await getProdutos(categoriaId: categoriaId);
      final duplicado =
          existentes
              .where(
                (produto) =>
                    produto.nome.trim().toLowerCase() ==
                    nomeNormalizado.toLowerCase(),
              )
              .firstOrNull;
      if (duplicado != null) {
        throw ValidationFailure(
          duplicado.ativo
              ? 'JÃ¡ existe este produto na categoria selecionada.'
              : 'Este produto estÃ¡ inativo. Reative e edite o cadastro existente.',
        );
      }

      final id = await _databaseService.produtos.create(
        (c) => c(
          nome: nomeNormalizado,
          descricao: Value(descricao),
          categoriaId: categoriaId,
          preco: Money.normalize(preco),
          precoCusto: Value(Money.normalize(precoCusto)),
          markupPercentual: Value(markupPercentual),
          rendimentoLote: Value(rendimentoLote),
          tipo: tipo,
          ativo: Value(ativo),
          controlaEstoque: Value(controlaEstoque),
          observacoes: Value(observacoes),
        ),
      );
      return await getProdutoById(id);
    } on Failure {
      rethrow;
    } catch (e) {
      throw DatabaseFailure('Erro ao criar produto', exception: e);
    }
  }

  @override
  Future<Produto> updateProduto(
    int id, {
    String? nome,
    String? descricao,
    int? categoriaId,
    double? preco,
    double? precoCusto,
    double? markupPercentual,
    double? rendimentoLote,
    String? tipo,
    bool? ativo,
    bool? controlaEstoque,
    String? observacoes,
  }) async {
    try {
      final atual = await getProdutoById(id);
      final proximoNome = (nome ?? atual.nome).trim();
      final proximaCategoria = categoriaId ?? atual.categoriaId;
      _validarDados(
        nome: proximoNome,
        preco: preco ?? atual.preco,
        precoCusto: precoCusto ?? atual.precoCusto,
        markupPercentual: markupPercentual ?? atual.markupPercentual,
        rendimentoLote: rendimentoLote ?? atual.rendimentoLote,
        tipo: tipo ?? atual.tipo,
      );
      if ((categoriaId != null && categoriaId != atual.categoriaId) ||
          (ativo == true && !atual.ativo)) {
        await _validarCategoria(proximaCategoria);
      }
      final existentes = await getProdutos(categoriaId: proximaCategoria);
      final duplicado =
          existentes
              .where(
                (produto) =>
                    produto.id != id &&
                    produto.nome.trim().toLowerCase() ==
                        proximoNome.toLowerCase(),
              )
              .firstOrNull;
      if (duplicado != null) {
        throw ValidationFailure(
          duplicado.ativo
              ? 'JÃ¡ existe este produto na categoria selecionada.'
              : 'JÃ¡ existe um cadastro inativo com este nome. Reative-o em vez de duplicar.',
        );
      }

      await _databaseService.produtos
          .filter((f) => f.id.equals(id))
          .update(
            (c) => c(
              nome: nome != null ? Value(proximoNome) : const Value.absent(),
              descricao:
                  descricao != null ? Value(descricao) : const Value.absent(),
              categoriaId:
                  categoriaId != null
                      ? Value(categoriaId)
                      : const Value.absent(),
              preco:
                  preco != null
                      ? Value(Money.normalize(preco))
                      : const Value.absent(),
              precoCusto:
                  precoCusto != null
                      ? Value(Money.normalize(precoCusto))
                      : const Value.absent(),
              markupPercentual:
                  markupPercentual != null
                      ? Value(markupPercentual)
                      : const Value.absent(),
              rendimentoLote:
                  rendimentoLote != null
                      ? Value(rendimentoLote)
                      : const Value.absent(),
              tipo: tipo != null ? Value(tipo) : const Value.absent(),
              ativo: ativo != null ? Value(ativo) : const Value.absent(),
              controlaEstoque:
                  controlaEstoque != null
                      ? Value(controlaEstoque)
                      : const Value.absent(),
              observacoes:
                  observacoes != null
                      ? Value(observacoes)
                      : const Value.absent(),
            ),
          );
      return await getProdutoById(id);
    } on Failure {
      rethrow;
    } catch (e) {
      throw DatabaseFailure('Erro ao atualizar produto', exception: e);
    }
  }

  @override
  Future<void> deleteProduto(int id) async {
    try {
      await _databaseService.db.transaction(() async {
        final produto =
            await _databaseService.produtos
                .filter((f) => f.id.equals(id))
                .get();
        if (produto.isEmpty) {
          throw NotFoundFailure('Produto nÃ£o encontrado');
        }

        final possuiRelacoes =
            (await _databaseService.itensCardapio
                    .filter((f) => f.produtoId.id.equals(id))
                    .get())
                .isNotEmpty ||
            (await _databaseService.itensPedido
                    .filter((f) => f.produtoId.id.equals(id))
                    .get())
                .isNotEmpty ||
            (await _databaseService.estoque
                    .filter((f) => f.produtoId.id.equals(id))
                    .get())
                .isNotEmpty ||
            (await _databaseService.movimentacoesEstoque
                    .filter((f) => f.produtoId.id.equals(id))
                    .get())
                .isNotEmpty ||
            (await _databaseService.produtoInsumos
                    .filter((f) => f.produtoId.id.equals(id))
                    .get())
                .isNotEmpty;

        if (possuiRelacoes) {
          throw const ValidationFailure(
            'Produto jÃ¡ utilizado. Inative-o para preservar o histÃ³rico.',
          );
        }

        await _databaseService.produtos.filter((f) => f.id.equals(id)).delete();
      });
    } on Failure {
      rethrow;
    } catch (e) {
      throw DatabaseFailure('Erro ao deletar produto', exception: e);
    }
  }
}

