import 'package:bar_manager/core/database/app_database.dart';

class DashboardMetrics {
  final int totalProdutos;
  final int totalCategorias;
  final int produtosAtivos;
  final int produtosEsgotados;
  final int estoqueBaixo;

  const DashboardMetrics({
    required this.totalProdutos,
    required this.totalCategorias,
    required this.produtosAtivos,
    required this.produtosEsgotados,
    required this.estoqueBaixo,
  });
}

class PedidosHojeMetrics {
  final int total;
  final int emAndamento;
  final int finalizados;
  final int cancelados;

  const PedidosHojeMetrics({
    required this.total,
    required this.emAndamento,
    required this.finalizados,
    required this.cancelados,
  });
}

class ReceitaHojeMetrics {
  final double receitaTotal;
  final double receitaEc;
  final double receitaM;
  final double receitaPix;
  final double receitaCartao;
  final double receitaDinheiro;
  final double ticketMedio;
  final int produtosVendidos;

  const ReceitaHojeMetrics({
    required this.receitaTotal,
    required this.receitaEc,
    required this.receitaM,
    required this.receitaPix,
    required this.receitaCartao,
    required this.receitaDinheiro,
    required this.ticketMedio,
    required this.produtosVendidos,
  });
}

class ProdutoVendido {
  final String nome;
  final String categoria;
  final String tipo;
  final int quantidade;
  final double receita;
  final double custo;

  const ProdutoVendido({
    required this.nome,
    this.categoria = '',
    this.tipo = '',
    required this.quantidade,
    this.receita = 0,
    this.custo = 0,
  });

  double get margem => receita - custo;
  double get margemPercentual => receita > 0 ? margem / receita * 100 : 0;
}

class CaixaMetrics {
  final String? status;
  final String? dataAbertura;
  final double saldoInicial;
  final double receitaTotal;

  const CaixaMetrics({
    this.status,
    this.dataAbertura,
    this.saldoInicial = 0,
    this.receitaTotal = 0,
  });
}

class ComparativoPeriodo {
  final double receitaAtual;
  final double receitaAnterior;
  final int pedidosAtual;
  final int pedidosAnterior;
  final double ticketMedioAtual;
  final double ticketMedioAnterior;

  const ComparativoPeriodo({
    required this.receitaAtual,
    required this.receitaAnterior,
    required this.pedidosAtual,
    required this.pedidosAnterior,
    required this.ticketMedioAtual,
    required this.ticketMedioAnterior,
  });

  double get variacaoReceita =>
      receitaAnterior > 0
          ? ((receitaAtual - receitaAnterior) / receitaAnterior * 100)
          : 0;
  double get variacaoPedidos =>
      pedidosAnterior > 0
          ? ((pedidosAtual - pedidosAnterior) / pedidosAnterior * 100)
          : 0;
}

class DespesasHojeMetrics {
  final double totalDespesas;
  final double despesasFixas;
  final double despesasVariaveis;
  final double lucroEstimado;

  const DespesasHojeMetrics({
    this.totalDespesas = 0,
    this.despesasFixas = 0,
    this.despesasVariaveis = 0,
    this.lucroEstimado = 0,
  });
}

class DashboardData {
  final DashboardMetrics metrics;
  final PedidosHojeMetrics pedidosHoje;
  final ReceitaHojeMetrics receitaHoje;
  final DespesasHojeMetrics despesasHoje;
  final List<ProdutoVendido> produtosMaisVendidos;
  final List<Pedido> ultimosPedidos;
  final CaixaMetrics caixa;
  final ComparativoPeriodo comparativo;

  const DashboardData({
    required this.metrics,
    required this.pedidosHoje,
    required this.receitaHoje,
    required this.despesasHoje,
    required this.produtosMaisVendidos,
    required this.ultimosPedidos,
    required this.caixa,
    required this.comparativo,
  });
}

class KpiDiario {
  final String data;
  final double receita;
  final double custo;
  final double despesas;
  final double lucro;
  final int pedidos;
  final double ticketMedio;
  const KpiDiario({
    required this.data,
    required this.receita,
    this.custo = 0,
    required this.despesas,
    required this.lucro,
    required this.pedidos,
    required this.ticketMedio,
  });
}

class HistoricoSemanal {
  final List<KpiDiario> dias;
  final double receitaTotal;
  final double custoTotal;
  final double despesasTotal;
  final double lucroTotal;
  final int totalPedidos;
  final double ticketMedio;
  const HistoricoSemanal({
    required this.dias,
    required this.receitaTotal,
    this.custoTotal = 0,
    required this.despesasTotal,
    required this.lucroTotal,
    required this.totalPedidos,
    required this.ticketMedio,
  });
}

class HistoricoMensal {
  final List<KpiDiario> dias;
  final double receitaTotal;
  final double custoTotal;
  final double despesasTotal;
  final double lucroTotal;
  final int totalPedidos;
  final double ticketMedio;
  final Map<String, double> receitaPorSemana;
  const HistoricoMensal({
    required this.dias,
    required this.receitaTotal,
    this.custoTotal = 0,
    required this.despesasTotal,
    required this.lucroTotal,
    required this.totalPedidos,
    required this.ticketMedio,
    required this.receitaPorSemana,
  });
}

