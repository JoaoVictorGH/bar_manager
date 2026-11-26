import 'package:bar_manager/core/database/app_database.dart';

abstract class PedidoRepository {
  Future<List<Pedido>> getPedidos({String? status});
  Future<List<Pedido>> getPedidosByDate(String data, {String? status});
  Future<Pedido> getPedidoById(int id);
  Future<List<ItensPedidoData>> getItensByPedidoId(int pedidoId);
  Future<Pedido> createPedido({
    String? mesa,
    required String dataAbertura,
    String? observacoes,
  });
  Future<Pedido> createPedidoComItens({
    String? mesa,
    required String dataAbertura,
    String? observacoes,
    required Map<int, double> quantidadesPorProduto,
  });
  Future<ItensPedidoData> addItemToPedido(
    int pedidoId,
    int produtoId,
    double quantidade,
    double precoUnitario,
  );
  Future<List<ItensPedidoData>> addItensToPedido(
    int pedidoId,
    Map<int, double> quantidadesPorProduto,
  );
  Future<Pedido> finalizarPedido(
    int id,
    String dataFechamento,
    double valorTotal, {
    String? tipoPagamento,
    double receitaPix = 0,
    double receitaCartao = 0,
    double receitaDinheiro = 0,
    double troco = 0,
    double desconto = 0,
  });
  Future<Pedido> cancelarPedido(int id, String dataFechamento);
  Future<Pedido> estornarPedido(int id, String dataEstorno);
  Future<void> removeItemFromPedido(int itemId, int pedidoId);
  Future<void> updateItemQuantidade(
    int itemId,
    int pedidoId,
    double novaQuantidade,
    double precoUnitario,
  );
  Future<void> deletePedido(int id);
}

