import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/features/estoque/data/repositories/estoque_repository_impl.dart';
import 'package:bar_manager/features/estoque/domain/repositories/estoque_repository.dart';
import 'package:bar_manager/core/database/app_database_service_provider.dart';

final estoqueRepositoryProvider = Provider<EstoqueRepository>((ref) {
  final dbService = ref.watch(databaseServiceProvider);
  return EstoqueRepositoryImpl(dbService);
});

final estoquesProvider = FutureProvider<List<EstoqueData>>((ref) async {
  final repository = ref.watch(estoqueRepositoryProvider);
  return repository.getEstoques();
});

final estoqueByProdutoProvider = FutureProvider.family<EstoqueData?, int>((
  ref,
  produtoId,
) async {
  final repository = ref.watch(estoqueRepositoryProvider);
  return repository.getEstoqueByProdutoId(produtoId);
});

final movimentacoesEstoqueProvider =
    FutureProvider.family<List<MovimentacoesEstoqueData>, int>((
      ref,
      produtoId,
    ) {
      return ref.watch(estoqueRepositoryProvider).getMovimentacoes(produtoId);
    });

final lotesEstoqueProvider =
    FutureProvider.family<List<LotesEstoqueData>, int>((ref, produtoId) {
      return ref.watch(estoqueRepositoryProvider).getLotes(produtoId);
    });

