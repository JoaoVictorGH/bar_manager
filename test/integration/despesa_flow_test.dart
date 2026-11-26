import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:drift/drift.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/core/constants/enums.dart';
import 'package:bar_manager/features/despesas/data/repositories/despesa_repository_impl.dart';
import 'package:bar_manager/shared/services/database_service.dart';
import 'package:bar_manager/shared/services/failure.dart';

void main() {
  late AppDatabase database;
  late DatabaseService databaseService;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    databaseService = DatabaseService(database);
  });

  tearDown(() {
    database.close();
  });

  test('criar despesa fixa e variÃ¡vel', () async {
    final id1 = await databaseService.despesas.create(
      (c) => c(
        descricao: 'Aluguel',
        tipo: 'fixa',
        valor: 1500.0,
        data: '2026-07-25 10:00',
      ),
    );
    final id2 = await databaseService.despesas.create(
      (c) => c(
        descricao: 'Compra de carne',
        tipo: 'variavel',
        valor: 89.0,
        data: '2026-07-25 14:00',
      ),
    );

    expect(id1, greaterThan(0));
    expect(id2, greaterThan(0));

    final despesas = await databaseService.despesas.get();
    expect(despesas.length, 2);
  });

  test('filtrar despesas por data', () async {
    await databaseService.despesas.create(
      (c) => c(
        descricao: 'Despesa dia 25',
        tipo: 'fixa',
        valor: 100.0,
        data: '2026-07-25 10:00',
      ),
    );
    await databaseService.despesas.create(
      (c) => c(
        descricao: 'Despesa dia 26',
        tipo: 'variavel',
        valor: 50.0,
        data: '2026-07-26 10:00',
      ),
    );

    final despesasDia25 =
        await databaseService.db
            .customSelect(
              "SELECT * FROM despesas WHERE data LIKE '2026-07-25%'",
            )
            .get();
    expect(despesasDia25.length, 1);
    expect(despesasDia25.first.data['descricao'], 'Despesa dia 25');
  });

  test('atualizar despesa', () async {
    final id = await databaseService.despesas.create(
      (c) => c(
        descricao: 'Energia',
        tipo: 'fixa',
        valor: 200.0,
        data: '2026-07-25 10:00',
      ),
    );

    await databaseService.despesas
        .filter((f) => f.id.equals(id))
        .update((c) => c(valor: Value(250.0)));

    final updated =
        await databaseService.despesas.filter((f) => f.id.equals(id)).get();
    expect(updated.first.valor, 250.0);
  });

  test('excluir despesa', () async {
    final id = await databaseService.despesas.create(
      (c) => c(
        descricao: 'TemporÃ¡ria',
        tipo: 'variavel',
        valor: 10.0,
        data: '2026-07-25 10:00',
      ),
    );

    await databaseService.despesas.filter((f) => f.id.equals(id)).delete();

    final despesas = await databaseService.despesas.get();
    expect(despesas.length, 0);
  });

  test('total de despesas do dia', () async {
    await databaseService.despesas.create(
      (c) => c(
        descricao: 'Fixa 1',
        tipo: 'fixa',
        valor: 100.0,
        data: '2026-07-25 10:00',
      ),
    );
    await databaseService.despesas.create(
      (c) => c(
        descricao: 'VariÃ¡vel 1',
        tipo: 'variavel',
        valor: 50.0,
        data: '2026-07-25 14:00',
      ),
    );
    await databaseService.despesas.create(
      (c) => c(
        descricao: 'Outro dia',
        tipo: 'fixa',
        valor: 200.0,
        data: '2026-07-26 10:00',
      ),
    );

    final result =
        await databaseService.db
            .customSelect(
              "SELECT COALESCE(SUM(valor), 0) as total FROM despesas WHERE data LIKE '2026-07-25%'",
            )
            .get();

    final total = (result.first.data['total'] as num?)?.toDouble() ?? 0.0;
    expect(total, 150.0);
  });

  test(
    'consulta por perÃ­odo inclui despesas com horÃ¡rio no mesmo dia',
    () async {
      final repo = DespesaRepositoryImpl(databaseService);
      await repo.createDespesa(
        descricao: 'CarvÃ£o',
        tipo: DespesaTipo.variavel.value,
        valor: 35,
        data: '2026-07-25 19:30',
      );

      final despesas = await repo.getDespesasByPeriod(
        '2026-07-25',
        '2026-07-25',
      );

      expect(despesas, hasLength(1));
      expect(await repo.getTotalDespesasByDate('2026-07-25'), 35);
    },
  );

  test('despesa apÃ³ meia-noite pertence ao dia operacional aberto', () async {
    await databaseService.caixa.create(
      (c) =>
          c(dataAbertura: '2026-07-25 18:00', status: CaixaStatus.aberto.value),
    );
    final repo = DespesaRepositoryImpl(databaseService);
    final despesa = await repo.createDespesa(
      descricao: 'GÃ¡s',
      tipo: DespesaTipo.variavel.value,
      valor: 42,
      data: '2026-07-26 01:10',
    );

    expect(despesa.diaOperacional, '2026-07-25');
    expect(await repo.getTotalDespesasByDate('2026-07-25'), 42);
    expect(await repo.getTotalDespesasByDate('2026-07-26'), 0);
  });

  test('dia encerrado congela as despesas', () async {
    final caixaId = await databaseService.caixa.create(
      (caixa) => caixa(
        dataAbertura: '2026-07-25 18:00',
        status: CaixaStatus.aberto.value,
      ),
    );
    final repo = DespesaRepositoryImpl(databaseService);
    final despesa = await repo.createDespesa(
      descricao: 'CarvÃ£o',
      tipo: DespesaTipo.variavel.value,
      valor: 35,
      data: '2026-07-25 19:30',
    );
    await databaseService.caixa
        .filter((caixa) => caixa.id.equals(caixaId))
        .update(
          (caixa) => caixa(
            status: const Value('fechado'),
            dataFechamento: const Value('2026-07-26 01:00'),
          ),
        );

    await expectLater(
      repo.updateDespesa(despesa.id, valor: 40),
      throwsA(isA<ValidationFailure>()),
    );
    await expectLater(
      repo.deleteDespesa(despesa.id),
      throwsA(isA<ValidationFailure>()),
    );
    await expectLater(
      repo.createDespesa(
        descricao: 'Retroativa',
        tipo: DespesaTipo.fixa.value,
        valor: 10,
        data: '2026-07-25 20:00',
      ),
      throwsA(isA<ValidationFailure>()),
    );
    expect((await repo.getDespesaById(despesa.id))?.valor, 35);
  });
}

