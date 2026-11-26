import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/features/caixa/data/repositories/caixa_repository_impl.dart';
import 'package:bar_manager/features/caixa/domain/repositories/caixa_repository.dart';
import 'package:bar_manager/features/caixa/domain/usecases/abrir_caixa.dart';
import 'package:bar_manager/features/caixa/domain/usecases/fechar_caixa.dart';
import 'package:bar_manager/core/database/app_database_service_provider.dart';
import 'package:bar_manager/shared/services/historico_service_provider.dart';
import 'package:bar_manager/features/caixa/domain/entities/caixa_resumo.dart';

final caixaRepositoryProvider = Provider<CaixaRepository>((ref) {
  final dbService = ref.watch(databaseServiceProvider);
  final historico = ref.watch(historicoServiceProvider);
  return CaixaRepositoryImpl(dbService, historico);
});

final abrirCaixaUseCaseProvider = Provider<AbrirCaixaUseCase>((ref) {
  return AbrirCaixaUseCase(ref.watch(caixaRepositoryProvider));
});

final fecharCaixaUseCaseProvider = Provider<FecharCaixaUseCase>((ref) {
  return FecharCaixaUseCase(ref.watch(caixaRepositoryProvider));
});

final caixasProvider = FutureProvider<List<CaixaData>>((ref) async {
  final repository = ref.watch(caixaRepositoryProvider);
  return repository.getCaixas();
});

final caixaAbertoProvider = FutureProvider<CaixaData?>((ref) async {
  final repository = ref.watch(caixaRepositoryProvider);
  return repository.getCaixaAberto();
});

final caixaResumoAtualProvider = FutureProvider.family<CaixaResumo, int>((
  ref,
  caixaId,
) async {
  return ref.watch(caixaRepositoryProvider).getResumoAtual(caixaId);
});

final diaOperacionalProvider = FutureProvider<String>((ref) async {
  final caixa = await ref.watch(caixaAbertoProvider.future);
  if (caixa != null) return caixa.dataAbertura.substring(0, 10);

  final caixas = await ref.watch(caixasProvider.future);
  final hoje = DateTime.now();
  if (caixas.isNotEmpty) {
    final ultimo = caixas.reduce((a, b) => a.id > b.id ? a : b);
    if (ultimo.status == 'fechado') {
      final dataUltimo = DateTime.tryParse(
        ultimo.dataAbertura.substring(0, 10),
      );
      if (dataUltimo != null &&
          dataUltimo.year == hoje.year &&
          dataUltimo.month == hoje.month &&
          dataUltimo.day == hoje.day) {
        return hoje
            .add(const Duration(days: 1))
            .toIso8601String()
            .substring(0, 10);
      }
    }
  }
  return hoje.toIso8601String().substring(0, 10);
});

