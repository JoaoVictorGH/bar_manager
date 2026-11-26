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
import 'package:bar_manager/features/despesas/data/repositories/despesa_repository_impl.dart';

void main() {
  late AppDatabase database;
  late DatabaseService databaseService;
  late CaixaRepositoryImpl caixaRepo;
  late PedidoRepositoryImpl pedidoRepo;
  late int produtoId;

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
    final prod = await prodRepo.createProduto(
      nome: 'Chopp',
      categoriaId: cat.id,
      preco: 12.0,
      tipo: ProdutoTipo.ec.value,
    );
    produtoId = prod.id;
    await EstoqueRepositoryImpl(databaseService).ajustarEstoque(
      produtoId,
      MovimentacaoTipo.entrada.value,
      500,
      'Estoque de teste',
    );
    final cardapio = await CardapioRepositoryImpl(
      databaseService,
    ).createCardapio('CardÃ¡pio do teste', '2026-07-25');
    await CardapioRepositoryImpl(
      databaseService,
    ).addItemToCardapio(cardapio.id, produtoId, 300, prod.preco);
    final cardapioSeguinte = await CardapioRepositoryImpl(
      databaseService,
    ).createCardapio('CardÃ¡pio seguinte', '2026-07-26');
    await CardapioRepositoryImpl(
      databaseService,
    ).addItemToCardapio(cardapioSeguinte.id, produtoId, 200, prod.preco);
  });

  tearDown(() {
    database.close();
  });

  test(
    'fechar dia: gera KPI, relatÃ³rio, fechamento e arquiva pedidos',
    () async {
      // Create despesas for the day
      await DespesaRepositoryImpl(databaseService).createDespesa(
        descricao: 'Aluguel',
        tipo: 'fixa',
        valor: 100.0,
        data: '2026-07-25 09:00',
      );
      await DespesaRepositoryImpl(databaseService).createDespesa(
        descricao: 'Gelo',
        tipo: 'variavel',
        valor: 30.0,
        data: '2026-07-25 10:00',
      );

      // Open caixa
      await caixaRepo.abrirCaixa('2026-07-25 10:00', 200.0);

      // Create and finalize 2 pedidos
      final p1 = await pedidoRepo.createPedido(
        dataAbertura: '2026-07-25 10:30',
      );
      await pedidoRepo.addItemToPedido(p1.id, produtoId, 5, 12.0);
      await pedidoRepo.finalizarPedido(
        p1.id,
        '2026-07-25 11:00',
        60.0,
        tipoPagamento: 'Pix',
        receitaPix: 60,
      );

      final p2 = await pedidoRepo.createPedido(
        dataAbertura: '2026-07-25 12:00',
      );
      await pedidoRepo.addItemToPedido(p2.id, produtoId, 3, 12.0);
      await pedidoRepo.finalizarPedido(
        p2.id,
        '2026-07-25 13:00',
        36.0,
        tipoPagamento: 'Pix',
        receitaPix: 36,
      );

      // Create and cancel 1 pedido
      final p3 = await pedidoRepo.createPedido(
        dataAbertura: '2026-07-25 14:00',
      );
      await pedidoRepo.addItemToPedido(p3.id, produtoId, 2, 12.0);
      await pedidoRepo.cancelarPedido(p3.id, '2026-07-25 14:15');

      // Close the day
      final caixa = await caixaRepo.getCaixaAberto();
      expect(caixa, isNotNull);

      final fechado = await caixaRepo.fecharCaixa(
        caixa!.id,
        '2026-07-25 18:00',
        296.0, // saldoInicial 200 + receita 96
        96.0,
        0,
        96.0,
        2,
        1,
        'Fechamento completo',
      );

      // Verify caixa
      expect(fechado.status, CaixaStatus.fechado.value);
      expect(fechado.receitaTotal, 96.0);
      expect(fechado.pedidosFinalizados, 2);
      expect(fechado.pedidosCancelados, 1);

      // Verify fechamento
      final fechamentos = await databaseService.fechamentosCaixa.get();
      expect(fechamentos.length, 1);
      expect(fechamentos[0].receitaTotal, 96.0);
      expect(fechamentos[0].saldoInicial, 200.0);
      expect(fechamentos[0].saldoFinal, 296.0);
      expect(fechamentos[0].resumo, isNotNull);

      // Verify KPIs
      final kpis = await databaseService.kPIs.get();
      expect(kpis.length, 1);
      expect(kpis[0].receitaTotal, 96.0);
      expect(kpis[0].totalPedidos, 2);
      expect(kpis[0].custoProdutos, 0);
      expect(kpis[0].totalDespesas, 130);
      expect(kpis[0].lucroEstimado, 96.0 - 130.0); // receita - despesas

      // Verify relatÃ³rio
      final relatorios = await databaseService.relatorios.get();
      expect(relatorios.length, 1);
      expect(relatorios[0].receitaTotal, 96.0);

      // Verify pedidos archived
      final pedidos = await databaseService.pedidos.get();
      final arquivados = pedidos.where((p) => p.arquivado).toList();
      expect(arquivados.length, 3);
      final cardapioFechado =
          (await databaseService.cardapios.get())
              .where((cardapio) => cardapio.data == '2026-07-25')
              .single;
      expect(cardapioFechado.ativo, isFalse);
      expect(cardapioFechado.arquivado, isTrue);
    },
  );

  test('fechar dia sem despesas: lucro igual Ã  receita', () async {
    await caixaRepo.abrirCaixa('2026-07-26 10:00', 100.0);

    final p1 = await pedidoRepo.createPedido(dataAbertura: '2026-07-26 10:30');
    await pedidoRepo.addItemToPedido(p1.id, produtoId, 10, 12.0);
    await pedidoRepo.finalizarPedido(
      p1.id,
      '2026-07-26 11:00',
      120.0,
      tipoPagamento: 'Pix',
      receitaPix: 120,
    );

    final caixa = await caixaRepo.getCaixaAberto();
    final fechado = await caixaRepo.fecharCaixa(
      caixa!.id,
      '2026-07-26 18:00',
      220.0,
      120.0,
      0,
      120.0,
      1,
      0,
      null,
    );

    expect(fechado.receitaTotal, 120.0);

    final kpis = await databaseService.kPIs.get();
    expect(kpis.length, 1);
    expect(kpis[0].lucroEstimado, 120.0); // no despesas
  });
}

