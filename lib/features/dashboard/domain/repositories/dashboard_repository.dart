import 'package:bar_manager/features/dashboard/domain/entities/dashboard_data.dart';

abstract class DashboardRepository {
  Future<DashboardData> getDashboardData();
  Future<DashboardMetrics> getMetrics();
  Future<PedidosHojeMetrics> getPedidosHoje();
  Future<ReceitaHojeMetrics> getReceitaHoje();
  Future<DespesasHojeMetrics> getDespesasHoje();
  Future<List<ProdutoVendido>> getProdutosMaisVendidos();
  Future<CaixaMetrics> getCaixaMetrics();
  Future<ComparativoPeriodo> getComparativoHoje();
  Future<void> fecharDia({double? dinheiroContado});
  Future<HistoricoSemanal> getHistoricoSemanal();
  Future<HistoricoMensal> getHistoricoMensal(int ano, int mes);
}

