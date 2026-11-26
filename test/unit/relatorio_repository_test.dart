import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/shared/services/database_service.dart';
import 'package:bar_manager/features/produtos/data/repositories/categoria_repository_impl.dart';
import 'package:bar_manager/features/produtos/data/repositories/produto_repository_impl.dart';
import 'package:bar_manager/features/pedidos/data/repositories/pedido_repository_impl.dart';
import 'package:bar_manager/features/estoque/data/repositories/estoque_repository_impl.dart';
import 'package:bar_manager/features/relatorios/data/repositories/relatorio_repository_impl.dart';
import 'package:bar_manager/core/constants/enums.dart';
import 'package:bar_manager/features/cardapio/data/repositories/cardapio_repository_impl.dart';
import 'package:bar_manager/shared/services/failure.dart';
import 'dart:convert';

void main() {
  late AppDatabase database;
  late DatabaseService databaseService;
  late RelatorioRepositoryImpl relatorioRepo;
  late PedidoRepositoryImpl pedidoRepo;
  late int produtoId;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    databaseService = DatabaseService(database);
    await database
        .into(database.caixa)
        .insert(
          CaixaCompanion.insert(
            dataAbertura: '2026-07-14 18:00:00',
            status: CaixaStatus.aberto.value,
          ),
        );
    relatorioRepo = RelatorioRepositoryImpl(databaseService);
    pedidoRepo = PedidoRepositoryImpl(
      databaseService,
      EstoqueRepositoryImpl(databaseService),
    );

    final catRepo = CategoriaRepositoryImpl(databaseService);
    final prodRepo = ProdutoRepositoryImpl(databaseService);
    final cat = await catRepo.createCategoria('Bebidas');
    final prod = await prodRepo.createProduto(
      nome: 'Suco',
      categoriaId: cat.id,
      preco: 8.0,
      precoCusto: 3.0,
      tipo: 'EC',
    );
    produtoId = prod.id;
    await EstoqueRepositoryImpl(databaseService).ajustarEstoque(
      produtoId,
      MovimentacaoTipo.entrada.value,
      200,
      'Estoque de teste',
    );
    final cardapios = CardapioRepositoryImpl(databaseService);
    final cardapio = await cardapios.createCardapio(
      'CardÃ¡pio do teste',
      '2026-07-14',
    );
    await cardapios.addItemToCardapio(cardapio.id, produtoId, 200, prod.preco);
  });

  tearDown(() {
    database.close();
  });

  test('gerarRelatorio com pedidos', () async {
    final pedido = await pedidoRepo.createPedido(dataAbertura: '2026-07-14');
    await pedidoRepo.addItemToPedido(pedido.id, produtoId, 5, 8.0);
    await pedidoRepo.finalizarPedido(
      pedido.id,
      '2026-07-14',
      40.0,
      tipoPagamento: 'Pix',
      receitaPix: 40,
    );

    final relatorio = await relatorioRepo.gerarRelatorio(
      'periodo',
      '2026-07-01',
      '2026-07-31',
    );

    expect(relatorio.receitaTotal, 40.0);
    expect(relatorio.totalPedidos, 1);
    expect(relatorio.produtosVendidos, 5);
    expect(relatorio.ticketMedio, 40.0);
  });

  test('gerarRelatorio sem pedidos no periodo', () async {
    final relatorio = await relatorioRepo.gerarRelatorio(
      'periodo',
      '2025-01-01',
      '2025-01-31',
    );
    expect(relatorio.receitaTotal, 0.0);
    expect(relatorio.totalPedidos, 0);
    expect(relatorio.produtosVendidos, 0);
    expect(relatorio.ticketMedio, 0.0);
  });

  test('gerarRelatorio com filtro EC/M', () async {
    final catRepo = CategoriaRepositoryImpl(databaseService);
    final prodRepo = ProdutoRepositoryImpl(databaseService);
    final cat = await catRepo.createCategoria('Comidas');

    final pM = await prodRepo.createProduto(
      nome: 'Lanche',
      categoriaId: cat.id,
      preco: 15.0,
      tipo: 'M',
    );
    await EstoqueRepositoryImpl(databaseService).ajustarEstoque(
      pM.id,
      MovimentacaoTipo.entrada.value,
      50,
      'Estoque de teste',
    );
    final cardapio = (await databaseService.cardapios.get()).single;
    await CardapioRepositoryImpl(
      databaseService,
    ).addItemToCardapio(cardapio.id, pM.id, 50, pM.preco);

    final pedido1 = await pedidoRepo.createPedido(dataAbertura: '2026-07-14');
    await pedidoRepo.addItemToPedido(pedido1.id, produtoId, 2, 8.0);
    await pedidoRepo.finalizarPedido(
      pedido1.id,
      '2026-07-14',
      16.0,
      tipoPagamento: 'Pix',
      receitaPix: 16,
    );

    final pedido2 = await pedidoRepo.createPedido(dataAbertura: '2026-07-14');
    await pedidoRepo.addItemToPedido(pedido2.id, pM.id, 1, 15.0);
    await pedidoRepo.finalizarPedido(
      pedido2.id,
      '2026-07-14',
      15.0,
      tipoPagamento: 'Pix',
      receitaPix: 15,
    );

    final relatorio = await relatorioRepo.gerarRelatorio(
      'periodo',
      '2026-07-01',
      '2026-07-31',
      filtroEcM: 'EC',
    );

    expect(relatorio.produtosVendidos, 2);
    expect(relatorio.receitaTotal, 16.0);
    expect(relatorio.totalPedidos, 1);
  });

  test('relatÃ³rio usa desconto, custo congelado e dia operacional', () async {
    final pedido = await pedidoRepo.createPedido(
      dataAbertura: '2026-07-15 00:30',
    );
    await pedidoRepo.addItemToPedido(pedido.id, produtoId, 5, 8.0);
    await pedidoRepo.finalizarPedido(
      pedido.id,
      '2026-07-15 00:40',
      40.0,
      tipoPagamento: 'Misto',
      receitaPix: 18,
      receitaDinheiro: 18,
      desconto: 4,
    );

    final relatorio = await relatorioRepo.gerarRelatorio(
      'diario',
      '2026-07-14',
      '2026-07-14',
    );
    final dados = jsonDecode(relatorio.dadosJson!) as Map<String, dynamic>;

    expect(relatorio.receitaTotal, 36);
    expect(relatorio.lucroEstimado, 21);
    expect(dados['custoProdutos'], 15);
    expect(dados['descontos'], 4);
    expect(dados['receitaPix'], 18);
    expect(dados['receitaDinheiro'], 18);
    expect(dados['produtoMaisVendido']['produto'], 'Suco');
  });

  test('getRelatorios lista todos', () async {
    await relatorioRepo.gerarRelatorio('periodo', '2026-07-01', '2026-07-31');
    final list = await relatorioRepo.getRelatorios();
    expect(list.length, 1);
  });

  test('deleteRelatorio remove registro', () async {
    final r = await relatorioRepo.gerarRelatorio(
      'periodo',
      '2026-07-01',
      '2026-07-31',
    );
    await relatorioRepo.deleteRelatorio(r.id);
    final list = await relatorioRepo.getRelatorios();
    expect(list.length, 0);
  });

  test('nao remove relatorio automatico de fechamento', () async {
    final relatorio = await relatorioRepo.gerarRelatorio(
      'fechamento_caixa',
      '2026-07-14',
      '2026-07-14',
    );

    await expectLater(
      relatorioRepo.deleteRelatorio(relatorio.id),
      throwsA(isA<ValidationFailure>()),
    );
    expect(await relatorioRepo.getRelatorios(), hasLength(1));
  });
}

