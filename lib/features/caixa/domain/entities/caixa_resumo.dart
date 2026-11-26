class CaixaResumo {
  const CaixaResumo({
    required this.receitaEc,
    required this.receitaM,
    required this.receitaTotal,
    required this.receitaPix,
    required this.receitaCartao,
    required this.receitaDinheiro,
    required this.custoProdutos,
    required this.totalDespesas,
    required this.totalDescontos,
    required this.pedidosFinalizados,
    required this.pedidosCancelados,
    required this.pedidosEstornados,
    required this.pedidosEmAndamento,
    required this.produtosVendidos,
  });

  static const vazio = CaixaResumo(
    receitaEc: 0,
    receitaM: 0,
    receitaTotal: 0,
    receitaPix: 0,
    receitaCartao: 0,
    receitaDinheiro: 0,
    custoProdutos: 0,
    totalDespesas: 0,
    totalDescontos: 0,
    pedidosFinalizados: 0,
    pedidosCancelados: 0,
    pedidosEstornados: 0,
    pedidosEmAndamento: 0,
    produtosVendidos: 0,
  );

  final double receitaEc;
  final double receitaM;
  final double receitaTotal;
  final double receitaPix;
  final double receitaCartao;
  final double receitaDinheiro;
  final double custoProdutos;
  final double totalDespesas;
  final double totalDescontos;
  final int pedidosFinalizados;
  final int pedidosCancelados;
  final int pedidosEstornados;
  final int pedidosEmAndamento;
  final int produtosVendidos;

  double get lucro => receitaTotal - custoProdutos - totalDespesas;
}
