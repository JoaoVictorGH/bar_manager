import 'package:bar_manager/core/database/app_database.dart';

abstract class CompraInsumoRepository {
  Future<List<ComprasInsumo>> getCompras({int? insumoId});

  Future<ComprasInsumo> registrarCompra({
    required int insumoId,
    required double quantidade,
    required String unidadeCompra,
    required double valorTotal,
    required DateTime dataCompra,
    double? conteudoPorEmbalagem,
    String? observacoes,
  });

  Future<List<Produto>> getProdutosImpactados(int insumoId);

  Future<void> recalcularCustosImpactados(int insumoId);
}

