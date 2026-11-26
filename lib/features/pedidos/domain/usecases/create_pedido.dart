import 'package:bar_manager/shared/usecases/usecase.dart';
import 'package:bar_manager/features/pedidos/domain/repositories/pedido_repository.dart';
import 'package:bar_manager/core/database/app_database.dart';

class CreatePedidoParams {
  final String? mesa;
  final String dataAbertura;
  final String? observacoes;

  const CreatePedidoParams({
    this.mesa,
    required this.dataAbertura,
    this.observacoes,
  });
}

class CreatePedidoUseCase implements UseCase<Pedido, CreatePedidoParams> {
  final PedidoRepository _repository;

  CreatePedidoUseCase(this._repository);

  @override
  Future<Pedido> call(CreatePedidoParams params) async {
    return _repository.createPedido(
      mesa: params.mesa,
      dataAbertura: params.dataAbertura,
      observacoes: params.observacoes,
    );
  }
}

