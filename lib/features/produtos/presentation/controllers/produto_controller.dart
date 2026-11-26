import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/core/database/app_database_service_provider.dart';
import 'package:bar_manager/features/produtos/data/repositories/produto_repository_impl.dart';
import 'package:bar_manager/features/produtos/domain/repositories/produto_repository.dart';

final produtoRepositoryProvider = Provider<ProdutoRepository>((ref) {
  return ProdutoRepositoryImpl(ref.watch(databaseServiceProvider));
});

final produtosListProvider = FutureProvider<List<Produto>>((ref) {
  return ref.watch(produtoRepositoryProvider).getProdutos();
});

final produtosByCategoriaProvider = FutureProvider.family<List<Produto>, int>((
  ref,
  categoriaId,
) {
  return ref
      .watch(produtoRepositoryProvider)
      .getProdutos(categoriaId: categoriaId);
});

