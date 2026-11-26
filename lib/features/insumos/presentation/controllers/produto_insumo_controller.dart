import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/core/database/app_database_service_provider.dart';
import 'package:bar_manager/features/insumos/data/repositories/produto_insumo_repository_impl.dart';
import 'package:bar_manager/features/insumos/domain/repositories/produto_insumo_repository.dart';

final produtoInsumoRepositoryProvider = Provider<ProdutoInsumoRepository>((
  ref,
) {
  final db = ref.watch(databaseServiceProvider);
  return ProdutoInsumoRepositoryImpl(db);
});

final insumosByProdutoProvider =
    FutureProvider.family<List<ProdutoInsumo>, int>((ref, produtoId) {
      return ref
          .watch(produtoInsumoRepositoryProvider)
          .getInsumosByProduto(produtoId);
    });

final custoProdutoProvider = FutureProvider.family<double, int>((
  ref,
  produtoId,
) {
  return ref
      .watch(produtoInsumoRepositoryProvider)
      .calcularCustoProduto(produtoId);
});

