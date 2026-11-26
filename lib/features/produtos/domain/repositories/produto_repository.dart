import 'package:bar_manager/core/database/app_database.dart';

abstract class ProdutoRepository {
  Future<List<Produto>> getProdutos({int? categoriaId});
  Future<Produto> getProdutoById(int id);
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
  });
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
  });
  Future<void> deleteProduto(int id);
}

