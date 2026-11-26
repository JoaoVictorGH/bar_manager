import 'package:drift/drift.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/features/configuracoes/domain/repositories/configuracao_repository.dart';
import 'package:bar_manager/shared/services/database_service.dart';
import 'package:bar_manager/shared/services/failure.dart';

class ConfiguracaoRepositoryImpl implements ConfiguracaoRepository {
  final DatabaseService _databaseService;

  ConfiguracaoRepositoryImpl(this._databaseService);

  @override
  Future<Configuracoe?> getConfiguracao(String chave) async {
    try {
      final result =
          await _databaseService.configuracoes
              .filter((f) => f.chave.equals(chave))
              .get();
      return result.isNotEmpty ? result.first : null;
    } catch (e) {
      throw DatabaseFailure('Erro ao buscar configuraÃ§Ã£o', exception: e);
    }
  }

  @override
  Future<String?> getValor(String chave) async {
    try {
      final config = await getConfiguracao(chave);
      return config?.valor;
    } catch (e) {
      throw DatabaseFailure(
        'Erro ao buscar valor da configuraÃ§Ã£o',
        exception: e,
      );
    }
  }

  @override
  Future<Configuracoe> setConfiguracao(String chave, String valor) async {
    try {
      final existing = await getConfiguracao(chave);

      if (existing != null) {
        await _databaseService.configuracoes
            .filter((f) => f.id.equals(existing.id))
            .update(
              (c) => c(valor: Value(valor), updatedAt: Value(DateTime.now())),
            );
        final result =
            await _databaseService.configuracoes
                .filter((f) => f.chave.equals(chave))
                .get();
        return result.first;
      }

      final id = await _databaseService.configuracoes.create(
        (c) => c(chave: chave, valor: valor),
      );
      final result =
          await _databaseService.configuracoes
              .filter((f) => f.id.equals(id))
              .get();
      return result.first;
    } on Failure {
      rethrow;
    } catch (e) {
      throw DatabaseFailure('Erro ao salvar configuraÃ§Ã£o', exception: e);
    }
  }

  @override
  Future<List<Configuracoe>> getAllConfiguracoes() async {
    try {
      return await _databaseService.configuracoes.get();
    } catch (e) {
      throw DatabaseFailure('Erro ao carregar configuraÃ§Ãµes', exception: e);
    }
  }
}

