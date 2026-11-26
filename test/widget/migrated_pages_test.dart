import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bar_manager/app.dart';
import 'package:drift/native.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/core/database/app_database_provider.dart';
import 'package:bar_manager/core/design/design_system.dart';
import 'package:bar_manager/shared/services/database_service.dart';
import 'package:bar_manager/features/produtos/data/repositories/categoria_repository_impl.dart';
import 'package:bar_manager/features/produtos/data/repositories/produto_repository_impl.dart';
import 'package:bar_manager/features/estoque/data/repositories/estoque_repository_impl.dart';
import 'package:bar_manager/features/pedidos/data/repositories/pedido_repository_impl.dart';
import 'package:bar_manager/features/produtos/presentation/pages/produto_form_page.dart';
import 'package:bar_manager/features/pedidos/presentation/pages/pedido_form_page.dart';
import 'package:bar_manager/features/pedidos/presentation/pages/pedido_detail_page.dart';
import 'package:bar_manager/features/cardapio/data/repositories/cardapio_repository_impl.dart';
import 'package:bar_manager/features/cardapio/presentation/controllers/cardapio_controller.dart';
import 'package:bar_manager/features/cardapio/presentation/pages/cardapio_page.dart';
import 'package:bar_manager/features/sobre/presentation/pages/sobre_page.dart';
import 'package:bar_manager/shared/widgets/app_shell.dart';
import 'package:bar_manager/shared/widgets/components/premium_search_field.dart';
import 'package:bar_manager/shared/widgets/components/category_arc_carousel.dart';
import 'package:bar_manager/shared/widgets/components/curved_category_selector.dart';
import 'package:bar_manager/shared/widgets/components/quantity_stepper_field.dart';
import 'package:bar_manager/shared/widgets/components/premium_text_field.dart';

Widget wrapWithApp(Widget child, AppDatabase database) {
  return ProviderScope(
    overrides: [appDatabaseProvider.overrideWithValue(database)],
    child: MaterialApp(theme: AppTheme.darkTheme, home: child),
  );
}

Future<void> enterInField(
  WidgetTester tester,
  String label,
  String text,
) async {
  final field = find.descendant(
    of: find.widgetWithText(PremiumTextField, label),
    matching: find.byType(TextFormField),
  );
  await tester.enterText(field, text);
}

