import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:bar_manager/core/design/design_system.dart';

class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.title,
    required this.body,
    this.actions,
    this.floatingActionButton,
    this.showAppBar = true,
    this.bottomNavigationBar,
    this.bottomPanel,
    this.automaticallyImplyLeading = true,
    this.appBar,
    this.moduleColor,
    this.leading,
    this.titleWidget,
    this.enableZoom = false,
  });

  final String title;
  final Widget body;
  final List<Widget>? actions;
  final Widget? floatingActionButton;
  final bool showAppBar;
  final Widget? bottomNavigationBar;
  final Widget? bottomPanel;
  final bool automaticallyImplyLeading;
  final PreferredSizeWidget? appBar;
  final Color? moduleColor;
  final Widget? leading;
  final Widget? titleWidget;
  final bool enableZoom;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tabShellHosted = AppNavigationShellScope.isHosted(context);
    Widget content = ColoredBox(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: SafeArea(top: false, child: body),
    );
    if (enableZoom) {
      content = InteractiveViewer(
        minScale: 0.5,
        maxScale: 2,
        boundaryMargin: const EdgeInsets.all(double.infinity),
        child: content,
      );
    }

    String location;
    try {
      location = GoRouterState.of(context).uri.path;
    } on GoError {
      // Component tests and embedded pages may render AppShell without a
      // GoRouter ancestor.
      location = '/mais';
    }
    final navIndex = switch (location) {
      '/' => 0,
      '/pedidos' => 1,
      '/cardapio' => 2,
      '/caixa' || '/encerrar-dia' => 3,
      _ => 4,
    };

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
        systemNavigationBarColor:
            isDark ? AppColors.surface : AppColors.cardLight,
        systemNavigationBarIconBrightness:
            isDark ? Brightness.light : Brightness.dark,
      ),
      child: Scaffold(
        appBar:
            appBar ??
            (showAppBar
                ? AppBar(
                  title: titleWidget ?? Text(title),
                  actions: actions,
                  leading: leading,
                  automaticallyImplyLeading: automaticallyImplyLeading,
                  surfaceTintColor: Colors.transparent,
                  backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                  scrolledUnderElevation: 0,
                )
                : null),
        floatingActionButton: floatingActionButton,
        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
        bottomNavigationBar:
            bottomNavigationBar ??
            (tabShellHosted
                ? bottomPanel
                : bottomPanel == null
                ? _navigationBar(context, navIndex)
                : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [bottomPanel!, _navigationBar(context, navIndex)],
                )),
        extendBodyBehindAppBar: false,
        body: content,
      ),
    );
  }

  Widget _navigationBar(BuildContext context, int index) {
    return AppBottomDock(
      selectedIndex: index,
      onSelected: (selected) => _navigateTo(context, selected),
    );
  }

  void _navigateTo(BuildContext context, int selected) {
    const routes = ['/', '/pedidos', '/cardapio', '/caixa', '/mais'];
    final target = routes[selected];
    final router = GoRouter.of(context);
    Navigator.of(
      context,
      rootNavigator: true,
    ).popUntil((route) => route.isFirst);
    router.go(target);
  }
}

class AppNavigationShellScope extends InheritedWidget {
  const AppNavigationShellScope({required super.child, super.key});

  static bool isHosted(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppNavigationShellScope>() != null;

  @override
  bool updateShouldNotify(AppNavigationShellScope oldWidget) => false;
}

class AppBottomDock extends StatelessWidget {
  const AppBottomDock({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SafeArea(
      top: false,
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Container(
            margin: const EdgeInsets.fromLTRB(12, 0, 12, 10),
            decoration: BoxDecoration(
              color: (isDark ? AppColors.surface : AppColors.cardLight)
                  .withValues(alpha: .94),
              borderRadius: BorderRadius.circular(36),
              border: Border.all(
                color: isDark ? AppColors.border : AppColors.borderLight,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? .32 : .1),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(36),
              child: Material(
                key: const ValueKey('app-bottom-dock-material'),
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(36),
                clipBehavior: Clip.antiAlias,
                child: Row(
                  children: [
                    _DockDestination(
                      label: 'InÃ­cio',
                      icon: Icons.dashboard_outlined,
                      selectedIcon: Icons.dashboard_rounded,
                      selected: selectedIndex == 0,
                      onTap: () => onSelected(0),
                    ),
                    _DockDestination(
                      label: 'Pedidos',
                      icon: Icons.receipt_long_outlined,
                      selectedIcon: Icons.receipt_long_rounded,
                      selected: selectedIndex == 1,
                      onTap: () => onSelected(1),
                    ),
                    _DockDestination(
                      label: 'CardÃ¡pio',
                      icon: Icons.restaurant_menu_outlined,
                      selectedIcon: Icons.restaurant_menu_rounded,
                      selected: selectedIndex == 2,
                      onTap: () => onSelected(2),
                    ),
                    _DockDestination(
                      label: 'Caixa',
                      icon: Icons.point_of_sale_outlined,
                      selectedIcon: Icons.point_of_sale_rounded,
                      selected: selectedIndex == 3,
                      onTap: () => onSelected(3),
                    ),
                    _DockDestination(
                      label: 'Mais',
                      icon: Icons.grid_view_outlined,
                      selectedIcon: Icons.grid_view_rounded,
                      selected: selectedIndex == 4,
                      onTap: () => onSelected(4),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DockDestination extends StatelessWidget {
  const _DockDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Tooltip(
        message: label,
        waitDuration: const Duration(milliseconds: 600),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.full),
          hoverColor: AppColors.surfaceSecondary.withValues(alpha: .55),
          child: SizedBox(
            height: 64,
            child: Center(
              child: AnimatedContainer(
                duration: AppAnimation.fast,
                curve: Curves.easeOutCubic,
                width: selected ? 48 : 44,
                height: selected ? 48 : 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected ? AppColors.primary : Colors.transparent,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color:
                        selected
                            ? AppColors.primary
                            : AppColors.border.withValues(alpha: .85),
                  ),
                ),
                child: Icon(
                  selected ? selectedIcon : icon,
                  color:
                      selected
                          ? AppColors.textOnPrimary
                          : context.themeTextSecondary,
                  size: 22,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

