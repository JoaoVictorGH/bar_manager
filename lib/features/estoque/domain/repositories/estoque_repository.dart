import 'package:bar_manager/core/database/app_database.dart';

enum OrigemEntradaEstoque { producao, compraPronta, legado }

extension OrigemEntradaEstoqueValue on OrigemEntradaEstoque {
  String get value => switch (this) {
    OrigemEntradaEstoque.producao => 'producao',
    OrigemEntradaEstoque.compraPronta => 'compra_pronta',
    OrigemEntradaEstoque.legado => 'legado',
  };
}

class ConsumoLoteEstoque {
  const ConsumoLoteEstoque({
    required this.loteId,
    required this.quantidade,
    required this.custoUnitario,
  });

  final int loteId;
  final double quantidade;
  final double custoUnitario;
}

class ResultadoConsumoEstoque {
  const ResultadoConsumoEstoque(this.alocacoes);

  final List<ConsumoLoteEstoque> alocacoes;

  double get quantidadeTotal => alocacoes.fold(0, (s, a) => s + a.quantidade);
  double get custoTotal => alocacoes.fold(
    0,
    (s, a) => s + (a.quantidade * a.custoUnitario),
  );
  double get custoUnitarioMedio =>
      quantidadeTotal == 0 ? 0 : custoTotal / quantidadeTotal;
}

abstract class EstoqueRepository {
  Future<List<EstoqueData>> getEstoques();
  Future<EstoqueData?> getEstoqueByProdutoId(int produtoId);
  Future<List<MovimentacoesEstoqueData>> getMovimentacoes(int produtoId);
  Future<List<LotesEstoqueData>> getLotes(int produtoId);
  Future<EstoqueData> ajustarEstoque(
    int produtoId,
    String tipo,
    double quantidade,
    String? observacao, {
    double? quantidadeMinima,
    int? pedidoId,
    OrigemEntradaEstoque origem = OrigemEntradaEstoque.producao,
    double? valorTotalEntrada,
  });
  Future<ResultadoConsumoEstoque> consumirFifoParaPedido(
    int produtoId,
    double quantidade,
    int pedidoId,
  );
  Future<void> vincularConsumoAoItem({
    required int itemPedidoId,
    required int pedidoId,
    required int produtoId,
    required ResultadoConsumoEstoque consumo,
  });
  Future<void> devolverConsumoDoItem({
    required int itemPedidoId,
    required int pedidoId,
    required int produtoId,
    required double quantidade,
    required String observacao,
  });
  Future<EstoqueData> updateQuantidadeMinima(
    int produtoId,
    double quantidadeMinima,
  );
  Future<void> deleteEstoque(int produtoId);
}

