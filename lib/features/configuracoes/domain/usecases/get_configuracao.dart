import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/features/configuracoes/domain/repositories/configuracao_repository.dart';
import 'package:bar_manager/shared/usecases/usecase.dart';

class GetConfiguracaoParams {
  final String chave;

  GetConfiguracaoParams(this.chave);
}

class GetConfiguracao implements UseCase<Configuracoe?, GetConfiguracaoParams> {
  final ConfiguracaoRepository repository;

  GetConfiguracao(this.repository);

  @override
  Future<Configuracoe?> call(GetConfiguracaoParams params) {
    return repository.getConfiguracao(params.chave);
  }
}

