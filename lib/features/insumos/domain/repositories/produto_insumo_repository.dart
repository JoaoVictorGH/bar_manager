import 'package:bar_manager/core/database/app_database.dart';

abstract class ProdutoInsumoRepository {
  Future<List<ProdutoInsumo>> getInsumosByProduto(int produtoId);
  Future<ProdutoInsumo?> getProdutoInsumoById(int id);
  Future<ProdutoInsumo> addInsumoToProduto(
    int produtoId,
    int insumoId,
    double quantidade,
  );
  Future<ProdutoInsumo> updateProdutoInsumo(
    int id, {
    double? quantidade,
    int? insumoId,
  });
  Future<void> removeInsumoFromProduto(int id);
  Future<void> removeAllInsumosFromProduto(int produtoId);
  Future<double> calcularCustoProduto(int produtoId);
}

