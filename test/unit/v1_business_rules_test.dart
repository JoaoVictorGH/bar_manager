import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bar_manager/core/constants/enums.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/core/utils/date_utils.dart';
import 'package:bar_manager/features/estoque/data/repositories/estoque_repository_impl.dart';
import 'package:bar_manager/features/caixa/data/repositories/caixa_repository_impl.dart';
import 'package:bar_manager/features/cardapio/data/repositories/cardapio_repository_impl.dart';
import 'package:bar_manager/features/insumos/data/repositories/compra_insumo_repository_impl.dart';
import 'package:bar_manager/features/insumos/data/repositories/insumo_repository_impl.dart';
import 'package:bar_manager/features/insumos/data/repositories/produto_insumo_repository_impl.dart';
import 'package:bar_manager/features/insumos/domain/services/unidade_conversor.dart';
import 'package:bar_manager/features/pedidos/data/repositories/pedido_repository_impl.dart';
import 'package:bar_manager/features/produtos/data/repositories/categoria_repository_impl.dart';
import 'package:bar_manager/features/produtos/data/repositories/produto_repository_impl.dart';
import 'package:bar_manager/shared/services/database_service.dart';
import 'package:bar_manager/shared/services/failure.dart';

void main() {
  late AppDatabase database;
  late DatabaseService service;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    service = DatabaseService(database);
  });

  tearDown(() => database.close());

  test('converte kg para gramas e rejeita grupos incompatÃ­veis', () {
    expect(
      UnidadeConversor.paraUnidadeBase(
        quantidade: 5,
        unidadeCompra: 'kg',
        unidadeBase: 'g',
      ),
      5000,
    );
    expect(
      () => UnidadeConversor.paraUnidadeBase(
        quantidade: 1,
        unidadeCompra: 'kg',
        unidadeBase: 'ml',
      ),
      throwsA(isA<ValidationFailure>()),
    );
  });

  test(
    'Ãºltima compra atualiza insumo e recalcula produtos automaticamente',
    () async {
      final categoria = await CategoriaRepositoryImpl(
        service,
      ).createCategoria('Espetos');
      final produto = await ProdutoRepositoryImpl(service).createProduto(
        nome: 'Carne',
        categoriaId: categoria.id,
        preco: 10,
        tipo: ProdutoTipo.ec.value,
        rendimentoLote: 10,
      );
      final insumo = await InsumoRepositoryImpl(
        service,
      ).createInsumo(nome: 'Carne bovina', unidade: 'g');
      await ProdutoInsumoRepositoryImpl(
        service,
      ).addInsumoToProduto(produto.id, insumo.id, 1000);

      final compras = CompraInsumoRepositoryImpl(service);
      await compras.registrarCompra(
        insumoId: insumo.id,
        quantidade: 1,
        unidadeCompra: 'kg',
        valorTotal: 50,
        dataCompra: DateTime(2026, 7, 31),
      );

      final atualizado = await ProdutoRepositoryImpl(
        service,
      ).getProdutoById(produto.id);
      expect(atualizado.precoCusto, closeTo(5, 0.001));
      expect(
        (await compras.getProdutosImpactados(insumo.id)).single.id,
        produto.id,
      );
      expect((await service.comprasInsumos.get()).length, 1);
    },
  );

  test('custo subcentavo de ml permanece no cÃ¡lculo do produto', () async {
    final categoria = await CategoriaRepositoryImpl(
      service,
    ).createCategoria('Molhos');
    final produto = await ProdutoRepositoryImpl(service).createProduto(
      nome: 'Molho porÃ§Ã£o',
      categoriaId: categoria.id,
      preco: 2,
      tipo: ProdutoTipo.ec.value,
      rendimentoLote: 1,
    );
    final insumo = await InsumoRepositoryImpl(
      service,
    ).createInsumo(nome: 'Ã“leo', unidade: 'ml');
    await ProdutoInsumoRepositoryImpl(
      service,
    ).addInsumoToProduto(produto.id, insumo.id, 100);

    final compra = await CompraInsumoRepositoryImpl(service).registrarCompra(
      insumoId: insumo.id,
      quantidade: 1,
      unidadeCompra: 'l',
      valorTotal: 1,
      dataCompra: DateTime(2026, 8, 1),
    );
    final atualizado = await ProdutoRepositoryImpl(
      service,
    ).getProdutoById(produto.id);

    expect(compra.custoUnitarioBase, 0.001);
    expect(atualizado.precoCusto, 0.10);
  });

  test(
    'compra histÃ³rica nÃ£o sobrescreve o custo da compra mais recente',
    () async {
      final insumos = InsumoRepositoryImpl(service);
      final insumo = await insumos.createInsumo(nome: 'Frango', unidade: 'kg');
      final compras = CompraInsumoRepositoryImpl(service);
      await compras.registrarCompra(
        insumoId: insumo.id,
        quantidade: 2,
        unidadeCompra: 'kg',
        valorTotal: 60,
        dataCompra: DateTime(2026, 8, 1),
      );
      await compras.registrarCompra(
        insumoId: insumo.id,
        quantidade: 2,
        unidadeCompra: 'kg',
        valorTotal: 40,
        dataCompra: DateTime(2026, 7, 1),
      );

      final atualizado = await insumos.getInsumoById(insumo.id);
      expect(atualizado?.precoAtual, 30);
      expect(await compras.getCompras(insumoId: insumo.id), hasLength(2));
    },
  );

  test('insumo usado preserva unidade-base e histÃ³rico ao excluir', () async {
    final insumos = InsumoRepositoryImpl(service);
    final insumo = await insumos.createInsumo(nome: 'Queijo', unidade: 'g');
    await CompraInsumoRepositoryImpl(service).registrarCompra(
      insumoId: insumo.id,
      quantidade: 1,
      unidadeCompra: 'kg',
      valorTotal: 40,
      dataCompra: DateTime(2026, 8, 1),
    );

    await expectLater(
      insumos.updateInsumo(insumo.id, unidade: 'kg'),
      throwsA(isA<ValidationFailure>()),
    );
    await expectLater(
      insumos.deleteInsumo(insumo.id),
      throwsA(isA<ValidationFailure>()),
    );
    expect((await insumos.getInsumoById(insumo.id))?.unidade, 'g');
    expect((await service.comprasInsumos.get()).length, 1);
  });

  test('nÃ£o permite duplicar insumo inativo', () async {
    final insumos = InsumoRepositoryImpl(service);
    final insumo = await insumos.createInsumo(nome: 'Bacon', unidade: 'g');
    await insumos.updateInsumo(insumo.id, ativo: false);

    await expectLater(
      insumos.createInsumo(nome: ' bacon ', unidade: 'kg'),
      throwsA(isA<ValidationFailure>()),
    );
  });

  test(
    'ficha tÃ©cnica rejeita quantidade invÃ¡lida sem gravar vÃ­nculo',
    () async {
      final categoria = await CategoriaRepositoryImpl(
        service,
      ).createCategoria('PastÃ©is');
      final produto = await ProdutoRepositoryImpl(service).createProduto(
        nome: 'Carne',
        categoriaId: categoria.id,
        preco: 10,
        tipo: ProdutoTipo.m.value,
      );
      final insumo = await InsumoRepositoryImpl(
        service,
      ).createInsumo(nome: 'Massa', unidade: 'g');
      final ficha = ProdutoInsumoRepositoryImpl(service);

      await expectLater(
        ficha.addInsumoToProduto(produto.id, insumo.id, 0),
        throwsA(isA<ValidationFailure>()),
      );
      expect(await ficha.getInsumosByProduto(produto.id), isEmpty);
    },
  );

  test(
    'ficha tÃ©cnica rejeita insumo inativo e quantidade nÃ£o finita',
    () async {
      final categoria = await CategoriaRepositoryImpl(
        service,
      ).createCategoria('Espetos');
      final produto = await ProdutoRepositoryImpl(service).createProduto(
        nome: 'Carne',
        categoriaId: categoria.id,
        preco: 10,
        tipo: ProdutoTipo.ec.value,
      );
      final insumos = InsumoRepositoryImpl(service);
      final insumo = await insumos.createInsumo(nome: 'Sal', unidade: 'g');
      await insumos.updateInsumo(insumo.id, ativo: false);
      final ficha = ProdutoInsumoRepositoryImpl(service);

      await expectLater(
        ficha.addInsumoToProduto(produto.id, insumo.id, 1),
        throwsA(isA<ValidationFailure>()),
      );
      await expectLater(
        ficha.addInsumoToProduto(produto.id, insumo.id, double.infinity),
        throwsA(isA<ValidationFailure>()),
      );
      expect(await ficha.getInsumosByProduto(produto.id), isEmpty);
    },
  );

  test('compra futura nÃ£o altera o custo do insumo', () async {
    final insumo = await InsumoRepositoryImpl(
      service,
    ).createInsumo(nome: 'CarvÃ£o', unidade: 'kg');

    await expectLater(
      CompraInsumoRepositoryImpl(service).registrarCompra(
        insumoId: insumo.id,
        quantidade: 1,
        unidadeCompra: 'kg',
        valorTotal: 20,
        dataCompra: DateTime.now().add(const Duration(days: 1)),
      ),
      throwsA(isA<ValidationFailure>()),
    );

    expect((await service.insumos.get()).single.precoAtual, 0);
    expect(await service.comprasInsumos.get(), isEmpty);
  });

  test('estorno preserva pedido e devolve estoque', () async {
    await CaixaRepositoryImpl(service).abrirCaixa('2026-07-31 18:00', 0);
    final categoria = await CategoriaRepositoryImpl(
      service,
    ).createCategoria('Espetos');
    final produto = await ProdutoRepositoryImpl(service).createProduto(
      nome: 'Frango',
      categoriaId: categoria.id,
      preco: 12,
      tipo: ProdutoTipo.m.value,
      controlaEstoque: true,
    );
    final estoque = EstoqueRepositoryImpl(service);
    await estoque.ajustarEstoque(
      produto.id,
      MovimentacaoTipo.entrada.value,
      5,
      'Inicial',
    );
    final cardapio = await CardapioRepositoryImpl(
      service,
    ).createCardapio('CardÃ¡pio do teste', '2026-07-31');
    await CardapioRepositoryImpl(
      service,
    ).addItemToCardapio(cardapio.id, produto.id, 5, produto.preco);
    final pedidos = PedidoRepositoryImpl(service, estoque);
    final pedido = await pedidos.createPedido(dataAbertura: '2026-07-31 10:00');
    await pedidos.addItemToPedido(pedido.id, produto.id, 2, 12);
    await pedidos.finalizarPedido(
      pedido.id,
      '2026-07-31 10:10',
      24,
      tipoPagamento: 'Pix',
      receitaPix: 24,
    );
    final estornado = await pedidos.estornarPedido(
      pedido.id,
      '2026-07-31 10:15',
    );

    expect(estornado.status, PedidoStatus.estornado.value);
    expect(
      (await estoque.getEstoqueByProdutoId(produto.id))!.quantidadeAtual,
      5,
    );
    expect((await pedidos.getItensByPedidoId(pedido.id)).length, 1);
  });

  test('item novo do pedido usa preÃ§o atual e congela o snapshot', () async {
    await CaixaRepositoryImpl(
      service,
    ).abrirCaixa('${AppDateUtils.formatStorage(DateTime.now())} 18:00', 0);
    final categoria = await CategoriaRepositoryImpl(
      service,
    ).createCategoria('PastÃ©is');
    final produto = await ProdutoRepositoryImpl(service).createProduto(
      nome: 'Carne',
      categoriaId: categoria.id,
      preco: 14,
      tipo: 'M',
      controlaEstoque: true,
    );
    final estoqueRepo = EstoqueRepositoryImpl(service);
    await estoqueRepo.ajustarEstoque(
      produto.id,
      MovimentacaoTipo.entrada.value,
      5,
      'ProduÃ§Ã£o',
    );
    final dataOperacional = AppDateUtils.formatStorage(DateTime.now());
    final cardapio = await CardapioRepositoryImpl(
      service,
    ).createCardapio('CardÃ¡pio do teste', dataOperacional);
    await CardapioRepositoryImpl(
      service,
    ).addItemToCardapio(cardapio.id, produto.id, 5, produto.preco);
    final pedidoRepo = PedidoRepositoryImpl(service, estoqueRepo);
    final pedido = await pedidoRepo.createPedido(
      mesa: null,
      dataAbertura: AppDateUtils.nowStorage(),
    );

    final item = await pedidoRepo.addItemToPedido(pedido.id, produto.id, 1, 5);
    expect(item.precoUnitario, 14);

    await ProdutoRepositoryImpl(service).updateProduto(produto.id, preco: 18);
    final preservado = (await pedidoRepo.getItensByPedidoId(pedido.id)).single;
    expect(preservado.precoUnitario, 14);
  });

  test('compra por pacote converte o conteudo para a unidade-base', () async {
    final insumo = await InsumoRepositoryImpl(
      service,
    ).createInsumo(nome: 'Pao de alho', unidade: 'un');

    await CompraInsumoRepositoryImpl(service).registrarCompra(
      insumoId: insumo.id,
      quantidade: 2,
      unidadeCompra: 'pacote',
      conteudoPorEmbalagem: 12,
      valorTotal: 48,
      dataCompra: DateTime(2026, 8, 1),
    );

    final compra = (await service.comprasInsumos.get()).single;
    expect(compra.quantidadeBase, 24);
    expect(compra.custoUnitarioBase, 2);
    expect((await service.insumos.get()).single.precoAtual, 2);
  });

  test('compra por pacote exige conteudo de cada embalagem', () async {
    final insumo = await InsumoRepositoryImpl(
      service,
    ).createInsumo(nome: 'Guardanapo', unidade: 'un');

    await expectLater(
      CompraInsumoRepositoryImpl(service).registrarCompra(
        insumoId: insumo.id,
        quantidade: 2,
        unidadeCompra: 'pacote',
        valorTotal: 20,
        dataCompra: DateTime(2026, 8, 1),
      ),
      throwsA(isA<ValidationFailure>()),
    );
    expect(await service.comprasInsumos.get(), isEmpty);
  });

  test('insumo relacionado a despesa preserva o historico', () async {
    final insumos = InsumoRepositoryImpl(service);
    final insumo = await insumos.createInsumo(nome: 'Carvao', unidade: 'kg');
    await database
        .into(database.despesas)
        .insert(
          DespesasCompanion.insert(
            data: '2026-08-01 18:00',
            tipo: 'variavel',
            descricao: 'Compra eventual',
            valor: 30,
            insumoId: Value(insumo.id),
          ),
        );

    await expectLater(
      insumos.deleteInsumo(insumo.id),
      throwsA(isA<ValidationFailure>()),
    );
    expect(await insumos.getInsumoById(insumo.id), isNotNull);
  });
}

