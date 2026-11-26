import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:bar_manager/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:bar_manager/features/pedidos/presentation/pages/pedido_detail_page.dart';
import 'package:bar_manager/features/produtos/presentation/pages/produtos_page.dart';
import 'package:bar_manager/features/pedidos/presentation/pages/pedidos_page.dart';
import 'package:bar_manager/features/cardapio/presentation/pages/cardapio_page.dart';
import 'package:bar_manager/features/estoque/presentation/pages/estoque_page.dart';
import 'package:bar_manager/features/caixa/presentation/pages/caixa_page.dart';
import 'package:bar_manager/features/relatorios/presentation/pages/relatorios_page.dart';
import 'package:bar_manager/features/configuracoes/presentation/pages/configuracoes_page.dart';
import 'package:bar_manager/features/backup/presentation/pages/backup_page.dart';
import 'package:bar_manager/features/sobre/presentation/pages/sobre_page.dart';
import 'package:bar_manager/features/insumos/presentation/pages/insumos_page.dart';
import 'package:bar_manager/features/despesas/presentation/pages/despesas_page.dart';
import 'package:bar_manager/features/caixa/presentation/pages/encerrar_dia_page.dart';
import 'package:bar_manager/features/relatorios/presentation/pages/historico_page.dart';
import 'package:bar_manager/features/mais/presentation/pages/mais_page.dart';
import 'package:bar_manager/shared/widgets/app_shell.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();

/// NavegaÃ§Ã£o principal do aplicativo.
final appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/',
  routes: [
    StatefulShellRoute(
      builder:
          (context, state, navigationShell) =>
              _MainTabShell(navigationShell: navigationShell),
      navigatorContainerBuilder: _animatedBranchContainer,
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/',
              name: 'dashboard',
              builder: (context, state) => const DashboardPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/pedidos',
              name: 'pedidos',
              builder: (context, state) => const PedidosPage(),
              routes: [
                GoRoute(
                  path: ':pedidoId',
                  builder: (context, state) {
                    final pedidoId =
                        int.tryParse(state.pathParameters['pedidoId'] ?? '') ??
                        0;
                    return PedidoDetailPage(pedidoId: pedidoId);
                  },
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/cardapio',
              name: 'cardapio',
              builder: (context, state) => const CardapioPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/caixa',
              name: 'caixa',
              builder: (context, state) => const CaixaPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/mais',
              name: 'mais',
              builder: (context, state) => const MaisPage(),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/produtos',
      name: 'produtos',
      builder: (context, state) => const ProdutosPage(),
    ),
    GoRoute(
      path: '/categorias',
      name: 'categorias',
      builder: (context, state) => const CategoriasPageWrapper(),
    ),
    GoRoute(
      path: '/estoque',
      name: 'estoque',
      builder: (context, state) => const EstoquePage(),
    ),
    GoRoute(
      path: '/relatorios',
      name: 'relatorios',
      builder: (context, state) => const RelatoriosPage(),
    ),
    GoRoute(
      path: '/configuracoes',
      name: 'configuracoes',
      builder: (context, state) => const ConfiguracoesPage(),
    ),
    GoRoute(
      path: '/backup',
      name: 'backup',
      builder: (context, state) => const BackupPage(),
    ),
    GoRoute(
      path: '/sobre',
      name: 'sobre',
      builder: (context, state) => const SobrePage(),
    ),
    GoRoute(
      path: '/insumos',
      name: 'insumos',
      builder: (context, state) => const InsumosPage(),
    ),
    GoRoute(
      path: '/despesas',
      name: 'despesas',
      builder: (context, state) => const DespesasPage(),
    ),
    GoRoute(
      path: '/encerrar-dia',
      name: 'encerrar-dia',
      builder: (context, state) => const EncerrarDiaPage(),
    ),
    GoRoute(
      path: '/historico',
      name: 'historico',
      builder: (context, state) => const HistoricoPage(),
    ),
  ],
);

Widget _animatedBranchContainer(
  BuildContext context,
  StatefulNavigationShell navigationShell,
  List<Widget> children,
) {
  final order = List<int>.generate(children.length, (index) => index)
    ..sort((a, b) {
      if (a == navigationShell.currentIndex) return 1;
      if (b == navigationShell.currentIndex) return -1;
      return a.compareTo(b);
    });

  return Stack(
    fit: StackFit.expand,
    children: [
      for (final index in order)
        Positioned.fill(
          key: ValueKey('main-tab-$index'),
          child: _AnimatedBranch(
            active: index == navigationShell.currentIndex,
            child: children[index],
          ),
        ),
    ],
  );
}

class _AnimatedBranch extends StatefulWidget {
  const _AnimatedBranch({required this.active, required this.child});

  final bool active;
  final Widget child;

  @override
  State<_AnimatedBranch> createState() => _AnimatedBranchState();
}

class _AnimatedBranchState extends State<_AnimatedBranch> {
  bool _isTransitioning = false;

  @override
  void didUpdateWidget(covariant _AnimatedBranch oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active != widget.active) _isTransitioning = true;
  }

  void _onTransitionEnd() {
    if (_isTransitioning && mounted) {
      setState(() => _isTransitioning = false);
    }
  }

  @override
  Widget build(BuildContext context) => Offstage(
    offstage: !widget.active && !_isTransitioning,
    child: TickerMode(
      enabled: widget.active || _isTransitioning,
      child: IgnorePointer(
        ignoring: !widget.active,
        child: ExcludeSemantics(
          excluding: !widget.active,
          child: AnimatedOpacity(
            opacity: widget.active ? 1 : 0,
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            onEnd: _onTransitionEnd,
            child: AnimatedSlide(
              offset: widget.active ? Offset.zero : const Offset(0, .025),
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              child: widget.child,
            ),
          ),
        ),
      ),
    ),
  );
}

class _MainTabShell extends StatelessWidget {
  const _MainTabShell({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: AppNavigationShellScope(child: navigationShell),
    bottomNavigationBar: AppBottomDock(
      selectedIndex: navigationShell.currentIndex,
      onSelected: (index) {
        navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        );
      },
    ),
  );
}

