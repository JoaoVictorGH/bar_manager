import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/core/constants/enums.dart';
import 'package:bar_manager/shared/services/database_service.dart';
import 'package:bar_manager/shared/services/historico_service.dart';

void main() {
  late AppDatabase database;
  late DatabaseService databaseService;
  late HistoricoService historicoService;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    databaseService = DatabaseService(database);
    historicoService = HistoricoService(databaseService);
  });

  tearDown(() {
    database.close();
  });

  test('registrar aÃ§Ã£o cria registro no historico', () async {
    await historicoService.registrar(
      entidade: 'Pedido',
      entidadeId: 1,
      acao: HistoricoAcao.criar,
      dadosNovos: {'mesa': '01', 'valor': 50.0},
    );

    final registros = await databaseService.historico.get();
    expect(registros.length, 1);
    expect(registros[0].entidade, 'Pedido');
    expect(registros[0].entidadeId, 1);
    expect(registros[0].acao, HistoricoAcao.criar.value);
    expect(registros[0].dadosNovos, isNotNull);
  });

  test('registrar mÃºltiplas aÃ§Ãµes', () async {
    await historicoService.registrar(
      entidade: 'Pedido',
      entidadeId: 1,
      acao: HistoricoAcao.criar,
    );
    await historicoService.registrar(
      entidade: 'Pedido',
      entidadeId: 1,
      acao: HistoricoAcao.finalizar,
      dadosAnteriores: {'status': 'em_andamento'},
      dadosNovos: {'status': 'finalizado', 'valorTotal': 100.0},
    );
    await historicoService.registrar(
      entidade: 'Caixa',
      entidadeId: 1,
      acao: HistoricoAcao.criar,
    );

    final registros = await databaseService.historico.get();
    expect(registros.length, 3);

    final pedidos = registros.where((r) => r.entidade == 'Pedido').toList();
    expect(pedidos.length, 2);
  });

  test('falha no historico nÃ£o quebra o fluxo', () async {
    await database.close();

    // NÃ£o deve lanÃ§ar exceÃ§Ã£o
    await historicoService.registrar(
      entidade: 'Teste',
      acao: HistoricoAcao.criar,
    );
  });
}

