import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/shared/services/database_service.dart';
import 'package:bar_manager/features/produtos/data/repositories/categoria_repository_impl.dart';
import 'package:bar_manager/features/produtos/data/repositories/produto_repository_impl.dart';
import 'package:bar_manager/features/pedidos/data/repositories/pedido_repository_impl.dart';
import 'package:bar_manager/features/estoque/data/repositories/estoque_repository_impl.dart';
import 'package:bar_manager/features/caixa/data/repositories/caixa_repository_impl.dart';
import 'package:bar_manager/features/cardapio/data/repositories/cardapio_repository_impl.dart';
import 'package:bar_manager/features/despesas/data/repositories/despesa_repository_impl.dart';
import 'package:bar_manager/core/constants/enums.dart';
import 'package:bar_manager/shared/services/failure.dart';

void main() {
  late AppDatabase database;
  late DatabaseService databaseService;
  late CaixaRepositoryImpl caixaRepo;
  late PedidoRepositoryImpl pedidoRepo;
  late int produtoEcId;
  late int produtoMId;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    databaseService = DatabaseService(database);
    caixaRepo = CaixaRepositoryImpl(databaseService);
    pedidoRepo = PedidoRepositoryImpl(
      databaseService,
      EstoqueRepositoryImpl(databaseService),
    );

    final catRepo = CategoriaRepositoryImpl(databaseService);
    final prodRepo = ProdutoRepositoryImpl(databaseService);
    final cat = await catRepo.createCategoria('Teste');

    final prodEc = await prodRepo.createProduto(
      nome: 'Produto EC',
      categoriaId: cat.id,
      preco: 10.0,
      precoCusto: 4.0,
      tipo: 'EC',
    );
    produtoEcId = prodEc.id;

    final prodM = await prodRepo.createProduto(
      nome: 'Produto M',
      categoriaId: cat.id,
      preco: 20.0,
      tipo: 'M',
    );
    produtoMId = prodM.id;
    final estoque = EstoqueRepositoryImpl(databaseService);
    await estoque.ajustarEstoque(
      produtoEcId,
      MovimentacaoTipo.entrada.value,
      200,
      'Estoque de teste',
    );
    await estoque.ajustarEstoque(
      produtoMId,
      MovimentacaoTipo.entrada.value,
      200,
      'Estoque de teste',
    );
    final cardapios = CardapioRepositoryImpl(databaseService);
    final cardapio = await cardapios.createCardapio(
      'CardÃ¡pio do teste',
      '2026-07-14',
    );
    await cardapios.addItemToCardapio(
      cardapio.id,
      produtoEcId,
      100,
      prodEc.preco,
    );
    await cardapios.addItemToCardapio(
      cardapio.id,
      produtoMId,
      100,
      prodM.preco,
    );
  });

  tearDown(() {
    database.close();
  });

  test('abrir caixa cria caixa aberto', () async {
    final caixa = await caixaRepo.abrirCaixa('2026-07-14', 100.0);
    expect(caixa.status, 'aberto');
    expect(caixa.saldoInicial, 100.0);
  });

  test('nÃ£o abre caixa com saldo inicial negativo', () async {
    await expectLater(
      caixaRepo.abrirCaixa('2026-07-14', -1),
      throwsA(isA<ValidationFailure>()),
    );
  });

  test('nÃ£o abre caixa com data invÃ¡lida', () async {
    await expectLater(
      caixaRepo.abrirCaixa('data invÃ¡lida', 0),
      throwsA(isA<ValidationFailure>()),
    );
  });

  test('nÃ£o fecha caixa antes da abertura', () async {
    final caixa = await caixaRepo.abrirCaixa('2026-07-14 18:00', 0);

    await expectLater(
      caixaRepo.fecharCaixa(
        caixa.id,
        '2026-07-14 17:59',
        0,
        0,
        0,
        0,
        0,
        0,
        null,
      ),
      throwsA(isA<ValidationFailure>()),
    );
    expect((await caixaRepo.getCaixaAberto())?.id, caixa.id);
  });

  test(
    'pedido pendente bloqueia fechamento sem gravar resultados parciais',
    () async {
      final caixa = await caixaRepo.abrirCaixa('2026-07-14 18:00', 20);
      await pedidoRepo.createPedido(dataAbertura: '2026-07-14 18:10');

      await expectLater(
        caixaRepo.fecharCaixa(
          caixa.id,
          '2026-07-14 20:00',
          20,
          0,
          0,
          0,
          0,
          0,
          null,
        ),
        throwsA(isA<ValidationFailure>()),
      );

      expect((await caixaRepo.getCaixaAberto())?.id, caixa.id);
      expect(await databaseService.kPIs.get(), isEmpty);
      expect(await databaseService.relatorios.get(), isEmpty);
      expect(await databaseService.fechamentosCaixa.get(), isEmpty);
    },
  );

  test('nÃ£o reabre o mesmo dia operacional depois do fechamento', () async {
    final aberto = await caixaRepo.abrirCaixa('2026-07-14 18:00', 0);
    await caixaRepo.fecharCaixa(
      aberto.id,
      '2026-07-15 01:00',
      0,
      0,
      0,
      0,
      0,
      0,
      null,
    );

    expect(
      () => caixaRepo.abrirCaixa('2026-07-14 22:00', 0),
      throwsA(isA<ValidationFailure>()),
    );
  });

  test('getCaixaAberto retorna caixa aberto', () async {
    await caixaRepo.abrirCaixa('2026-07-14', 50.0);
    final caixa = await caixaRepo.getCaixaAberto();
    expect(caixa, isNotNull);
    expect(caixa!.status, 'aberto');
  });

  test('getCaixaAberto retorna null se nÃ£o hÃ¡ caixa aberto', () async {
    final caixa = await caixaRepo.getCaixaAberto();
    expect(caixa, isNull);
  });

  test('fecharCaixa computa dados reais dos pedidos', () async {
    await caixaRepo.abrirCaixa('2026-07-14', 0.0);
    final caixa = await caixaRepo.getCaixaAberto();
    expect(caixa, isNotNull);

    final pedido = await pedidoRepo.createPedido(dataAbertura: '2026-07-14');
    await pedidoRepo.addItemToPedido(pedido.id, produtoEcId, 2, 10.0);
    await pedidoRepo.addItemToPedido(pedido.id, produtoMId, 3, 20.0);

    await pedidoRepo.finalizarPedido(
      pedido.id,
      '2026-07-14',
      80.0,
      tipoPagamento: 'Pix',
      receitaPix: 80,
    );

    final fechado = await caixaRepo.fecharCaixa(
      caixa!.id,
      '2026-07-14',
      200.0,
      20.0,
      60.0,
      80.0,
      1,
      0,
      null,
    );

    expect(fechado.status, 'fechado');
    expect(fechado.saldoFinal, 200.0);
    expect(fechado.receitaEc, 20.0);
    expect(fechado.receitaM, 60.0);
    expect(fechado.receitaTotal, 80.0);
    expect(fechado.pedidosFinalizados, 1);
    expect(fechado.pedidosCancelados, 0);

    final kpis = await databaseService.kPIs.get();
    expect(kpis.length, 1);
    expect(kpis[0].receitaTotal, 80.0);

    final relatorios = await databaseService.relatorios.get();
    expect(relatorios.length, 1);
    expect(relatorios[0].receitaTotal, 80.0);
  });

  test('fecharCaixa sem pedidos', () async {
    await caixaRepo.abrirCaixa('2026-07-14', 0.0);
    final caixa = await caixaRepo.getCaixaAberto();
    expect(caixa, isNotNull);

    final fechado = await caixaRepo.fecharCaixa(
      caixa!.id,
      '2026-07-14',
      0.0,
      0.0,
      0.0,
      0.0,
      0,
      0,
      null,
    );

    expect(fechado.receitaTotal, 0.0);
    expect(fechado.pedidosFinalizados, 0);
  });

  test(
    'fechamento usa receita lÃ­quida, custo congelado e despesa apÃ³s meia-noite',
    () async {
      await ProdutoRepositoryImpl(
        databaseService,
      ).updateProduto(produtoEcId, precoCusto: 4);
      await caixaRepo.abrirCaixa('2026-07-14 18:00', 0);
      final pedido = await pedidoRepo.createPedido(
        dataAbertura: '2026-07-14 20:00',
      );
      await pedidoRepo.addItemToPedido(pedido.id, produtoEcId, 2, 10);
      await pedidoRepo.finalizarPedido(
        pedido.id,
        '2026-07-14 20:10',
        20,
        tipoPagamento: 'Pix',
        receitaPix: 15,
        desconto: 5,
      );
      await DespesaRepositoryImpl(databaseService).createDespesa(
        descricao: 'Despesa da madrugada',
        tipo: 'variavel',
        valor: 3,
        data: '2026-07-15 00:30',
      );

      final caixa = (await caixaRepo.getCaixaAberto())!;
      final fechado = await caixaRepo.fecharCaixa(
        caixa.id,
        '2026-07-15 01:00',
        0,
        0,
        0,
        0,
        0,
        0,
        null,
        dinheiroContado: 0,
      );

      expect(fechado.receitaEc, 15);
      expect(fechado.receitaTotal, 15);
      final kpi = (await databaseService.kPIs.get()).single;
      expect(kpi.dataReferencia, '2026-07-14');
      expect(kpi.custoProdutos, 8);
      expect(kpi.totalDespesas, 3);
      expect(kpi.totalDescontos, 5);
      expect(kpi.lucroEstimado, 4);
      final relatorio = (await databaseService.relatorios.get()).single;
      expect(relatorio.lucroEstimado, 4);
      final fechamento = (await databaseService.fechamentosCaixa.get()).single;
      expect(fechamento.resumo, contains('Custo vendido: R\$ 8.00'));
      expect(fechamento.resumo, contains('Descontos: R\$ 5.00'));
      expect(fechamento.resumo, contains('Lucro: R\$ 4.00'));
    },
  );

  test('getCaixas lista todos os caixas', () async {
    await caixaRepo.abrirCaixa('2026-07-14', 100.0);
    await caixaRepo.fecharCaixa(
      (await caixaRepo.getCaixaAberto())!.id,
      '2026-07-14',
      200.0,
      50.0,
      30.0,
      80.0,
      1,
      0,
      null,
    );

    final caixas = await caixaRepo.getCaixas();
    expect(caixas.length, 1);
  });
}

