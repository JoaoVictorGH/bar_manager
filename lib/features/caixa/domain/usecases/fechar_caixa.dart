import 'package:bar_manager/shared/usecases/usecase.dart';
import 'package:bar_manager/features/caixa/domain/repositories/caixa_repository.dart';
import 'package:bar_manager/core/database/app_database.dart';

class FecharCaixaParams {
  final int caixaId;
  final String dataFechamento;
  final double saldoFinal;
  final double receitaEc;
  final double receitaM;
  final double receitaTotal;
  final int pedidosFinalizados;
  final int pedidosCancelados;
  final String? observacoes;

  const FecharCaixaParams({
    required this.caixaId,
    required this.dataFechamento,
    required this.saldoFinal,
    required this.receitaEc,
    required this.receitaM,
    required this.receitaTotal,
    required this.pedidosFinalizados,
    required this.pedidosCancelados,
    this.observacoes,
  });
}

class FecharCaixaUseCase implements UseCase<CaixaData, FecharCaixaParams> {
  final CaixaRepository _repository;

  FecharCaixaUseCase(this._repository);

  @override
  Future<CaixaData> call(FecharCaixaParams params) async {
    return _repository.fecharCaixa(
      params.caixaId,
      params.dataFechamento,
      params.saldoFinal,
      params.receitaEc,
      params.receitaM,
      params.receitaTotal,
      params.pedidosFinalizados,
      params.pedidosCancelados,
      params.observacoes,
    );
  }
}

