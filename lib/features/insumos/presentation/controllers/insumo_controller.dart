import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/core/database/app_database_service_provider.dart';
import 'package:bar_manager/features/insumos/data/repositories/insumo_repository_impl.dart';
import 'package:bar_manager/features/insumos/domain/repositories/insumo_repository.dart';
import 'package:bar_manager/features/insumos/data/repositories/compra_insumo_repository_impl.dart';
import 'package:bar_manager/features/insumos/domain/repositories/compra_insumo_repository.dart';
import 'package:bar_manager/shared/services/historico_service_provider.dart';

final insumoRepositoryProvider = Provider<InsumoRepository>((ref) {
  final db = ref.watch(databaseServiceProvider);
  final historico = ref.watch(historicoServiceProvider);
  return InsumoRepositoryImpl(db, historico);
});

final insumosListProvider = FutureProvider<List<Insumo>>((ref) {
  return ref.watch(insumoRepositoryProvider).getInsumos();
});

final insumosAtivosProvider = FutureProvider<List<Insumo>>((ref) {
  return ref.watch(insumoRepositoryProvider).getInsumosAtivos();
});

final compraInsumoRepositoryProvider = Provider<CompraInsumoRepository>((ref) {
  return CompraInsumoRepositoryImpl(ref.watch(databaseServiceProvider));
});

final comprasInsumoProvider = FutureProvider.family<List<ComprasInsumo>, int?>((
  ref,
  insumoId,
) {
  return ref
      .watch(compraInsumoRepositoryProvider)
      .getCompras(insumoId: insumoId);
});