void main() {
  late AppDatabase database;
  late DatabaseService databaseService;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    databaseService = DatabaseService(database);
  });

  tearDown(() {
    database.close();
  });

  Future<void> setPhoneSize(WidgetTester tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
  }

  group('SobrePage (migrated to PremiumCard)', () {
    testWidgets('renders info cards without exceptions', (tester) async {
      await setPhoneSize(tester);
      await tester.pumpWidget(wrapWithApp(const SobrePage(), database));
      await tester.pumpAndSettle();

      expect(find.text('Gestor Cezinha', skipOffstage: false), findsOneWidget);
      expect(
        find.text('Funciona sem internet', skipOffstage: false),
        findsOneWidget,
      );
      expect(
        find.text('Proteja seus dados', skipOffstage: false),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('ProdutoFormPage (migrated to Premium components)', () {
    testWidgets('orienta a selecionar categoria sem expor erro tÃ©cnico', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(412, 2200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      await CategoriaRepositoryImpl(databaseService).createCategoria('Espetos');

      await tester.pumpWidget(wrapWithApp(const ProdutoFormPage(), database));
      await tester.pumpAndSettle();
      await enterInField(tester, 'Nome *', 'Frango com bacon');
      await enterInField(tester, 'PreÃ§o de Venda *', '12,00');

      await tester.tap(find.text('Criar Produto'));
      await tester.pump();

      expect(find.text('Selecione uma categoria'), findsOneWidget);
      expect(find.text('Selecione a categoria do produto.'), findsOneWidget);
      expect(find.textContaining('Null check operator'), findsNothing);
      expect(await databaseService.produtos.get(), isEmpty);
      expect(tester.takeException(), isNull);

      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('explica que uma categoria precisa ser cadastrada', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(412, 2200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(wrapWithApp(const ProdutoFormPage(), database));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Criar Produto'));
      await tester.pump();

      expect(
        find.text(
          'Cadastre ou reative uma categoria antes de criar o produto.',
        ),
        findsOneWidget,
      );
      expect(find.textContaining('null'), findsNothing);
      expect(tester.takeException(), isNull);

      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('renders form, submits and shows AnimatedSnackBar', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(412, 2200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      final catRepo = CategoriaRepositoryImpl(databaseService);
      await catRepo.createCategoria('Bebidas');

      await tester.pumpWidget(wrapWithApp(const ProdutoFormPage(), database));
      await tester.pumpAndSettle();

      expect(find.text('Novo Produto'), findsOneWidget);
      expect(find.text('Nome *'), findsOneWidget);
      expect(find.text('Criar Produto'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Select the categoria first: picking one auto-fills the preÃ§o field
      // from the categoria's precoPadrao, which would otherwise clobber a
      // price typed in beforehand.
      await tester.tap(find.byType(DropdownButtonFormField<int>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bebidas').last);
      await tester.pumpAndSettle();

      await enterInField(tester, 'Nome *', 'Coca-Cola');
      await enterInField(tester, 'PreÃ§o de Venda *', '5,00');

      await tester.tap(find.text('Criar Produto'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Produto criado'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // AnimatedSnackBar self-dismisses via Future.delayed(3s); let it fire
      // so the timer doesn't outlive the test.
      await tester.pump(const Duration(seconds: 4));
    });
  });

  group('PedidoDetailPage (migrated to Premium components)', () {
    testWidgets('renders header, actions, items and add-item dialog', (
      tester,
    ) async {
      await setPhoneSize(tester);
      tester.view.physicalSize = const Size(320, 800);
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final catRepo = CategoriaRepositoryImpl(databaseService);
      final prodRepo = ProdutoRepositoryImpl(databaseService);
      final estoqueRepo = EstoqueRepositoryImpl(databaseService);
      final pedidoRepo = PedidoRepositoryImpl(databaseService, estoqueRepo);
      await database
          .into(database.caixa)
          .insert(
            CaixaCompanion.insert(
              dataAbertura: '2026-07-16 18:00:00',
              status: 'aberto',
            ),
          );

      final cat = await catRepo.createCategoria('Petiscos');
      final produto = await prodRepo.createProduto(
        nome: 'Produto Teste',
        categoriaId: cat.id,
        preco: 10.0,
        tipo: 'EC',
      );
      await estoqueRepo.ajustarEstoque(
        produto.id,
        'entrada',
        20,
        'Estoque de teste',
      );
      final cardapio = await CardapioRepositoryImpl(
        databaseService,
      ).createCardapio('CardÃ¡pio do teste', '2026-07-16');
      await CardapioRepositoryImpl(
        databaseService,
      ).addItemToCardapio(cardapio.id, produto.id, 20, produto.preco);
      final pedido = await pedidoRepo.createPedido(
        mesa: '05',
        dataAbertura: '2026-07-16',
      );
      await pedidoRepo.addItemToPedido(pedido.id, produto.id, 2, 10.0);

      await tester.pumpWidget(
        wrapWithApp(PedidoDetailPage(pedidoId: pedido.id), database),
      );
      await tester.pumpAndSettle();

      expect(find.text('Em Andamento'), findsOneWidget);
      expect(find.text('Finalizar'), findsOneWidget);
      expect(find.text('Subtotal'), findsOneWidget);
      expect(find.text('Desconto'), findsOneWidget);
      expect(find.text('Total'), findsOneWidget);
      expect(find.byTooltip('InÃ­cio'), findsOneWidget);
      expect(find.byTooltip('Pedidos'), findsOneWidget);
      expect(find.byTooltip('CardÃ¡pio'), findsOneWidget);
      expect(find.byTooltip('Caixa'), findsOneWidget);
      expect(find.byTooltip('Mais'), findsOneWidget);
      expect(find.byTooltip('Adicionar Item'), findsOneWidget);
      expect(find.byType(ClipPath), findsWidgets);
      expect(tester.takeException(), isNull);

      await tester.drag(find.byType(ListView).first, const Offset(0, -400));
      await tester.pumpAndSettle();
      expect(find.text('Cancelar'), findsOneWidget);
      expect(find.text('Produto Teste'), findsOneWidget);
      await tester.tap(find.byTooltip('Adicionar Item'));
      await tester.pumpAndSettle();

      expect(find.text('Selecione vÃ¡rios produtos de uma vez'), findsOneWidget);
      expect(find.text('Todos'), findsOneWidget);
      expect(find.byTooltip('Aumentar quantidade'), findsOneWidget);
      expect(find.text('Adicionar'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('abrir pedido em andamento exibe detalhe sem travar', (
    tester,
  ) async {
    final now = DateTime.now();
    final date =
        '${now.year.toString().padLeft(4, '0')}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
    await database
        .into(database.caixa)
        .insert(
          CaixaCompanion.insert(
            dataAbertura: '$date 18:00:00',
            status: 'aberto',
          ),
        );
    final category = await CategoriaRepositoryImpl(
      databaseService,
    ).createCategoria('Petiscos');
    final product = await ProdutoRepositoryImpl(databaseService).createProduto(
      nome: 'Pastel de queijo',
      categoriaId: category.id,
      preco: 10,
      tipo: 'EC',
    );
    final stockRepository = EstoqueRepositoryImpl(databaseService);
    await stockRepository.ajustarEstoque(
      product.id,
      'entrada',
      10,
      'Entrada para teste',
    );
    final menuRepository = CardapioRepositoryImpl(databaseService);
    final menu = await menuRepository.createCardapio('CardÃ¡pio de hoje', date);
    await menuRepository.addItemToCardapio(menu.id, product.id, 10, 10);
    final orderRepository = PedidoRepositoryImpl(
      databaseService,
      stockRepository,
    );
    final order = await orderRepository.createPedido(
      mesa: '05',
      dataAbertura: date,
    );
    await orderRepository.addItemToPedido(order.id, product.id, 1, 10);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(database)],
        child: const GestorCezinhaApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(
      find.descendant(
        of: find.byType(AppBottomDock),
        matching: find.byTooltip('Pedidos'),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pump();
    final orderCard = find.textContaining(
      'Pedido #${order.id}',
      skipOffstage: false,
    );
    expect(orderCard, findsOneWidget);
    await tester.tap(orderCard);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pump();

    expect(find.text('Itens do Pedido', skipOffstage: false), findsOneWidget);
    expect(find.text('Pastel de queijo', skipOffstage: false), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('novo pedido ajusta quantidade com stepper e mostra resumo', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final now = DateTime.now();
    final date =
        '${now.year.toString().padLeft(4, '0')}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
    await database
        .into(database.caixa)
        .insert(CaixaCompanion.insert(dataAbertura: date, status: 'aberto'));
    final category = await CategoriaRepositoryImpl(
      databaseService,
    ).createCategoria('Bebidas');
    final product = await ProdutoRepositoryImpl(databaseService).createProduto(
      nome: 'Suco de laranja',
      categoriaId: category.id,
      preco: 8,
      tipo: 'EC',
    );
    await EstoqueRepositoryImpl(
      databaseService,
    ).ajustarEstoque(product.id, 'entrada', 12, 'Entrada para teste');
    final menuRepository = CardapioRepositoryImpl(databaseService);
    final menu = await menuRepository.createCardapio('CardÃ¡pio de hoje', date);
    await menuRepository.addItemToCardapio(
      menu.id,
      product.id,
      5,
      product.preco,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          cardapioAtivoProvider.overrideWith((ref) async => menu),
          cardapioItensProvider(
            menu.id,
          ).overrideWith((ref) => menuRepository.getCardapioItens(menu.id)),
        ],
        child: MaterialApp(theme: AppTheme.darkTheme, home: PedidoFormPage()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView).first, const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(find.byType(QuantityStepperField), findsOneWidget);
    expect(find.text('Desconto'), findsOneWidget);
    expect(find.text('Total'), findsOneWidget);
    expect(find.text('Criar pedido'), findsOneWidget);

    final increase = find.byTooltip('Aumentar quantidade');
    await tester.ensureVisible(increase);
    await tester.tap(increase);
    await tester.pumpAndSettle();

    expect(find.text('Subtotal Â· 1 item'), findsOneWidget);
    expect(find.textContaining('8,00'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('cardapio inicial exibe carrossel e filtra por categoria', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final today = DateTime.now();
    final date =
        '${today.year.toString().padLeft(4, '0')}-'
        '${today.month.toString().padLeft(2, '0')}-'
        '${today.day.toString().padLeft(2, '0')}';
    final categoryRepository = CategoriaRepositoryImpl(databaseService);
    final productRepository = ProdutoRepositoryImpl(databaseService);
    final drinksCategory = await categoryRepository.createCategoria('Bebidas');
    final snacksCategory = await categoryRepository.createCategoria('Petiscos');
    final drink = await productRepository.createProduto(
      nome: 'Suco de laranja',
      categoriaId: drinksCategory.id,
      preco: 8,
      tipo: 'EC',
    );
    final snack = await productRepository.createProduto(
      nome: 'Pastel de queijo',
      categoriaId: snacksCategory.id,
      preco: 10,
      tipo: 'EC',
    );
    final stockRepository = EstoqueRepositoryImpl(databaseService);
    await stockRepository.ajustarEstoque(
      drink.id,
      'entrada',
      12,
      'Entrada para teste',
    );
    await stockRepository.ajustarEstoque(
      snack.id,
      'entrada',
      12,
      'Entrada para teste',
    );
    final menuRepository = CardapioRepositoryImpl(databaseService);
    final menu = await menuRepository.createCardapio('CardÃ¡pio de hoje', date);
    await menuRepository.addItemToCardapio(menu.id, drink.id, 5, drink.preco);
    await menuRepository.addItemToCardapio(menu.id, snack.id, 5, snack.preco);

    await tester.pumpWidget(wrapWithApp(const CardapioPage(), database));
    await tester.pumpAndSettle();

    await tester.dragFrom(const Offset(160, 400), const Offset(0, -400));
    await tester.pumpAndSettle();

    expect(find.text('Gestor Cezinha', skipOffstage: false), findsOneWidget);
    expect(find.text('Abrir cardÃ¡pio', skipOffstage: false), findsNothing);
    expect(
      find.byType(CategoryArcCarousel, skipOffstage: false),
      findsOneWidget,
    );
    expect(
      find.byKey(
        ValueKey('menu-product-card-${drink.id}'),
        skipOffstage: false,
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(
        ValueKey('menu-product-card-${snack.id}'),
        skipOffstage: false,
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);

    await tester.tap(
      find.byKey(ValueKey('home-category-${snacksCategory.id}')),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(
        ValueKey('menu-product-card-${drink.id}'),
        skipOffstage: false,
      ),
      findsNothing,
    );
    expect(
      find.byKey(
        ValueKey('menu-product-card-${snack.id}'),
        skipOffstage: false,
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('cardapio ativo filtra produtos e ajusta oferta inline', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final category = await CategoriaRepositoryImpl(
      databaseService,
    ).createCategoria('Bebidas');
    final snackCategory = await CategoriaRepositoryImpl(
      databaseService,
    ).createCategoria('Petiscos');
    final product = await ProdutoRepositoryImpl(databaseService).createProduto(
      nome: 'Suco de laranja',
      categoriaId: category.id,
      preco: 8,
      tipo: 'EC',
    );
    final snack = await ProdutoRepositoryImpl(databaseService).createProduto(
      nome: 'Pastel de queijo',
      categoriaId: snackCategory.id,
      preco: 10,
      tipo: 'EC',
    );
    await EstoqueRepositoryImpl(
      databaseService,
    ).ajustarEstoque(product.id, 'entrada', 12, 'Entrada para teste');
    await EstoqueRepositoryImpl(
      databaseService,
    ).ajustarEstoque(snack.id, 'entrada', 12, 'Entrada para teste');
    final repository = CardapioRepositoryImpl(databaseService);
    final cardapio = await repository.createCardapio(
      'CardÃ¡pio de teste',
      '2026-07-16',
    );
    await repository.addItemToCardapio(
      cardapio.id,
      product.id,
      5,
      product.preco,
    );
    await repository.addItemToCardapio(cardapio.id, snack.id, 5, snack.preco);

    await tester.pumpWidget(
      wrapWithApp(CardapioDetailPage(cardapio: cardapio), database),
    );
    await tester.pumpAndSettle();

    expect(find.byType(PremiumSearchField), findsOneWidget);
    expect(find.byType(CurvedCategorySelector), findsOneWidget);
    expect(find.text('Novo pedido'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final snackCategoryOption = find.byKey(
      ValueKey('category-${snackCategory.id}'),
    );
    await tester.ensureVisible(snackCategoryOption);
    await tester.tap(snackCategoryOption);
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(find.text('Pastel de queijo'), findsOneWidget);
    expect(find.text('Suco de laranja'), findsNothing);
    expect(find.byType(QuantityStepperField), findsOneWidget);

    final drinkCategoryOption = find.byKey(ValueKey('category-${category.id}'));
    await tester.ensureVisible(drinkCategoryOption);
    await tester.tap(drinkCategoryOption);
    await tester.pumpAndSettle();

    final searchField = find.descendant(
      of: find.byType(PremiumSearchField),
      matching: find.byType(TextField),
    );
    await tester.ensureVisible(searchField);
    await tester.enterText(searchField, 'produto inexistente');
    await tester.pumpAndSettle();
    expect(find.text('Nenhum produto encontrado'), findsOneWidget);

    await tester.enterText(searchField, 'suco');
    await tester.pumpAndSettle();
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    final increase = find.byTooltip('Aumentar oferta');
    await tester.drag(find.byType(ListView).first, const Offset(0, -500));
    await tester.pumpAndSettle();
    await tester.ensureVisible(increase);
    await tester.tap(increase);
    await tester.pumpAndSettle();

    final updatedItems = await repository.getCardapioItens(cardapio.id);
    expect(
      updatedItems
          .firstWhere((item) => item.produtoId == product.id)
          .quantidadeDisponivel,
      6,
    );
    expect(tester.takeException(), isNull);
  });
}

