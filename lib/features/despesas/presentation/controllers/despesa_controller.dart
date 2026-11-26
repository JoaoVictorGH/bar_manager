import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/core/database/app_database_service_provider.dart';
import 'package:bar_manager/features/despesas/data/repositories/despesa_repository_impl.dart';
import 'package:bar_manager/features/despesas/domain/repositories/despesa_repository.dart';
import 'package:bar_manager/shared/services/historico_service_provider.dart';
import 'package:intl/intl.dart';

final despesaRepositoryProvider = Provider<DespesaRepository>((ref) {
  final db = ref.watch(databaseServiceProvider);
  final historico = ref.watch(historicoServiceProvider);
  return DespesaRepositoryImpl(db, historico);
});

final despesasHojeProvider = FutureProvider<List<Despesa>>((ref) {
  final hoje = DateFormat('yyyy-MM-dd').format(DateTime.now());
  return ref.watch(despesaRepositoryProvider).getDespesasByDate(hoje);
});

final totalDespesasHojeProvider = FutureProvider<double>((ref) async {
  final hoje = DateFormat('yyyy-MM-dd').format(DateTime.now());
  return ref.watch(despesaRepositoryProvider).getTotalDespesasByDate(hoje);
});

final despesasByPeriodProvider =
    FutureProvider.family<List<Despesa>, ({String inicio, String fim})>((
      ref,
      params,
    ) {
      return ref
          .watch(despesaRepositoryProvider)
          .getDespesasByPeriod(params.inicio, params.fim);
    });

