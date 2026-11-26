import 'package:bar_manager/core/database/app_database.dart';

class PressaoCusto {
  const PressaoCusto({
    required this.insumo,
    required this.unidade,
    required this.custoAtual,
    required this.custoAnterior,
    required this.variacaoPercentual,
    required this.produtosImpactados,
  });

  final String insumo;
  final String unidade;
  final double custoAtual;
  final double custoAnterior;
  final double variacaoPercentual;
  final int produtosImpactados;

  double get aumentoUnitario => custoAtual - custoAnterior;
}

abstract class RelatorioRepository {
  Future<List<Relatorio>> getRelatorios();
  Future<Relatorio> gerarRelatorio(
    String tipo,
    String dataInicio,
    String dataFim, {
    String? filtroEcM,
  });
  Future<void> deleteRelatorio(int id);
  Future<List<PressaoCusto>> getPressaoCustos(int dias);
}

