import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/core/constants/enums.dart';
import 'package:bar_manager/shared/services/database_service.dart';
import 'package:bar_manager/features/produtos/data/repositories/categoria_repository_impl.dart';
import 'package:bar_manager/features/produtos/data/repositories/produto_repository_impl.dart';
import 'package:bar_manager/features/estoque/data/repositories/estoque_repository_impl.dart';
import 'package:bar_manager/features/pedidos/data/repositories/pedido_repository_impl.dart';
import 'package:bar_manager/features/caixa/data/repositories/caixa_repository_impl.dart';
import 'package:bar_manager/features/dashboard/data/repositories/dashboard_repository_impl.dart';
import 'package:bar_manager/features/cardapio/data/repositories/cardapio_repository_impl.dart';

void main() {
  late AppDatabase database;
  late DatabaseService databaseService;
  late DashboardRepositoryImpl dashboardRepo;
  late int produtoEcId;
  late int produtoMId;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    databaseService = DatabaseService(database);
    final caixaRepo = CaixaRepositoryImpl(databaseService);
    dashboardRepo = DashboardRepositoryImpl(databaseService, caixaRepo);

    final catRepo = CategoriaRepositoryImpl(databaseService);
    final prodRepo = ProdutoRepositoryImpl(databaseService);
    final cat = await catRepo.createCategoria('Bar');

    final prodEc = await prodRepo.createProduto(
      nome: 'Chopp',
      categoriaId: cat.id,
      preco: 12.0,
      tipo: ProdutoTipo.ec.value,
    );
    produtoEcId = prodEc.id;

    final prodM = await prodRepo.createProduto(
      nome: 'Pastel',
      categoriaId: cat.id,
      preco: 15.0,
      tipo: ProdutoTipo.m.value,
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
    final dataAtual = DateTime.now().toIso8601String().substring(0, 10);
    final cardapios = CardapioRepositoryImpl(databaseService);
    final cardapio = await cardapios.createCardapio(
      'CardÃ¡pio do teste',
      dataAtual,
    );
    await cardapios.addItemToCardapio(
      cardapio.id,
      produtoEcId,
      200,
      prodEc.preco,
    );
    await cardapios.addItemToCardapio(
      cardapio.id,
      produtoMId,
      200,
      prodM.preco,
    );
  });

  tearDown(() {
    database.close();
  });

  test('getMetrics retorna contagens corretas', () async {
    final metrics = await dashboardRepo.getMetrics();
    expect(metrics.totalProdutos, 2);
    expect(metrics.totalCategorias, 1);
    expect(metrics.produtosAtivos, 2);
    expect(metrics.produtosEsgotados, 0);
    expect(metrics.estoqueBaixo, 0);
  });

  test('dashboard abre corretamente em instalaÃ§Ã£o sem cadastros', () async {
    await database.delete(database.itensCardapio).go();
    await database.delete(database.alocacoesLotePedido).go();
    await database.delete(database.lotesEstoque).go();
    await database.delete(database.movimentacoesEstoque).go();
    await database.delete(database.estoque).go();
    await database.delete(database.produtos).go();
    await database.delete(database.categorias).go();

    final dashboard = await dashboardRepo.getDashboardData();

    expect(dashboard.metrics.totalProdutos, 0);
    expect(dashboard.metrics.produtosAtivos, 0);
    expect(dashboard.metrics.totalCategorias, 0);
    expect(dashboard.pedidosHoje.total, 0);
    expect(dashboard.ultimosPedidos, isEmpty);
  });

  test('alerta de estoque ignora produtos inativos', () async {
    final estoque = EstoqueRepositoryImpl(databaseService);
    await estoque.updateQuantidadeMinima(produtoEcId, 300);
    await estoque.updateQuantidadeMinima(produtoMId, 300);
    await ProdutoRepositoryImpl(
      databaseService,
    ).updateProduto(produtoMId, ativo: false);

    final metrics = await dashboardRepo.getMetrics();
    expect(metrics.estoqueBaixo, 1);
    expect(metrics.produtosEsgotados, 0);
  });

  test('getPedidosHoje retorna 0 sem pedidos', () async {
    final hoje = await dashboardRepo.getPedidosHoje();
    expect(hoje.total, 0);
    expect(hoje.emAndamento, 0);
    expect(hoje.finalizados, 0);
  });

  test('getPedidosHoje conta pedidos corretamente', () async {
    await CaixaRepositoryImpl(databaseService).abrirCaixa(
      '${DateTime.now().toIso8601String().substring(0, 10)} 09:00',
      0,
    );
    final pedidoRepo = PedidoRepositoryImpl(
      databaseService,
      EstoqueRepositoryImpl(databaseService),
    );
    final hojeStr =
        '${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-${DateTime.now().day.toString().padLeft(2, '0')}';

    final p1 = await pedidoRepo.createPedido(dataAbertura: '$hojeStr 10:00');
    await pedidoRepo.addItemToPedido(p1.id, produtoEcId, 2, 12.0);
    await pedidoRepo.finalizarPedido(
      p1.id,
      '$hojeStr 11:00',
      24.0,
      tipoPagamento: 'Pix',
      receitaPix: 24,
    );

    await pedidoRepo.createPedido(dataAbertura: '$hojeStr 12:00');

    final pedidosHoje = await dashboardRepo.getPedidosHoje();
    expect(pedidosHoje.total, 2);
    expect(pedidosHoje.finalizados, 1);
    expect(pedidosHoje.emAndamento, 1);
  });

  test('getReceitaHoje retorna 0 sem pedidos finalizados', () async {
    final receita = await dashboardRepo.getReceitaHoje();
    expect(receita.receitaTotal, 0);
    expect(receita.receitaEc, 0);
    expect(receita.receitaM, 0);
  });

  test('getReceitaHoje calcula EC e M corretamente', () async {
    await CaixaRepositoryImpl(databaseService).abrirCaixa(
      '${DateTime.now().toIso8601String().substring(0, 10)} 09:00',
      0,
    );
    final pedidoRepo = PedidoRepositoryImpl(
      databaseService,
      EstoqueRepositoryImpl(databaseService),
    );
    final hojeStr =
        '${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-${DateTime.now().day.toString().padLeft(2, '0')}';

    final p1 = await pedidoRepo.createPedido(dataAbertura: '$hojeStr 10:00');
    await pedidoRepo.addItemToPedido(p1.id, produtoEcId, 3, 12.0);
    await pedidoRepo.addItemToPedido(p1.id, produtoMId, 2, 15.0);
    await pedidoRepo.finalizarPedido(
      p1.id,
      '$hojeStr 11:00',
      66.0,
      tipoPagamento: 'Pix',
      receitaPix: 66,
    );

    final receita = await dashboardRepo.getReceitaHoje();
    expect(receita.receitaEc, 36.0);
    expect(receita.receitaM, 30.0);
    expect(receita.receitaTotal, 66.0);
    expect(receita.ticketMedio, 66.0);
  });

  test('getReceitaHoje usa receita lÃ­quida apÃ³s desconto', () async {
    await CaixaRepositoryImpl(databaseService).abrirCaixa(
      '${DateTime.now().toIso8601String().substring(0, 10)} 09:00',
      0,
    );
    final pedidoRepo = PedidoRepositoryImpl(
      databaseService,
      EstoqueRepositoryImpl(databaseService),
    );
    final hojeStr = DateTime.now().toIso8601String().substring(0, 10);
    final pedido = await pedidoRepo.createPedido(
      dataAbertura: '$hojeStr 10:00',
    );
    await pedidoRepo.addItemToPedido(pedido.id, produtoEcId, 3, 12);
    await pedidoRepo.finalizarPedido(
      pedido.id,
      '$hojeStr 10:10',
      36,
      tipoPagamento: 'Pix',
      receitaPix: 30,
      desconto: 6,
    );

    final receita = await dashboardRepo.getReceitaHoje();
    expect(receita.receitaTotal, 30);
    expect(receita.receitaEc, 30);
    expect(receita.receitaPix, 30);
    final top = await dashboardRepo.getProdutosMaisVendidos();
    expect(top.single.receita, 30);
    expect(top.single.categoria, 'Bar');
    expect(top.single.tipo, 'EC');
  });

  test('getProdutosMaisVendidos retorna top 5', () async {
    await CaixaRepositoryImpl(databaseService).abrirCaixa(
      '${DateTime.now().toIso8601String().substring(0, 10)} 09:00',
      0,
    );
    final pedidoRepo = PedidoRepositoryImpl(
      databaseService,
      EstoqueRepositoryImpl(databaseService),
    );
    final hojeStr =
        '${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-${DateTime.now().day.toString().padLeft(2, '0')}';

    final p1 = await pedidoRepo.createPedido(dataAbertura: '$hojeStr 10:00');
    await pedidoRepo.addItemToPedido(p1.id, produtoEcId, 5, 12.0);
    await pedidoRepo.addItemToPedido(p1.id, produtoMId, 2, 15.0);
    await pedidoRepo.finalizarPedido(
      p1.id,
      '$hojeStr 11:00',
      90.0,
      tipoPagamento: 'Pix',
      receitaPix: 90,
    );

    final top = await dashboardRepo.getProdutosMaisVendidos();
    expect(top.length, 2);
    expect(top[0].nome, 'Chopp');
    expect(top[0].quantidade, 5);
    expect(top[0].receita, 60);
    expect(top[0].categoria, 'Bar');
    expect(top[0].tipo, 'EC');
    expect(top[1].nome, 'Pastel');
    expect(top[1].quantidade, 2);
  });

  test('getComparativoHoje retorna dados sem pedidos anteriores', () async {
    final comparativo = await dashboardRepo.getComparativoHoje();
    expect(comparativo.receitaAnterior, 0);
    expect(comparativo.pedidosAnterior, 0);
  });

  test('getCaixaMetrics retorna estado do caixa', () async {
    final metrics = await dashboardRepo.getCaixaMetrics();
    expect(metrics.status, isNull);

    final caixaRepo = CaixaRepositoryImpl(databaseService);
    await caixaRepo.abrirCaixa('2026-07-25 10:00', 100.0);

    final metricsComCaixa = await dashboardRepo.getCaixaMetrics();
    expect(metricsComCaixa.status, CaixaStatus.aberto.value);
    expect(metricsComCaixa.saldoInicial, 100.0);
  });

  test('fecharDia preserva dinheiro contado e calcula falta', () async {
    final caixaRepo = CaixaRepositoryImpl(databaseService);
    String storage(DateTime value) =>
        value.toIso8601String().substring(0, 16).replaceFirst('T', ' ');
    final agora = DateTime.now();
    await caixaRepo.abrirCaixa(
      storage(agora.subtract(const Duration(hours: 1))),
      0,
    );
    final pedidoRepo = PedidoRepositoryImpl(
      databaseService,
      EstoqueRepositoryImpl(databaseService),
    );
    final pedido = await pedidoRepo.createPedido(
      dataAbertura: storage(agora.subtract(const Duration(minutes: 40))),
    );
    await pedidoRepo.addItemToPedido(pedido.id, produtoEcId, 2, 12);
    await pedidoRepo.finalizarPedido(
      pedido.id,
      storage(agora.subtract(const Duration(minutes: 20))),
      24,
      tipoPagamento: 'Dinheiro',
      receitaDinheiro: 30,
      troco: 6,
    );

    await dashboardRepo.fecharDia(dinheiroContado: 20);
    final fechado = (await caixaRepo.getCaixas()).single;
    expect(fechado.dinheiroEsperado, 24);
    expect(fechado.dinheiroContado, 20);
    expect(fechado.diferencaCaixa, -4);
  });

  test('getDashboardData retorna todos os dados', () async {
    final data = await dashboardRepo.getDashboardData();
    expect(data.metrics.totalProdutos, 2);
    expect(data.pedidosHoje.total, 0);
    expect(data.receitaHoje.receitaTotal, 0);
    expect(data.produtosMaisVendidos, isEmpty);
    expect(data.ultimosPedidos, isEmpty);
  });

  test('dashboard lista pedidos recentes em qualquer estado', () async {
    final caixaRepo = CaixaRepositoryImpl(databaseService);
    await caixaRepo.abrirCaixa(
      '${DateTime.now().toIso8601String().substring(0, 10)} 18:00',
      0,
    );
    final pedidoRepo = PedidoRepositoryImpl(
      databaseService,
      EstoqueRepositoryImpl(databaseService),
    );
    final data = DateTime.now().toIso8601String().substring(0, 10);
    final finalizado = await pedidoRepo.createPedido(
      dataAbertura: '$data 18:10',
    );
    await pedidoRepo.addItemToPedido(finalizado.id, produtoEcId, 1, 12);
    await pedidoRepo.finalizarPedido(
      finalizado.id,
      '$data 18:15',
      12,
      tipoPagamento: 'Pix',
      receitaPix: 12,
    );
    final aberto = await pedidoRepo.createPedido(dataAbertura: '$data 18:20');

    final dashboard = await dashboardRepo.getDashboardData();

    expect(dashboard.ultimosPedidos.map((pedido) => pedido.id), [
      aberto.id,
      finalizado.id,
    ]);
    expect(dashboard.ultimosPedidos.last.status, PedidoStatus.finalizado.value);
  });

  test('mantem no resumo o turno encerrado hoje apos a meia-noite', () async {
    final hoje = DateTime.now();
    final ontem = hoje.subtract(const Duration(days: 1));
    String data(DateTime valor) =>
        '${valor.year}-${valor.month.toString().padLeft(2, '0')}-${valor.day.toString().padLeft(2, '0')}';
    await database
        .into(database.caixa)
        .insert(
          CaixaCompanion.insert(
            dataAbertura: '${data(ontem)} 18:00',
            status: CaixaStatus.fechado.value,
            dataFechamento: Value('${data(hoje)} 01:30'),
            saldoInicial: const Value(50),
          ),
        );

    final caixa = await dashboardRepo.getCaixaMetrics();
    expect(caixa.status, CaixaStatus.fechado.value);
    expect(caixa.dataAbertura, '${data(ontem)} 18:00');
    expect(caixa.saldoInicial, 50);
  });
}

