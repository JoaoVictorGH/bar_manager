import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/core/constants/enums.dart';
import 'package:bar_manager/shared/services/database_service.dart';
import 'package:bar_manager/shared/services/historico_service.dart';
import 'package:bar_manager/features/produtos/data/repositories/categoria_repository_impl.dart';
import 'package:bar_manager/features/produtos/data/repositories/produto_repository_impl.dart';
import 'package:bar_manager/features/estoque/data/repositories/estoque_repository_impl.dart';
import 'package:bar_manager/features/estoque/domain/repositories/estoque_repository.dart';
import 'package:bar_manager/features/pedidos/data/repositories/pedido_repository_impl.dart';
import 'package:bar_manager/features/cardapio/data/repositories/cardapio_repository_impl.dart';

void main() {
  late AppDatabase database;
  late DatabaseService databaseService;
  late PedidoRepositoryImpl pedidoRepo;
  late int produtoEcId;
  late int produtoMId;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    databaseService = DatabaseService(database);
    await database
        .into(database.caixa)
        .insert(
          CaixaCompanion.insert(
            dataAbertura: '2026-07-25 18:00:00',
            status: CaixaStatus.aberto.value,
          ),
        );
    final historico = HistoricoService(databaseService);
    pedidoRepo = PedidoRepositoryImpl(
      databaseService,
      EstoqueRepositoryImpl(databaseService),
      historico,
    );

    final catRepo = CategoriaRepositoryImpl(databaseService);
    final prodRepo = ProdutoRepositoryImpl(databaseService);
    final cat = await catRepo.createCategoria('Bebidas');

    final prodEc = await prodRepo.createProduto(
      nome: 'Chopp',
      categoriaId: cat.id,
      preco: 12.0,
      tipo: ProdutoTipo.ec.value,
    );
    produtoEcId = prodEc.id;

    final prodM = await prodRepo.createProduto(
      nome: 'Suco',
      categoriaId: cat.id,
      preco: 8.0,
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
    final cardapios = CardapioRepositoryImpl(databaseService);
    final cardapio = await cardapios.createCardapio(
      'CardÃ¡pio do teste',
      '2026-07-25',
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

  test(
    'fluxo completo: criar pedido â†’ adicionar 3 itens â†’ verificar total â†’ finalizar',
    () async {
      final pedido = await pedidoRepo.createPedido(
        mesa: '05',
        dataAbertura: '2026-07-25 19:00',
      );
      expect(pedido.status, PedidoStatus.emAndamento.value);
      expect(pedido.valorTotal, 0);

      await pedidoRepo.addItemToPedido(pedido.id, produtoEcId, 2, 12.0);
      await pedidoRepo.addItemToPedido(pedido.id, produtoMId, 1, 8.0);
      await pedidoRepo.addItemToPedido(pedido.id, produtoEcId, 3, 12.0);

      final itens = await pedidoRepo.getItensByPedidoId(pedido.id);
      expect(itens.length, 2);
      expect(
        itens.singleWhere((item) => item.produtoId == produtoEcId).quantidade,
        5,
      );

      final totalEsperado = (2 * 12.0) + (1 * 8.0) + (3 * 12.0);
      final pedidoAtualizado = await pedidoRepo.getPedidoById(pedido.id);
      expect(pedidoAtualizado.valorTotal, totalEsperado);

      final finalizado = await pedidoRepo.finalizarPedido(
        pedido.id,
        '2026-07-25 20:30',
        totalEsperado,
        tipoPagamento: 'pix',
        receitaPix: totalEsperado,
      );
      expect(finalizado.status, PedidoStatus.finalizado.value);
      expect(finalizado.valorTotal, totalEsperado);
      expect(finalizado.dataFechamento, '2026-07-25 20:30');
    },
  );

  test(
    'fluxo completo: criar pedido â†’ cancelar â†’ estoque restaurado',
    () async {
      final estoqueRepo = EstoqueRepositoryImpl(databaseService);
      final prodRepo = ProdutoRepositoryImpl(databaseService);

      final prodComEstoque = await prodRepo.createProduto(
        nome: 'Cerveja',
        categoriaId:
            (await CategoriaRepositoryImpl(databaseService).getCategorias())
                .first
                .id,
        preco: 15.0,
        tipo: ProdutoTipo.ec.value,
        controlaEstoque: true,
      );

      await estoqueRepo.ajustarEstoque(
        prodComEstoque.id,
        MovimentacaoTipo.entrada.value,
        10,
        'Estoque inicial',
      );
      final cardapio = (await databaseService.cardapios.get()).single;
      await CardapioRepositoryImpl(databaseService).addItemToCardapio(
        cardapio.id,
        prodComEstoque.id,
        10,
        prodComEstoque.preco,
      );

      final pedido = await pedidoRepo.createPedido(
        mesa: '06',
        dataAbertura: '2026-07-25 19:00',
      );
      await pedidoRepo.addItemToPedido(pedido.id, prodComEstoque.id, 5, 15.0);

      final estoque = await estoqueRepo.getEstoqueByProdutoId(
        prodComEstoque.id,
      );
      expect(estoque!.quantidadeAtual, 5.0);

      final cancelado = await pedidoRepo.cancelarPedido(
        pedido.id,
        '2026-07-25 19:30',
      );
      expect(cancelado.status, PedidoStatus.cancelado.value);

      final estoqueApos = await estoqueRepo.getEstoqueByProdutoId(
        prodComEstoque.id,
      );
      expect(estoqueApos!.quantidadeAtual, 10.0);
    },
  );

  test('pedido congela custo FIFO e devolve aos lotes de origem', () async {
    final estoqueRepo = EstoqueRepositoryImpl(databaseService);
    final prodRepo = ProdutoRepositoryImpl(databaseService);
    final categoria =
        (await CategoriaRepositoryImpl(databaseService).getCategorias()).first;
    final produto = await prodRepo.createProduto(
      nome: 'Espeto comprado',
      categoriaId: categoria.id,
      preco: 30,
      precoCusto: 8,
      tipo: ProdutoTipo.ec.value,
      controlaEstoque: true,
    );
    await estoqueRepo.ajustarEstoque(
      produto.id,
      MovimentacaoTipo.entrada.value,
      3,
      'Primeira compra',
      origem: OrigemEntradaEstoque.compraPronta,
      valorTotalEntrada: 30,
    );
    await estoqueRepo.ajustarEstoque(
      produto.id,
      MovimentacaoTipo.entrada.value,
      4,
      'Segunda compra',
      origem: OrigemEntradaEstoque.compraPronta,
      valorTotalEntrada: 80,
    );
    final cardapio = (await databaseService.cardapios.get()).single;
    await CardapioRepositoryImpl(databaseService).addItemToCardapio(
      cardapio.id,
      produto.id,
      7,
      produto.preco,
    );
    final pedido = await pedidoRepo.createPedido(
      mesa: 'FIFO',
      dataAbertura: '2026-07-25 19:00',
    );

    final item = await pedidoRepo.addItemToPedido(
      pedido.id,
      produto.id,
      5,
      produto.preco,
    );
    expect(item.custoUnitarioSnapshot, 14);

    await pedidoRepo.updateItemQuantidade(
      item.id,
      pedido.id,
      3,
      produto.preco,
    );
    final reduzido = (await pedidoRepo.getItensByPedidoId(pedido.id)).single;
    expect(reduzido.custoUnitarioSnapshot, 10);

    var lotes = (await estoqueRepo.getLotes(produto.id)).reversed.toList();
    expect(lotes[0].quantidadeDisponivel, 0);
    expect(lotes[1].quantidadeDisponivel, 4);

    await pedidoRepo.cancelarPedido(pedido.id, '2026-07-25 20:00');
    lotes = (await estoqueRepo.getLotes(produto.id)).reversed.toList();
    expect(lotes[0].quantidadeDisponivel, 3);
    expect(lotes[1].quantidadeDisponivel, 4);
    expect(
      (await estoqueRepo.getEstoqueByProdutoId(produto.id))!.quantidadeAtual,
      7,
    );
  });

  test('histÃ³rico registra criar, finalizar e cancelar pedidos', () async {
    final pedido1 = await pedidoRepo.createPedido(
      mesa: '07',
      dataAbertura: '2026-07-25 19:00',
    );
    await pedidoRepo.addItemToPedido(pedido1.id, produtoEcId, 1, 24.0);
    await pedidoRepo.finalizarPedido(
      pedido1.id,
      '2026-07-25 20:00',
      12.0,
      tipoPagamento: 'Pix',
      receitaPix: 12,
    );

    final pedido2 = await pedidoRepo.createPedido(
      mesa: '08',
      dataAbertura: '2026-07-25 19:30',
    );
    await pedidoRepo.cancelarPedido(pedido2.id, '2026-07-25 19:45');

    final historico = await databaseService.historico.get();
    expect(historico.length, 5);

    final acoes = historico.map((h) => h.acao).toList();
    expect(acoes, contains(HistoricoAcao.criar.value));
    expect(acoes, contains(HistoricoAcao.finalizar.value));
    expect(acoes, contains(HistoricoAcao.cancelar.value));
  });

  test('mÃºltiplos pedidos no mesmo dia', () async {
    for (var i = 1; i <= 3; i++) {
      final pedido = await pedidoRepo.createPedido(
        mesa: '$i',
        dataAbertura: '2026-07-25 19:00',
      );
      await pedidoRepo.addItemToPedido(
        pedido.id,
        produtoEcId,
        i.toDouble(),
        12.0,
      );
      await pedidoRepo.finalizarPedido(
        pedido.id,
        '2026-07-25 20:00',
        i * 12.0,
        tipoPagamento: 'Pix',
        receitaPix: i * 12.0,
      );
    }

    final pedidos = await pedidoRepo.getPedidos();
    expect(pedidos.length, 3);

    final finalizados = await pedidoRepo.getPedidos(
      status: PedidoStatus.finalizado.value,
    );
    expect(finalizados.length, 3);

    double total = 0;
    for (final p in finalizados) {
      total += p.valorTotal;
    }
    expect(total, 72.0);
  });

  test('pedido apÃ³s meia-noite pertence ao dia operacional do caixa', () async {
    final pedido = await pedidoRepo.createPedido(
      dataAbertura: '2026-07-26 00:30',
    );

    final dia25 = await pedidoRepo.getPedidosByDate('2026-07-25');
    final dia26 = await pedidoRepo.getPedidosByDate('2026-07-26');

    expect(dia25.map((p) => p.id), contains(pedido.id));
    expect(dia26.map((p) => p.id), isNot(contains(pedido.id)));
  });
}

