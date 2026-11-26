import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/features/configuracoes/domain/repositories/configuracao_repository.dart';
import 'package:bar_manager/shared/usecases/usecase.dart';

class SetConfiguracaoParams {
  final String chave;
  final String valor;

  SetConfiguracaoParams({required this.chave, required this.valor});
}

class SetConfiguracao implements UseCase<Configuracoe, SetConfiguracaoParams> {
  final ConfiguracaoRepository repository;

  SetConfiguracao(this.repository);

  @override
  Future<Configuracoe> call(SetConfiguracaoParams params) {
    return repository.setConfiguracao(params.chave, params.valor);
  }
}

