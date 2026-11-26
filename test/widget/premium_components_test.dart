import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bar_manager/shared/widgets/components/components.dart';
import 'package:bar_manager/core/design/design_system.dart';

Widget wrapWithApp(Widget child) {
  return MaterialApp(theme: AppTheme.darkTheme, home: Scaffold(body: child));
}

void main() {
  group('PremiumButton', () {
    testWidgets('renders label and responds to tap', (tester) async {
      bool tapped = false;
      await tester.pumpWidget(
        wrapWithApp(
          PremiumButton(label: 'Testar', onPressed: () => tapped = true),
        ),
      );
      expect(find.text('Testar'), findsOneWidget);
      await tester.tap(find.text('Testar'));
      expect(tapped, isTrue);
    });

    testWidgets('shows loading indicator when isLoading', (tester) async {
      await tester.pumpWidget(
        wrapWithApp(const PremiumButton(label: 'Salvar', isLoading: true)),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('does not fire onPressed when disabled', (tester) async {
      bool tapped = false;
      await tester.pumpWidget(
        wrapWithApp(
          PremiumButton(
            label: 'Desabilitado',
            onPressed: () => tapped = true,
            isDisabled: true,
          ),
        ),
      );
      await tester.tap(find.text('Desabilitado'));
      expect(tapped, isFalse);
    });

    testWidgets('renders with icon', (tester) async {
      await tester.pumpWidget(
        wrapWithApp(
          const PremiumButton(label: 'Com Ã­cone', icon: Icons.add_rounded),
        ),
      );
      expect(find.byIcon(Icons.add_rounded), findsOneWidget);
    });
  });

  group('EmptyState', () {
    testWidgets('renders title, message and icon', (tester) async {
      await tester.pumpWidget(
        wrapWithApp(
          const EmptyState(
            icon: Icons.error_outline_rounded,
            title: 'Erro',
            message: 'Algo deu errado.',
          ),
        ),
      );
      expect(find.text('Erro'), findsOneWidget);
      expect(find.text('Algo deu errado.'), findsOneWidget);
      expect(find.byIcon(Icons.error_outline_rounded), findsOneWidget);
    });

    testWidgets('renders action button when provided', (tester) async {
      bool action = false;
      await tester.pumpWidget(
        wrapWithApp(
          EmptyState(
            icon: Icons.info_rounded,
            title: 'Vazio',
            message: 'Nada aqui.',
            actionLabel: 'Adicionar',
            onAction: () => action = true,
          ),
        ),
      );
      expect(find.text('Adicionar'), findsOneWidget);
      await tester.tap(find.text('Adicionar'));
      expect(action, isTrue);
    });

    testWidgets('renders secondary action', (tester) async {
      bool secondary = false;
      await tester.pumpWidget(
        wrapWithApp(
          EmptyState(
            icon: Icons.info_rounded,
            title: 'Teste',
            message: 'Mensagem',
            secondaryLabel: 'Pular',
            onSecondaryAction: () => secondary = true,
          ),
        ),
      );
      expect(find.text('Pular'), findsOneWidget);
      await tester.tap(find.text('Pular'));
      expect(secondary, isTrue);
    });
  });

  group('StatusBadge', () {
    testWidgets('renders with em_andamento type', (tester) async {
      await tester.pumpWidget(
        wrapWithApp(const StatusBadge(type: StatusType.emAndamento)),
      );
      expect(find.text('Em Andamento'), findsOneWidget);
    });

    testWidgets('renders with ec type', (tester) async {
      await tester.pumpWidget(
        wrapWithApp(const StatusBadge(type: StatusType.ec)),
      );
      expect(find.text('Edson Cesar'), findsOneWidget);
    });

    testWidgets('renders with custom type', (tester) async {
      await tester.pumpWidget(
        wrapWithApp(
          const StatusBadge(
            type: StatusType.custom,
            customLabel: 'Personalizado',
            customColor: Colors.purple,
          ),
        ),
      );
      expect(find.text('Personalizado'), findsOneWidget);
    });

    testWidgets('renders in pill mode', (tester) async {
      await tester.pumpWidget(
        wrapWithApp(
          const StatusBadge(type: StatusType.finalizado, isPill: true),
        ),
      );
      expect(find.text('Finalizado'), findsOneWidget);
    });
  });

  group('LoadingView', () {
    testWidgets('renders default message', (tester) async {
      await tester.pumpWidget(wrapWithApp(const LoadingView()));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('renders custom message', (tester) async {
      await tester.pumpWidget(
        wrapWithApp(const LoadingView(message: 'Carregando...')),
      );
      expect(find.text('Carregando...'), findsOneWidget);
    });
  });

  group('SectionTitle', () {
    testWidgets('renders title and icon', (tester) async {
      await tester.pumpWidget(
        wrapWithApp(
          const SectionTitle(
            title: 'SeÃ§Ã£o',
            icon: Icons.star_rounded,
            color: AppColors.moduleDashboard,
          ),
        ),
      );
      expect(find.text('SeÃ§Ã£o'), findsOneWidget);
      expect(find.byIcon(Icons.star_rounded), findsOneWidget);
    });
  });

  group('PremiumCard', () {
    testWidgets('renders child widget', (tester) async {
      await tester.pumpWidget(
        wrapWithApp(const PremiumCard(child: Text('ConteÃºdo do card'))),
      );
      expect(find.text('ConteÃºdo do card'), findsOneWidget);
    });

    testWidgets('responds to onTap', (tester) async {
      bool tapped = false;
      await tester.pumpWidget(
        wrapWithApp(
          PremiumCard(
            onTap: () => tapped = true,
            child: const Text('ClicÃ¡vel'),
          ),
        ),
      );
      await tester.tap(find.text('ClicÃ¡vel'));
      expect(tapped, isTrue);
    });
  });

  group('MetricCard', () {
    testWidgets('renders title, value and icon', (tester) async {
      await tester.pumpWidget(
        wrapWithApp(
          const MetricCard(
            title: 'Vendas',
            value: 'R\$ 1.500',
            icon: Icons.attach_money_rounded,
            color: AppColors.success,
          ),
        ),
      );
      expect(find.text('Vendas'), findsOneWidget);
      expect(find.text('R\$ 1.500'), findsOneWidget);
      expect(find.byIcon(Icons.attach_money_rounded), findsOneWidget);
    });

    testWidgets('renders compact variant', (tester) async {
      await tester.pumpWidget(
        wrapWithApp(
          const MetricCard(
            title: 'Total',
            value: '42',
            icon: Icons.inventory_2_rounded,
            color: AppColors.moduleProdutos,
            compact: true,
          ),
        ),
      );
      expect(find.text('Total'), findsOneWidget);
      expect(find.text('42'), findsOneWidget);
    });
  });

  group('AnimatedSnackBar', () {
    testWidgets('usa texto normal e fecha automaticamente', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: Builder(
              builder:
                  (context) => FilledButton(
                    onPressed:
                        () => AnimatedSnackBar.show(
                          context: context,
                          message: 'Tema alterado para Escuro',
                          icon: Icons.check_rounded,
                        ),
                    child: const Text('Alterar tema'),
                  ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Alterar tema'));
      await tester.pumpAndSettle(const Duration(milliseconds: 400));
      final message = find.text('Tema alterado para Escuro');
      expect(message, findsOneWidget);
      expect(
        tester.widget<Text>(message).style?.decoration,
        TextDecoration.none,
      );
      expect(tester.takeException(), isNull);

      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(message, findsNothing);
    });
  });
}

