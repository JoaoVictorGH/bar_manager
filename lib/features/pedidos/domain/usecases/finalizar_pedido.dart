import 'package:bar_manager/shared/usecases/usecase.dart';
import 'package:bar_manager/features/pedidos/domain/repositories/pedido_repository.dart';
import 'package:bar_manager/core/database/app_database.dart';

class FinalizarPedidoParams {
  final int pedidoId;
  final String dataFechamento;
  final double valorTotal;
  final String? tipoPagamento;
  final double receitaPix;
  final double receitaCartao;
  final double receitaDinheiro;

  const FinalizarPedidoParams({
    required this.pedidoId,
    required this.dataFechamento,
    required this.valorTotal,
    this.tipoPagamento,
    this.receitaPix = 0,
    this.receitaCartao = 0,
    this.receitaDinheiro = 0,
  });
}

class FinalizarPedidoUseCase implements UseCase<Pedido, FinalizarPedidoParams> {
  final PedidoRepository _repository;

  FinalizarPedidoUseCase(this._repository);

  @override
  Future<Pedido> call(FinalizarPedidoParams params) async {
    if (params.valorTotal < 0) {
      throw ArgumentError('Valor total nÃ£o pode ser negativo');
    }

    return _repository.finalizarPedido(
      params.pedidoId,
      params.dataFechamento,
      params.valorTotal,
      tipoPagamento: params.tipoPagamento,
      receitaPix: params.receitaPix,
      receitaCartao: params.receitaCartao,
      receitaDinheiro: params.receitaDinheiro,
    );
  }
}

