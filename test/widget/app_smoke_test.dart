import 'dart:ui' show Size;

import 'package:flutter/material.dart' show MediaQuery, SizedBox;
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/native.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:bar_manager/app.dart';
import 'package:bar_manager/core/config/app_config.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/core/database/app_database_provider.dart';
import 'package:bar_manager/shared/widgets/app_shell.dart';
import 'package:bar_manager/shared/widgets/components/sparkline_widget.dart';

void main() {
  testWidgets('App renders without errors', (WidgetTester tester) async {
    await initializeDateFormatting('pt_BR');

    final database = AppDatabase(NativeDatabase.memory());

    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(database)],
        child: const GestorCezinhaApp(),
      ),
    );

    await tester.pumpAndSettle();

    for (final label in ['InÃ­cio', 'Pedidos', 'CardÃ¡pio', 'Caixa', 'Mais']) {
      expect(find.byTooltip(label), findsOneWidget);
    }
    expect(
      find.text('Faturamento do dia', skipOffstage: false),
      findsOneWidget,
    );
    expect(find.text('Ticket mÃ©dio', skipOffstage: false), findsOneWidget);
    expect(find.byType(SparklineWidget, skipOffstage: false), findsNWidgets(4));
    expect(
      find.textContaining('Erro ao buscar mÃ©tricas', skipOffstage: false),
      findsNothing,
    );
    expect(tester.takeException(), isNull);

    expect(find.byType(AppBottomDock), findsOneWidget);
    final dock = tester.element(find.byType(AppBottomDock));
    final dockBounds = tester.getRect(find.byType(AppBottomDock));
    await tester.tap(find.byTooltip('Pedidos'));
    await tester.pumpAndSettle();
    expect(identical(tester.element(find.byType(AppBottomDock)), dock), isTrue);
    expect(tester.getRect(find.byType(AppBottomDock)), dockBounds);
    expect(
      tester.widget<AppBottomDock>(find.byType(AppBottomDock)).selectedIndex,
      1,
    );

    await tester.tap(find.byTooltip('InÃ­cio'));
    await tester.pumpAndSettle();
    expect(find.text('Gestor Cezinha', skipOffstage: false), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await database.close();
    addTearDown(() => tester.view.resetPhysicalSize());
  });

  testWidgets('modo confortÃ¡vel aplica escala mÃ­nima sem quebrar o app', (
    WidgetTester tester,
  ) async {
    await initializeDateFormatting('pt_BR');
    final database = AppDatabase(NativeDatabase.memory());
    final config = AppConfigNotifier()..setComfortableView(true);
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          appConfigProvider.overrideWith((ref) => config),
        ],
        child: const GestorCezinhaApp(),
      ),
    );
    await tester.pumpAndSettle();

    final dashboard = find.text('Gestor Cezinha', skipOffstage: false);
    expect(dashboard, findsOneWidget);
    expect(MediaQuery.textScalerOf(tester.element(dashboard)).scale(1), 1.15);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    await database.close();
    tester.view.resetPhysicalSize();
  });
}

