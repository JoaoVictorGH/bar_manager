import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bar_manager/app.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/core/database/app_database_provider.dart';
import 'package:bar_manager/core/design/design_system.dart';
import 'package:bar_manager/features/backup/presentation/pages/backup_page.dart';
import 'package:bar_manager/features/configuracoes/presentation/pages/configuracoes_page.dart';
import 'package:bar_manager/features/cardapio/presentation/pages/cardapio_page.dart';
import 'package:bar_manager/features/caixa/presentation/pages/caixa_page.dart';
import 'package:bar_manager/features/caixa/presentation/pages/encerrar_dia_page.dart';
import 'package:bar_manager/features/despesas/presentation/pages/despesas_page.dart';
import 'package:bar_manager/features/estoque/presentation/pages/estoque_page.dart';
import 'package:bar_manager/features/insumos/presentation/pages/insumos_page.dart';
import 'package:bar_manager/features/produtos/presentation/pages/produtos_page.dart';
import 'package:bar_manager/features/produtos/presentation/pages/produto_form_page.dart';
import 'package:bar_manager/features/pedidos/presentation/pages/pedido_form_page.dart';
import 'package:bar_manager/features/pedidos/presentation/pages/pedidos_page.dart';
import 'package:bar_manager/features/relatorios/presentation/pages/relatorios_page.dart';
import 'package:bar_manager/features/relatorios/presentation/pages/historico_page.dart';
import 'package:bar_manager/features/mais/presentation/pages/mais_page.dart';
import 'package:bar_manager/features/sobre/presentation/pages/sobre_page.dart';
import 'package:bar_manager/shared/widgets/app_shell.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  for (final width in [320.0, 360.0, 393.0, 430.0]) {
    testWidgets('dashboard sem overflow em ${width.toInt()}dp e fonte 150%', (
      tester,
    ) async {
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      tester.view.physicalSize = Size(width, 800);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [appDatabaseProvider.overrideWithValue(database)],
          child: const GestorCezinhaApp(),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byTooltip('InÃ­cio'), findsOneWidget);
    });
  }

  testWidgets('navegaÃ§Ã£o principal sem overflow em 320dp', (tester) async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(database)],
        child: const GestorCezinhaApp(),
      ),
    );
    await tester.pumpAndSettle();

    final dock = find.byType(AppBottomDock);
    for (final label in ['InÃ­cio', 'Pedidos', 'CardÃ¡pio', 'Caixa', 'Mais']) {
      expect(
        find.descendant(of: dock, matching: find.byTooltip(label)),
        findsOneWidget,
        reason: 'A aba $label deve continuar acessÃ­vel no rodapÃ©.',
      );
    }

    for (final icon in [
      Icons.receipt_long_outlined,
      Icons.restaurant_menu_outlined,
      Icons.point_of_sale_outlined,
      Icons.grid_view_outlined,
    ]) {
      await tester.tap(find.byIcon(icon));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'Falha ao abrir $icon');
    }

    expect(find.byTooltip('CardÃ¡pio'), findsOneWidget);
  });

  testWidgets('dock recorta o feedback de hover no formato arredondado', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar: AppBottomDock(
            selectedIndex: 0,
            onSelected: (_) {},
          ),
        ),
      ),
    );

    final dock = find.byType(AppBottomDock);
    final dockMaterial = find.byKey(const ValueKey('app-bottom-dock-material'));
    final material = tester.widget<Material>(dockMaterial);
    expect(material.clipBehavior, Clip.antiAlias);
    expect(material.borderRadius, BorderRadius.circular(36));

    final boundsBeforeHover = tester.getRect(dock);
    final hoverTarget = find.byTooltip('CardÃ¡pio');
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: tester.getCenter(hoverTarget));
    await mouse.moveTo(tester.getCenter(hoverTarget));
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.getRect(dock), boundsBeforeHover);
    expect(tester.takeException(), isNull);
    await mouse.removePointer();
  });

  testWidgets('aÃ§Ãµes do cardÃ¡pio ficam inteiras em 320dp e fonte 150%', (
    tester,
  ) async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(database)],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const CardapioPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    final criarTexto = find.text('Criar hoje', skipOffstage: false);
    final criar = find.ancestor(
      of: criarTexto,
      matching: find.byWidgetPredicate(
        (widget) => widget is FilledButton,
        skipOffstage: false,
      ),
    );
    expect(criarTexto, findsOneWidget);
    expect(criar, findsOneWidget);
    expect(tester.getSize(criar).width, greaterThan(240));
    expect(find.text('Copiar Ãºltimo', skipOffstage: false), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  final secondaryPages = <String, Widget>{
    'produtos': const ProdutosPage(),
    'categorias': const CategoriasPage(),
    'novo produto': const ProdutoFormPage(),
    'estoque': const EstoquePage(),
    'movimentaÃ§Ã£o de estoque': const MovimentacaoFormPage(),
    'cardÃ¡pio': const CardapioPage(),
    'novo pedido': const PedidoFormPage(),
    'caixa': const CaixaPage(),
    'encerrar dia': const EncerrarDiaPage(),
    'insumos': const InsumosPage(),
    'despesas': const DespesasPage(),
    'relatÃ³rios': const RelatoriosPage(),
    'histÃ³rico': const HistoricoPage(),
    'backup': const BackupPage(),
    'configuraÃ§Ãµes': const ConfiguracoesPage(),
    'mais': const MaisPage(),
    'sobre': const SobrePage(),
  };
  const expectedContent = <String, String>{
    'produtos': 'Nenhum produto encontrado',
    'categorias': 'Nenhuma categoria',
    'estoque': 'Estoque vazio',
    'cardÃ¡pio': 'Ainda nÃ£o criado',
    'pedidos': 'Nenhum pedido',
    'caixa': 'Caixa Fechado',
    'insumos': 'Nenhum insumo encontrado',
    'despesas': 'Nenhuma despesa encontrada',
    'relatÃ³rios': 'Nenhum relatÃ³rio',
    'histÃ³rico': 'Receita Total',
    'backup': 'Exportar e compartilhar',
    'configuraÃ§Ãµes': 'Perfil',
  };
  for (final entry in secondaryPages.entries) {
    testWidgets('${entry.key} sem overflow em 320dp e fonte 150%', (
      tester,
    ) async {
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      tester.view.physicalSize = const Size(320, 800);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [appDatabaseProvider.overrideWithValue(database)],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            home: entry.value,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final exception = tester.takeException();
      expect(exception, isNull);
      expect(
        find.text('Erro ao carregar', skipOffstage: false),
        findsNothing,
        reason: '${entry.key} abriu no estado de erro',
      );
      final expected = expectedContent[entry.key];
      if (expected != null) {
        expect(
          find.textContaining(expected, skipOffstage: false),
          findsWidgets,
          reason: '${entry.key} nÃ£o exibiu o conteÃºdo esperado',
        );
      }
    });
  }

  testWidgets(
    'formulÃ¡rio de produto preenchido permanece legÃ­vel em 320dp e fonte 150%',
    (tester) async {
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final categoriaId = await database
          .into(database.categorias)
          .insert(
            CategoriasCompanion.insert(
              nome: 'Espetos artesanais e especiais',
              precoPadrao: const Value(15),
            ),
          );
      final produtoId = await database
          .into(database.produtos)
          .insert(
            ProdutosCompanion.insert(
              nome: 'Frango com bacon e tempero especial',
              categoriaId: categoriaId,
              preco: 18,
              precoCusto: const Value(9),
              markupPercentual: const Value(100),
              rendimentoLote: const Value(20),
              tipo: 'EC',
            ),
          );
      final produto = (await database.select(database.produtos).get())
          .singleWhere((item) => item.id == produtoId);

      tester.view.physicalSize = const Size(320, 800);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [appDatabaseProvider.overrideWithValue(database)],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: ProdutoFormPage(produto: produto),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.scrollUntilVisible(
        find.text('Salvar AlteraÃ§Ãµes'),
        350,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Salvar AlteraÃ§Ãµes'), findsOneWidget);
    },
  );

  testWidgets('telas preenchidas permanecem legiveis em 320dp e fonte 150%', (
    tester,
  ) async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final categoriaId = await database
        .into(database.categorias)
        .insert(
          CategoriasCompanion.insert(
            nome: 'Espetos artesanais especiais',
            descricao: const Value(
              'Produtos preparados para o atendimento do turno noturno',
            ),
            precoPadrao: const Value(15),
          ),
        );
    final produtoId = await database
        .into(database.produtos)
        .insert(
          ProdutosCompanion.insert(
            nome: 'Frango com bacon e tempero especial',
            categoriaId: categoriaId,
            preco: 18,
            precoCusto: const Value(9),
            markupPercentual: const Value(120),
            tipo: 'EC',
          ),
        );
    await database
        .into(database.estoque)
        .insert(
          EstoqueCompanion.insert(
            produtoId: produtoId,
            quantidadeAtual: const Value(2),
            quantidadeMinima: const Value(5),
          ),
        );
    final hoje = DateTime.now().toIso8601String().substring(0, 10);
    final cardapioId = await database
        .into(database.cardapios)
        .insert(
          CardapiosCompanion.insert(nome: 'Cardapio operacional', data: hoje),
        );
    await database
        .into(database.itensCardapio)
        .insert(
          ItensCardapioCompanion.insert(
            cardapioId: cardapioId,
            produtoId: produtoId,
            quantidadeDisponivel: 2,
            preco: 18,
          ),
        );
    final insumoId = await database
        .into(database.insumos)
        .insert(
          InsumosCompanion.insert(nome: 'Bacon fatiado defumado', unidade: 'g'),
        );
    await database
        .into(database.comprasInsumos)
        .insert(
          ComprasInsumosCompanion.insert(
            insumoId: insumoId,
            quantidadeCompra: 1,
            unidadeCompra: 'kg',
            valorTotal: 40,
            quantidadeBase: 1000,
            custoUnitarioBase: .04,
            dataCompra: DateTime.now(),
          ),
        );
    await database
        .into(database.relatorios)
        .insert(
          RelatoriosCompanion.insert(
            tipo: 'semanal',
            dataInicio: hoje,
            dataFim: hoje,
            receitaTotal: const Value(180),
            totalPedidos: const Value(12),
            produtosVendidos: const Value(18),
            ticketMedio: const Value(15),
            lucroEstimado: const Value(72),
          ),
        );
    final caixaId = await database
        .into(database.caixa)
        .insert(
          CaixaCompanion.insert(dataAbertura: '$hoje 18:00', status: 'aberto'),
        );
    await database
        .into(database.pedidos)
        .insert(
          PedidosCompanion.insert(
            mesa: const Value('BalcÃ£o teste'),
            status: 'em_andamento',
            dataAbertura: '$hoje 18:10',
            caixaId: Value(caixaId),
          ),
        );
    await database
        .into(database.despesas)
        .insert(
          DespesasCompanion.insert(
            data: '$hoje 18:15',
            diaOperacional: Value(hoje),
            tipo: 'variavel',
            descricao: 'CarvÃ£o para produÃ§Ã£o',
            valor: 25,
          ),
        );

    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final pages = <(Widget, String)>[
      (const ProdutosPage(), 'Frango com bacon'),
      (const CategoriasPage(), 'Espetos artesanais'),
      (const EstoquePage(), 'Frango com bacon'),
      (const CardapioPage(), 'Cardapio operacional'),
      (const PedidosPage(), 'BalcÃ£o teste'),
      (const CaixaPage(), 'Caixa aberto'),
      (const InsumosPage(), 'Bacon fatiado'),
      (const DespesasPage(), 'CarvÃ£o para produÃ§Ã£o'),
      (const RelatoriosPage(), 'Receita do relatÃ³rio mais recente'),
    ];
    for (final page in pages) {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [appDatabaseProvider.overrideWithValue(database)],
          child: MaterialApp(theme: AppTheme.lightTheme, home: page.$1),
        ),
      );
      await tester.pumpAndSettle();
      final filledException = tester.takeException();
      expect(
        filledException,
        isNull,
        reason: 'Overflow ou erro ao renderizar ${page.$1.runtimeType}',
      );
      expect(
        find.textContaining(page.$2),
        findsWidgets,
        reason: '${page.$1.runtimeType} nÃ£o exibiu os dados persistidos',
      );
      if (page.$1 is ProdutosPage) {
        await tester.tap(find.textContaining('Frango com bacon').first);
        await tester.pumpAndSettle();
        expect(
          tester.takeException(),
          isNull,
          reason: 'O card expandido de produto apresentou overflow',
        );
        expect(find.text('Entrada no estoque'), findsOneWidget);
      }
    }
  });

  test('tipografia-base herda a cor do tema para manter contraste', () {
    expect(AppTypography.bodyMedium.color, isNull);
    expect(AppTypography.titleLarge.color, isNull);
    expect(AppTypography.caption.color, isNull);
  });
}

