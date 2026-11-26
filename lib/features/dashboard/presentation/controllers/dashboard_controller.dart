import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/core/database/app_database_service_provider.dart';
import 'package:bar_manager/features/caixa/presentation/controllers/caixa_controller.dart';
import 'package:bar_manager/features/dashboard/data/repositories/dashboard_repository_impl.dart';
import 'package:bar_manager/features/dashboard/domain/entities/dashboard_data.dart';
import 'package:bar_manager/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:bar_manager/features/dashboard/domain/usecases/get_dashboard_data.dart';
import 'package:bar_manager/shared/usecases/usecase.dart';
import 'package:bar_manager/shared/services/user_error_message.dart';

final backupPendenteProvider = FutureProvider<bool>((ref) async {
  final db = ref.watch(databaseServiceProvider).db;
  final habilitado =
      await (db.select(db.configuracoes)..where(
        (t) => t.chave.equals('lembrete_backup_semanal'),
      )).getSingleOrNull();
  if (habilitado?.valor == 'false') return false;
  final ultimo =
      await (db.select(db.configuracoes)..where(
        (t) => t.chave.equals('ultimo_backup_compartilhavel'),
      )).getSingleOrNull();
  final data = DateTime.tryParse(ultimo?.valor ?? '');
  return data == null || DateTime.now().toUtc().difference(data).inDays >= 7;
});

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  final db = ref.watch(databaseServiceProvider);
  final caixaRepository = ref.watch(caixaRepositoryProvider);
  return DashboardRepositoryImpl(db, caixaRepository);
});

final getDashboardDataUseCaseProvider = Provider<GetDashboardDataUseCase>((
  ref,
) {
  return GetDashboardDataUseCase(ref.watch(dashboardRepositoryProvider));
});

class DashboardState {
  final DashboardData? data;
  final bool isLoading;
  final String? error;

  const DashboardState({this.data, this.isLoading = false, this.error});

  DashboardState copyWith({
    DashboardData? data,
    bool? isLoading,
    String? error,
  }) {
    return DashboardState(
      data: data ?? this.data,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }

  int get totalProdutos => data?.metrics.totalProdutos ?? 0;
  int get totalCategorias => data?.metrics.totalCategorias ?? 0;
  int get pedidosHoje => data?.pedidosHoje.total ?? 0;
  int get pedidosEmAndamento => data?.pedidosHoje.emAndamento ?? 0;
  int get pedidosFinalizados => data?.pedidosHoje.finalizados ?? 0;
  int get pedidosCancelados => data?.pedidosHoje.cancelados ?? 0;
  double get receitaHoje => data?.receitaHoje.receitaTotal ?? 0;
  double get receitaEc => data?.receitaHoje.receitaEc ?? 0;
  double get receitaM => data?.receitaHoje.receitaM ?? 0;
  double get receitaPix => data?.receitaHoje.receitaPix ?? 0;
  double get receitaCartao => data?.receitaHoje.receitaCartao ?? 0;
  double get receitaDinheiro => data?.receitaHoje.receitaDinheiro ?? 0;
  double get ticketMedio => data?.receitaHoje.ticketMedio ?? 0;
  int get produtosVendidos => data?.receitaHoje.produtosVendidos ?? 0;
  int get produtosEsgotados => data?.metrics.produtosEsgotados ?? 0;
  int get estoqueBaixo => data?.metrics.estoqueBaixo ?? 0;
  int get produtosAtivos => data?.metrics.produtosAtivos ?? 0;
  List<ProdutoVendido> get produtosMaisVendidos =>
      data?.produtosMaisVendidos ?? [];
  List<Pedido> get ultimosPedidos => data?.ultimosPedidos ?? [];
  String? get caixaStatus => data?.caixa.status;
  String? get caixaAbertura => data?.caixa.dataAbertura;
  double get caixaSaldoInicial => data?.caixa.saldoInicial ?? 0;
  double get caixaReceitaTotal => data?.caixa.receitaTotal ?? 0;
  ComparativoPeriodo? get comparativo => data?.comparativo;
  double get despesasHoje => data?.despesasHoje.totalDespesas ?? 0;
  double get despesasFixas => data?.despesasHoje.despesasFixas ?? 0;
  double get despesasVariaveis => data?.despesasHoje.despesasVariaveis ?? 0;
  double get lucroEstimado => data?.despesasHoje.lucroEstimado ?? 0;
}

class DashboardController extends StateNotifier<DashboardState> {
  final DashboardRepository _repository;
  final GetDashboardDataUseCase _getDashboardData;

  DashboardController(this._repository, this._getDashboardData)
    : super(const DashboardState(isLoading: true));

  Future<void> loadDashboard() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final data = await _getDashboardData(NoParams());
      state = DashboardState(data: data);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: userErrorMessage(e));
    }
  }

  Future<void> fecharDia({double? dinheiroContado}) async {
    try {
      await _repository.fecharDia(dinheiroContado: dinheiroContado);
      await loadDashboard();
    } catch (e) {
      state = state.copyWith(error: userErrorMessage(e));
    }
  }
}

final dashboardControllerProvider =
    StateNotifierProvider.autoDispose<DashboardController, DashboardState>((
      ref,
    ) {
      final repository = ref.watch(dashboardRepositoryProvider);
      final getDashboardData = ref.watch(getDashboardDataUseCaseProvider);
      final controller = DashboardController(repository, getDashboardData);
      Future.microtask(controller.loadDashboard);
      return controller;
    });

final historicoSemanalProvider = FutureProvider.autoDispose<HistoricoSemanal>((
  ref,
) async {
  final repo = ref.read(dashboardRepositoryProvider);
  return repo.getHistoricoSemanal();
});

final historicoMensalProvider = FutureProvider.autoDispose
    .family<HistoricoMensal, ({int ano, int mes})>((ref, params) async {
      final repo = ref.read(dashboardRepositoryProvider);
      return repo.getHistoricoMensal(params.ano, params.mes);
    });

