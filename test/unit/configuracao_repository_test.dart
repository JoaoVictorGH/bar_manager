import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/shared/services/database_service.dart';
import 'package:bar_manager/features/configuracoes/data/repositories/configuracao_repository_impl.dart';

void main() {
  late AppDatabase database;
  late DatabaseService databaseService;
  late ConfiguracaoRepositoryImpl configRepo;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    databaseService = DatabaseService(database);
    configRepo = ConfiguracaoRepositoryImpl(databaseService);
  });

  tearDown(() {
    database.close();
  });

  test('setConfiguracao cria nova configuracao', () async {
    final config = await configRepo.setConfiguracao(
      'nome_estabelecimento',
      'Bar do ZÃ©',
    );
    expect(config.chave, 'nome_estabelecimento');
    expect(config.valor, 'Bar do ZÃ©');
  });

  test('setConfiguracao atualiza configuracao existente', () async {
    await configRepo.setConfiguracao('tema', 'escuro');
    final updated = await configRepo.setConfiguracao('tema', 'claro');
    expect(updated.valor, 'claro');
  });

  test('getConfiguracao retorna configuracao', () async {
    await configRepo.setConfiguracao('chave_teste', 'valor_teste');
    final config = await configRepo.getConfiguracao('chave_teste');
    expect(config, isNotNull);
    expect(config!.valor, 'valor_teste');
  });

  test('getConfiguracao retorna null para chave inexistente', () async {
    final config = await configRepo.getConfiguracao('nao_existe');
    expect(config, isNull);
  });

  test('getValor retorna valor da chave', () async {
    await configRepo.setConfiguracao('chave_valor', 'meu_valor');
    final valor = await configRepo.getValor('chave_valor');
    expect(valor, 'meu_valor');
  });

  test('getValor retorna null para chave inexistente', () async {
    final valor = await configRepo.getValor('nao_existe');
    expect(valor, isNull);
  });

  test('getAllConfiguracoes lista todas', () async {
    await configRepo.setConfiguracao('cfg1', 'v1');
    await configRepo.setConfiguracao('cfg2', 'valor2');
    final all = await configRepo.getAllConfiguracoes();
    expect(all.length, 5);
  });
}

