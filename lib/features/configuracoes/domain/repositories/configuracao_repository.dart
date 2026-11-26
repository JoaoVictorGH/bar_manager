import 'package:bar_manager/core/database/app_database.dart';

abstract class ConfiguracaoRepository {
  Future<Configuracoe?> getConfiguracao(String chave);
  Future<String?> getValor(String chave);
  Future<Configuracoe> setConfiguracao(String chave, String valor);
  Future<List<Configuracoe>> getAllConfiguracoes();
}

