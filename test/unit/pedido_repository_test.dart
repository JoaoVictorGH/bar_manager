import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/shared/services/database_service.dart';
import 'package:bar_manager/features/produtos/data/repositories/categoria_repository_impl.dart';
import 'package:bar_manager/features/produtos/data/repositories/produto_repository_impl.dart';
import 'package:bar_manager/features/estoque/data/repositories/estoque_repository_impl.dart';
import 'package:bar_manager/features/cardapio/data/repositories/cardapio_repository_impl.dart';
import 'package:bar_manager/features/pedidos/data/repositories/pedido_repository_impl.dart';
import 'package:bar_manager/shared/services/failure.dart';

void main() {
  late AppDatabase database;
  late DatabaseService databaseService;
  late PedidoRepositoryImpl pedidoRepo;
  late int produtoId;
  late int cardapioId;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    databaseService = DatabaseService(database);
    await database
        .into(database.caixa)
        .insert(
          CaixaCompanion.insert(
            dataAbertura: '2026-06-29 18:00:00',
            status: 'aberto',
          ),
        );
    pedidoRepo = PedidoRepositoryImpl(
      databaseService,
      EstoqueRepositoryImpl(databaseService),
    );

    final catRepo = CategoriaRepositoryImpl(databaseService);
    final prodRepo = ProdutoRepositoryImpl(databaseService);
    final cat = await catRepo.createCategoria('Teste');
    final prod = await prodRepo.createProduto(
      nome: 'Produto Teste',
      categoriaId: cat.id,
      preco: 10.0,
      tipo: 'EC',
    );
    produtoId = prod.id;
    await EstoqueRepositoryImpl(
      databaseService,
    ).ajustarEstoque(produtoId, 'entrada', 100, 'Estoque de teste');
    final cardapios = CardapioRepositoryImpl(databaseService);
    final cardapio = await cardapios.createCardapio(
      'CardÃ¡pio do teste',
      '2026-06-29',
    );
    cardapioId = cardapio.id;
    await cardapios.addItemToCardapio(cardapio.id, produtoId, 100, prod.preco);
  });

  tearDown(() {
    database.close();
  });

  test('create and list pedidos', () async {
    await pedidoRepo.createPedido(mesa: '01', dataAbertura: '2026-06-29');
    final pedidos = await pedidoRepo.getPedidos();
    expect(pedidos.length, 1);
    expect(pedidos[0].status, 'em_andamento');
    expect(pedidos[0].mesa, '01');
  });

  test('nÃ£o cria pedido sem caixa aberto', () async {
    await database.delete(database.caixa).go();
    await expectLater(
      pedidoRepo.createPedido(dataAbertura: '2026-06-29'),
      throwsA(isA<ValidationFailure>()),
    );
  });

  test('add item to pedido', () async {
    final pedido = await pedidoRepo.createPedido(
      mesa: '02',
      dataAbertura: '2026-06-29',
    );
    await pedidoRepo.addItemToPedido(pedido.id, produtoId, 2, 10.0);
    final itens = await pedidoRepo.getItensByPedidoId(pedido.id);
    expect(itens.length, 1);
    expect(itens[0].quantidade, 2);
    expect(itens[0].subtotal, 20.0);
  });

  test('nÃ£o vende produto com estoque fora do cardÃ¡pio do dia', () async {
    final categoria = (await databaseService.categorias.get()).single;
    final produtoFora = await ProdutoRepositoryImpl(
      databaseService,
    ).createProduto(
      nome: 'Fora do cardÃ¡pio',
      categoriaId: categoria.id,
      preco: 8,
      tipo: 'EC',
    );
    await EstoqueRepositoryImpl(
      databaseService,
    ).ajustarEstoque(produtoFora.id, 'entrada', 10, 'Estoque de teste');
    final pedido = await pedidoRepo.createPedido(dataAbertura: '2026-06-29');

    await expectLater(
      pedidoRepo.addItemToPedido(pedido.id, produtoFora.id, 1, 8),
      throwsA(isA<ValidationFailure>()),
    );
    expect(
      (await EstoqueRepositoryImpl(
        databaseService,
      ).getEstoqueByProdutoId(produtoFora.id))?.quantidadeAtual,
      10,
    );
  });

  test('lote de itens faz rollback integral quando um produto falha', () async {
    final pedido = await pedidoRepo.createPedido(
      mesa: '02B',
      dataAbertura: '2026-06-29',
    );
    final estoqueAntes = await EstoqueRepositoryImpl(
      databaseService,
    ).getEstoqueByProdutoId(produtoId);

    await expectLater(
      pedidoRepo.addItensToPedido(pedido.id, {produtoId: 2, 999999: 1}),
      throwsA(anything),
    );

    expect(await pedidoRepo.getItensByPedidoId(pedido.id), isEmpty);
    final estoqueDepois = await EstoqueRepositoryImpl(
      databaseService,
    ).getEstoqueByProdutoId(produtoId);
    expect(estoqueDepois?.quantidadeAtual, estoqueAntes?.quantidadeAtual);
    expect((await pedidoRepo.getPedidoById(pedido.id)).valorTotal, 0);
  });

  test('criaÃ§Ã£o com itens Ã© atÃ´mica quando um produto falha', () async {
    final estoqueAntes = await EstoqueRepositoryImpl(
      databaseService,
    ).getEstoqueByProdutoId(produtoId);

    await expectLater(
      pedidoRepo.createPedidoComItens(
        mesa: '02C',
        dataAbertura: '2026-06-29',
        quantidadesPorProduto: {produtoId: 2, 999999: 1},
      ),
      throwsA(anything),
    );

    expect(await pedidoRepo.getPedidos(), isEmpty);
    final estoqueDepois = await EstoqueRepositoryImpl(
      databaseService,
    ).getEstoqueByProdutoId(produtoId);
    expect(estoqueDepois?.quantidadeAtual, estoqueAntes?.quantidadeAtual);
    final cardapioItens = await CardapioRepositoryImpl(
      databaseService,
    ).getCardapioItens(cardapioId);
    expect(cardapioItens.single.quantidadeDisponivel, 100);
  });

  test('finalizar pedido', () async {
    final pedido = await pedidoRepo.createPedido(
      mesa: '03',
      dataAbertura: '2026-06-29',
    );
    await pedidoRepo.addItemToPedido(pedido.id, produtoId, 3, 10.0);
    final finalizado = await pedidoRepo.finalizarPedido(
      pedido.id,
      '2026-06-29',
      30.0,
      tipoPagamento: 'Pix',
      receitaPix: 30,
    );
    expect(finalizado.status, 'finalizado');
    expect(finalizado.valorTotal, 30.0);
  });

  test('nÃ£o finaliza venda sem forma de pagamento', () async {
    final pedido = await pedidoRepo.createPedido(dataAbertura: '2026-06-29');
    await pedidoRepo.addItemToPedido(pedido.id, produtoId, 1, 10);

    await expectLater(
      pedidoRepo.finalizarPedido(pedido.id, '2026-06-29', 10),
      throwsA(isA<ValidationFailure>()),
    );
    expect((await pedidoRepo.getPedidoById(pedido.id)).status, 'em_andamento');
  });

  test(
    'finalizaÃ§Ã£o mista registra desconto e troco somente no dinheiro',
    () async {
      final pedido = await pedidoRepo.createPedido(
        mesa: '03B',
        dataAbertura: '2026-06-29',
      );
      await pedidoRepo.addItemToPedido(pedido.id, produtoId, 3, 10.0);

      final finalizado = await pedidoRepo.finalizarPedido(
        pedido.id,
        '2026-06-29',
        999,
        tipoPagamento: 'Misto',
        receitaPix: 10,
        receitaDinheiro: 20,
        troco: 5,
        desconto: 5,
      );

      expect(finalizado.valorTotal, 25);
      expect(finalizado.desconto, 5);
      expect(finalizado.receitaPix, 10);
      expect(finalizado.receitaDinheiro, 20);
      expect(finalizado.troco, 5);
    },
  );

  test('preÃ§o congelado do item nÃ£o pode ser alterado pela ediÃ§Ã£o', () async {
    final pedido = await pedidoRepo.createPedido(dataAbertura: '2026-06-29');
    final item = await pedidoRepo.addItemToPedido(pedido.id, produtoId, 1, 999);

    await pedidoRepo.updateItemQuantidade(item.id, pedido.id, 2, 999);
    final atualizado = (await pedidoRepo.getItensByPedidoId(pedido.id)).single;
    expect(atualizado.precoUnitario, 10);
    expect(atualizado.subtotal, 20);
  });

  test('estorno Ã© bloqueado depois do fechamento do dia', () async {
    final pedido = await pedidoRepo.createPedido(dataAbertura: '2026-06-29');
    await pedidoRepo.addItemToPedido(pedido.id, produtoId, 2, 10);
    await pedidoRepo.finalizarPedido(
      pedido.id,
      '2026-06-29',
      20,
      tipoPagamento: 'Pix',
      receitaPix: 20,
    );
    await database
        .update(database.caixa)
        .write(const CaixaCompanion(status: Value('fechado')));

    await expectLater(
      pedidoRepo.estornarPedido(pedido.id, '2026-06-29'),
      throwsA(isA<ValidationFailure>()),
    );
    expect(
      (await EstoqueRepositoryImpl(
        databaseService,
      ).getEstoqueByProdutoId(produtoId))?.quantidadeAtual,
      98,
    );
  });

  test('cancelar pedido', () async {
    final pedido = await pedidoRepo.createPedido(
      mesa: '04',
      dataAbertura: '2026-06-29',
    );
    final cancelado = await pedidoRepo.cancelarPedido(pedido.id, '2026-06-29');
    expect(cancelado.status, 'cancelado');
  });

  test(
    'alterar quantidade sincroniza cardÃ¡pio e estoque exatamente uma vez',
    () async {
      final cardapios = CardapioRepositoryImpl(databaseService);
      final itemCardapio = await cardapios.addItemToCardapio(
        cardapioId,
        produtoId,
        10,
        10,
      );
      final pedido = await pedidoRepo.createPedido(
        dataAbertura: '2026-06-29 18:10:00',
      );
      final itemPedido = await pedidoRepo.addItemToPedido(
        pedido.id,
        produtoId,
        2,
        10,
      );

      expect(
        (await cardapios.getCardapioItens(
          cardapioId,
        )).single.quantidadeDisponivel,
        8,
      );
      expect(
        (await EstoqueRepositoryImpl(
          databaseService,
        ).getEstoqueByProdutoId(produtoId))?.quantidadeAtual,
        98,
      );

      await pedidoRepo.updateItemQuantidade(itemPedido.id, pedido.id, 5, 10);
      expect(
        (await cardapios.getCardapioItens(
          cardapioId,
        )).single.quantidadeDisponivel,
        5,
      );

      await pedidoRepo.updateItemQuantidade(itemPedido.id, pedido.id, 1, 10);
      expect(
        (await cardapios.getCardapioItens(
          cardapioId,
        )).single.quantidadeDisponivel,
        9,
      );
      expect(
        (await EstoqueRepositoryImpl(
          databaseService,
        ).getEstoqueByProdutoId(produtoId))?.quantidadeAtual,
        99,
      );

      await pedidoRepo.removeItemFromPedido(itemPedido.id, pedido.id);
      final cardapioFinal = await cardapios.getCardapioItens(cardapioId);
      expect(cardapioFinal.single.id, itemCardapio.id);
      expect(cardapioFinal.single.quantidadeDisponivel, 10);
      expect(
        (await EstoqueRepositoryImpl(
          databaseService,
        ).getEstoqueByProdutoId(produtoId))?.quantidadeAtual,
        100,
      );
    },
  );

  test('item so pode ser alterado pelo pedido ao qual pertence', () async {
    final primeiro = await pedidoRepo.createPedido(
      dataAbertura: '2026-06-29 18:10:00',
    );
    final segundo = await pedidoRepo.createPedido(
      dataAbertura: '2026-06-29 18:11:00',
    );
    final item = await pedidoRepo.addItemToPedido(
      primeiro.id,
      produtoId,
      1,
      10,
    );

    await expectLater(
      pedidoRepo.updateItemQuantidade(item.id, segundo.id, 2, 10),
      throwsA(isA<ValidationFailure>()),
    );
    await expectLater(
      pedidoRepo.removeItemFromPedido(item.id, segundo.id),
      throwsA(isA<ValidationFailure>()),
    );

    final preservado =
        (await pedidoRepo.getItensByPedidoId(primeiro.id)).single;
    expect(preservado.quantidade, 1);
    expect(
      (await EstoqueRepositoryImpl(
        databaseService,
      ).getEstoqueByProdutoId(produtoId))?.quantidadeAtual,
      99,
    );
  });

  test(
    'produto inativado nÃ£o pode ter quantidade aumentada em pedido aberto',
    () async {
      final pedido = await pedidoRepo.createPedido(
        dataAbertura: '2026-06-29 18:10:00',
      );
      final item = await pedidoRepo.addItemToPedido(
        pedido.id,
        produtoId,
        2,
        10,
      );
      await databaseService.produtos
          .filter((produto) => produto.id.equals(produtoId))
          .update((produto) => produto(ativo: const Value(false)));

      await expectLater(
        pedidoRepo.updateItemQuantidade(item.id, pedido.id, 3, 10),
        throwsA(isA<ValidationFailure>()),
      );

      await pedidoRepo.updateItemQuantidade(item.id, pedido.id, 1, 10);
      expect(
        (await pedidoRepo.getItensByPedidoId(pedido.id)).single.quantidade,
        1,
      );
    },
  );
}

