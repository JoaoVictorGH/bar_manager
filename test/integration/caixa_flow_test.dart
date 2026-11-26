import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/core/constants/enums.dart';
import 'package:bar_manager/shared/services/database_service.dart';
import 'package:bar_manager/features/produtos/data/repositories/categoria_repository_impl.dart';
import 'package:bar_manager/features/produtos/data/repositories/produto_repository_impl.dart';
import 'package:bar_manager/features/estoque/data/repositories/estoque_repository_impl.dart';
import 'package:bar_manager/features/pedidos/data/repositories/pedido_repository_impl.dart';
import 'package:bar_manager/features/caixa/data/repositories/caixa_repository_impl.dart';
import 'package:bar_manager/features/cardapio/data/repositories/cardapio_repository_impl.dart';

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
      500,
      'Estoque de teste',
    );
    await estoque.ajustarEstoque(
      produtoMId,
      MovimentacaoTipo.entrada.value,
      500,
      'Estoque de teste',
    );
    final cardapios = CardapioRepositoryImpl(databaseService);
    for (final data in ['2026-07-25', '2026-07-26']) {
      final cardapio = await cardapios.createCardapio('CardÃ¡pio $data', data);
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
    }
  });

  tearDown(() {
    database.close();
  });

  test(
    'fluxo completo do dia: abrir caixa â†’ pedidos â†’ fechar caixa â†’ KPIs e relatÃ³rios gerados',
    () async {
      await caixaRepo.abrirCaixa('2026-07-25 10:00', 200.0);

      final pedido1 = await pedidoRepo.createPedido(
        dataAbertura: '2026-07-25 10:30',
      );
      await pedidoRepo.addItemToPedido(pedido1.id, produtoEcId, 4, 12.0);
      await pedidoRepo.addItemToPedido(pedido1.id, produtoMId, 2, 15.0);
      await pedidoRepo.finalizarPedido(
        pedido1.id,
        '2026-07-25 11:30',
        78.0,
        tipoPagamento: 'Pix',
        receitaPix: 78,
      );

      final pedido2 = await pedidoRepo.createPedido(
        dataAbertura: '2026-07-25 12:00',
      );
      await pedidoRepo.addItemToPedido(pedido2.id, produtoMId, 3, 15.0);
      await pedidoRepo.finalizarPedido(
        pedido2.id,
        '2026-07-25 13:00',
        45.0,
        tipoPagamento: 'Pix',
        receitaPix: 45,
      );

      final pedido3 = await pedidoRepo.createPedido(
        dataAbertura: '2026-07-25 14:00',
      );
      await pedidoRepo.addItemToPedido(pedido3.id, produtoEcId, 2, 12.0);
      await pedidoRepo.cancelarPedido(pedido3.id, '2026-07-25 14:30');

      final caixa = await caixaRepo.getCaixaAberto();
      expect(caixa, isNotNull);

      final fechado = await caixaRepo.fecharCaixa(
        caixa!.id,
        '2026-07-25 18:00',
        323.0,
        0,
        0,
        0,
        0,
        0,
        'Fechamento do dia',
      );

      expect(fechado.status, CaixaStatus.fechado.value);
      expect(fechado.receitaEc, 48.0);
      expect(fechado.receitaM, 75.0);
      expect(fechado.receitaTotal, 123.0);
      expect(fechado.pedidosFinalizados, 2);
      expect(fechado.pedidosCancelados, 1);

      final fechamentos = await databaseService.fechamentosCaixa.get();
      expect(fechamentos.length, 1);
      expect(fechamentos[0].receitaTotal, 123.0);

      final kpis = await databaseService.kPIs.get();
      expect(kpis.length, 1);
      expect(kpis[0].receitaTotal, 123.0);
      expect(kpis[0].totalPedidos, 2);

      final relatorios = await databaseService.relatorios.get();
      expect(relatorios.length, 1);
      expect(relatorios[0].receitaTotal, 123.0);

      final pedidosArquivados = await databaseService.pedidos.get();
      final arquivados = pedidosArquivados.where((p) => p.arquivado).toList();
      expect(arquivados.length, 3);
    },
  );

  test('dois dias consecutivos: cada dia gera seus KPIs', () async {
    await caixaRepo.abrirCaixa('2026-07-25 10:00', 100.0);
    final p1 = await pedidoRepo.createPedido(dataAbertura: '2026-07-25 10:30');
    await pedidoRepo.addItemToPedido(p1.id, produtoEcId, 2, 12.0);
    await pedidoRepo.finalizarPedido(
      p1.id,
      '2026-07-25 11:00',
      24.0,
      tipoPagamento: 'Pix',
      receitaPix: 24,
    );
    await caixaRepo.fecharCaixa(
      (await caixaRepo.getCaixaAberto())!.id,
      '2026-07-25 18:00',
      124.0,
      24.0,
      0,
      24.0,
      1,
      0,
      null,
    );

    await caixaRepo.abrirCaixa('2026-07-26 10:00', 124.0);
    final p2 = await pedidoRepo.createPedido(dataAbertura: '2026-07-26 10:30');
    await pedidoRepo.addItemToPedido(p2.id, produtoMId, 4, 15.0);
    await pedidoRepo.finalizarPedido(
      p2.id,
      '2026-07-26 11:00',
      60.0,
      tipoPagamento: 'Pix',
      receitaPix: 60,
    );
    await caixaRepo.fecharCaixa(
      (await caixaRepo.getCaixaAberto())!.id,
      '2026-07-26 18:00',
      184.0,
      0,
      60.0,
      60.0,
      1,
      0,
      null,
    );

    final kpis = await databaseService.kPIs.get();
    expect(kpis.length, 2);
    expect(kpis[0].receitaTotal, 24.0);
    expect(kpis[1].receitaTotal, 60.0);

    final caixas = await databaseService.caixa.get();
    expect(caixas.length, 2);
    for (final c in caixas) {
      expect(c.status, CaixaStatus.fechado.value);
    }
  });

  test(
    'fechamento arquiva pedido estornado sem contabilizar receita',
    () async {
      final caixa = await caixaRepo.abrirCaixa('2026-07-25 18:00', 50);
      final pedido = await pedidoRepo.createPedido(
        dataAbertura: '2026-07-25 18:10',
      );
      await pedidoRepo.addItemToPedido(pedido.id, produtoEcId, 2, 12);
      await pedidoRepo.finalizarPedido(
        pedido.id,
        '2026-07-25 18:20',
        24,
        tipoPagamento: 'Pix',
        receitaPix: 24,
      );
      await pedidoRepo.estornarPedido(pedido.id, '2026-07-25 18:25');

      final fechado = await caixaRepo.fecharCaixa(
        caixa.id,
        '2026-07-25 19:00',
        50,
        0,
        0,
        0,
        0,
        0,
        null,
      );
      final preservado = await pedidoRepo.getPedidoById(pedido.id);

      expect(fechado.receitaTotal, 0);
      expect(preservado.status, PedidoStatus.estornado.value);
      expect(preservado.arquivado, isTrue);
    },
  );
}

