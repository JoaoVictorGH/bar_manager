import 'package:bar_manager/shared/usecases/usecase.dart';
import 'package:bar_manager/features/caixa/domain/repositories/caixa_repository.dart';
import 'package:bar_manager/core/database/app_database.dart';

class AbrirCaixaParams {
  final String dataAbertura;
  final double saldoInicial;

  const AbrirCaixaParams({
    required this.dataAbertura,
    required this.saldoInicial,
  });
}

class AbrirCaixaUseCase implements UseCase<CaixaData, AbrirCaixaParams> {
  final CaixaRepository _repository;

  AbrirCaixaUseCase(this._repository);

  @override
  Future<CaixaData> call(AbrirCaixaParams params) async {
    final caixaAberto = await _repository.getCaixaAberto();
    if (caixaAberto != null) {
      throw StateError('JÃ¡ existe um caixa aberto');
    }

    return _repository.abrirCaixa(params.dataAbertura, params.saldoInicial);
  }
}

