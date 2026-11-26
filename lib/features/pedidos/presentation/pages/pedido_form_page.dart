import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/core/design/design_system.dart';
import 'package:bar_manager/core/design/responsive_layout.dart';
import 'package:bar_manager/features/cardapio/presentation/controllers/cardapio_controller.dart';
import 'package:bar_manager/features/estoque/presentation/controllers/estoque_controller.dart';
import 'package:bar_manager/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:bar_manager/features/pedidos/presentation/controllers/pedido_controller.dart';
import 'package:bar_manager/features/produtos/presentation/controllers/produto_controller.dart';
import 'package:bar_manager/features/produtos/presentation/controllers/categoria_controller.dart';
import 'package:bar_manager/shared/widgets/app_dialog.dart';
import 'package:bar_manager/shared/widgets/components/components.dart';
import 'package:bar_manager/shared/services/user_error_message.dart';
import 'package:bar_manager/core/utils/date_utils.dart';
import 'package:intl/intl.dart';

class PedidoFormPage extends ConsumerStatefulWidget {
  const PedidoFormPage({super.key});

  @override
  ConsumerState<PedidoFormPage> createState() => _PedidoFormPageState();
}

class _PedidoFormPageState extends ConsumerState<PedidoFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _mesaController = TextEditingController();
  final _obsController = TextEditingController();
  bool _isSaving = false;
  String _menuSearch = '';
  int? _selectedCategoryId;

  final Map<int, double> _selectedItems = {};
  final Map<int, int> _maxQtd = {};
  final Map<int, Categoria> _categoriasMap = {};

  @override
  void dispose() {
    _mesaController.dispose();
    _obsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cardapio = ref.watch(cardapioAtivoProvider).valueOrNull;
    final itens =
        cardapio != null
            ? ref.watch(cardapioItensProvider(cardapio.id)).valueOrNull ?? []
            : <ItensCardapioData>[];
    final produtos = ref.watch(produtosListProvider).valueOrNull ?? [];
    final estoques = ref.watch(estoquesProvider).valueOrNull ?? [];
    final categorias = ref.watch(categoriasListProvider).valueOrNull ?? [];
    final categoriasMap = {for (final c in categorias) c.id: c};
    final estoquePorProduto = {
      for (final e in estoques) e.produtoId: e.quantidadeAtual,
    };

    _maxQtd.clear();
    _categoriasMap
      ..clear()
      ..addAll(categoriasMap);
    final menuItems =
        itens
            .map((i) {
              final p =
                  produtos.where((pr) => pr.id == i.produtoId).firstOrNull;
              if (p == null || !p.ativo) return null;
              final maxQtd = [
                (estoquePorProduto[p.id] ?? 0).toInt(),
                i.quantidadeDisponivel.toInt(),
              ].reduce((a, b) => a < b ? a : b);
              _maxQtd[p.id] = maxQtd;
              return MenuItemDisplay(p, p.preco, maxQtd.toDouble());
            })
            .whereType<MenuItemDisplay>()
            .toList();
    final visibleMenuItems =
        menuItems.where((item) {
          if (_selectedCategoryId != null &&
              item.produto.categoriaId != _selectedCategoryId) {
            return false;
          }
          return _menuSearch.isEmpty ||
              item.produto.nome.toLowerCase().contains(_menuSearch);
        }).toList();
    final selectedUnits = _selectedItems.values.fold<double>(
      0,
      (a, b) => a + b,
    );
    final selectedTotal = _selectedItems.entries.fold<double>(0, (
      total,
      entry,
    ) {
      final item =
          menuItems.where((i) => i.produto.id == entry.key).firstOrNull;
      return total + ((item?.preco ?? 0) * entry.value);
    });
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Novo Pedido'),
        surfaceTintColor: Colors.transparent,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            context.responsivePadding,
            AppSpacing.md,
            context.responsivePadding,
            AppSpacing.xl,
          ),
          children: [
            SectionTitle(
              title: 'InformaÃ§Ãµes do Pedido',
              icon: Icons.receipt_rounded,
              color: AppColors.modulePedidos,
            ),
            const SizedBox(height: AppSpacing.sm),
            TextFormField(
              controller: _mesaController,
              style: TextStyle(color: context.themeTextPrimary),
              decoration: InputDecoration(
                labelText: 'Mesa (opcional)',
                prefixIcon: const Icon(Icons.table_restaurant_rounded),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.input),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.input),
                  borderSide: BorderSide(
                    color: context.themeBorder.withValues(alpha: 0.3),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.input),
                  borderSide: BorderSide(color: AppColors.primary),
                ),
                filled: true,
                fillColor: context.themeSurface,
              ),
              keyboardType: TextInputType.number,
              maxLength: 50,
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _obsController,
              style: TextStyle(color: context.themeTextPrimary),
              decoration: InputDecoration(
                labelText: 'ObservaÃ§Ãµes',
                prefixIcon: const Icon(Icons.note_rounded),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.input),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.input),
                  borderSide: BorderSide(
                    color: context.themeBorder.withValues(alpha: 0.3),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.input),
                  borderSide: BorderSide(color: AppColors.primary),
                ),
                filled: true,
                fillColor: context.themeSurface,
              ),
              maxLines: 3,
              maxLength: 500,
            ),
            const SizedBox(height: AppSpacing.lg),
            if (cardapio != null && menuItems.isNotEmpty) ...[
              SectionTitle(
                title: 'Itens do CardÃ¡pio',
                icon: Icons.restaurant_menu_rounded,
                color: AppColors.modulePedidos,
              ),
              const SizedBox(height: AppSpacing.sm),
              PremiumSearchField(
                hintText: 'Buscar no cardÃ¡pio...',
                onChanged:
                    (value) =>
                        setState(() => _menuSearch = value.toLowerCase()),
              ),
              const SizedBox(height: AppSpacing.sm),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    PremiumChip(
                      label: 'Todos',
                      isSelected: _selectedCategoryId == null,
                      selectedColor: AppColors.modulePedidos,
                      onTap: () => setState(() => _selectedCategoryId = null),
                      isSmall: true,
                    ),
                    for (final categoria in categorias) ...[
                      const SizedBox(width: AppSpacing.sm),
                      PremiumChip(
                        label: categoria.nome,
                        isSelected: _selectedCategoryId == categoria.id,
                        selectedColor: AppColors.modulePedidos,
                        onTap:
                            () => setState(
                              () => _selectedCategoryId = categoria.id,
                            ),
                        isSmall: true,
                      ),
                    ],
                  ],
                ),
              ),
              if (visibleMenuItems.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
                  child: Center(child: Text('Nenhum produto encontrado.')),
                )
              else
                ..._buildGroupedMenuItems(visibleMenuItems),
            ] else ...[
              SectionTitle(
                title: 'Itens do CardÃ¡pio',
                icon: Icons.restaurant_menu_rounded,
                color: AppColors.modulePedidos,
              ),
              const SizedBox(height: AppSpacing.sm),
              PremiumCard(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 20,
                      color: context.themeTextTertiary,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        'Nenhum cardÃ¡pio ativo hoje. Os itens podem ser adicionados depois.',
                        style: TextStyle(
                          fontSize: 13,
                          color: context.themeTextSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.xxl),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: context.themeCard,
            border: Border(top: BorderSide(color: context.themeBorderSubtle)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _summaryLine(
                'Subtotal Â· ${selectedUnits.toInt()} '
                '${selectedUnits == 1 ? 'item' : 'itens'}',
                selectedTotal,
              ),
              _summaryLine('Desconto', 0),
              _summaryLine('Total', selectedTotal, emphasized: true),
              const SizedBox(height: AppSpacing.sm),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton.icon(
                  onPressed: _isSaving || selectedUnits == 0 ? null : _save,
                  icon:
                      _isSaving
                          ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                          : const Icon(Icons.check_rounded),
                  label: Text(_isSaving ? 'Criando...' : 'Criar pedido'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _summaryLine(String label, double amount, {bool emphasized = false}) {
    final style =
        emphasized
            ? AppTypography.titleSmall.copyWith(
              color: AppColors.modulePedidos,
              fontWeight: FontWeight.w800,
            )
            : AppTypography.caption;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(
            NumberFormat.currency(
              locale: 'pt_BR',
              symbol: 'R\$',
            ).format(amount),
            style: style,
          ),
        ],
      ),
    );
  }

  List<Widget> _buildGroupedMenuItems(List<MenuItemDisplay> items) {
    final grouped = <int?, List<MenuItemDisplay>>{};
    for (final item in items) {
      final catId = item.produto.categoriaId;
      grouped.putIfAbsent(catId, () => []).add(item);
    }
    final sortedKeys =
        grouped.keys.toList()..sort((a, b) {
          final na = _categoriasMap[a]?.nome.toLowerCase() ?? '';
          final nb = _categoriasMap[b]?.nome.toLowerCase() ?? '';
          return na.compareTo(nb);
        });

    for (final catId in sortedKeys) {
      grouped[catId]!.sort(
        (a, b) => a.produto.nome.toLowerCase().compareTo(
          b.produto.nome.toLowerCase(),
        ),
      );
    }

    return [
      for (final catId in sortedKeys) ...[
        const SizedBox(height: AppSpacing.lg),
        // Category section card
        Container(
          decoration: BoxDecoration(
            color: AppColors.modulePedidos.withValues(alpha: 0.04),
            borderRadius: AppSpacing.borderRadiusMd,
            border: Border.all(
              color: AppColors.modulePedidos.withValues(alpha: 0.12),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Category header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm + 2,
                ),
                decoration: BoxDecoration(
                  color: AppColors.modulePedidos.withValues(alpha: 0.08),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                  ),
                  border: Border(
                    bottom: BorderSide(
                      color: AppColors.modulePedidos.withValues(alpha: 0.1),
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: AppColors.modulePedidos.withValues(alpha: 0.15),
                        borderRadius: AppSpacing.borderRadiusSm,
                      ),
                      child: Icon(
                        Icons.folder_rounded,
                        size: 16,
                        color: AppColors.modulePedidos,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        _categoriasMap[catId]?.nome ?? 'Sem categoria',
                        style: AppTypography.titleSmall.copyWith(
                          color: AppColors.modulePedidos,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.modulePedidos.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${grouped[catId]!.length} ${grouped[catId]!.length == 1 ? 'item' : 'itens'}',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppColors.modulePedidos,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Products
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.sm,
                  AppSpacing.sm,
                  AppSpacing.sm,
                  AppSpacing.sm,
                ),
                child: Column(
                  children: grouped[catId]!.map(_buildMenuItemCard).toList(),
                ),
              ),
            ],
          ),
        ),
      ],
    ];
  }

  Widget _buildMenuItemCard(MenuItemDisplay item) {
    final qtd = _selectedItems[item.produto.id] ?? 0;
    final maxQtd = _maxQtd[item.produto.id] ?? 1;
    final currencyFormat = NumberFormat.currency(
      locale: 'pt_BR',
      symbol: 'R\$',
    );
    final isSelected = qtd > 0;
    final esgotado = maxQtd <= 0;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Container(
        decoration: BoxDecoration(
          color:
              isSelected
                  ? AppColors.modulePedidos.withValues(alpha: 0.06)
                  : context.themeCard,
          borderRadius: AppSpacing.borderRadiusSm,
          border: Border.all(
            color:
                isSelected
                    ? AppColors.modulePedidos.withValues(alpha: 0.3)
                    : context.themeBorderSubtle,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm + 2,
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Stack(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color:
                              isSelected
                                  ? AppColors.modulePedidos.withValues(
                                    alpha: 0.2,
                                  )
                                  : context.themeSurfaceSecondary,
                          borderRadius: AppSpacing.borderRadiusSm,
                        ),
                        child: Icon(
                          isSelected
                              ? Icons.check_circle_rounded
                              : Icons.restaurant_rounded,
                          size: 22,
                          color:
                              isSelected
                                  ? AppColors.modulePedidos
                                  : context.themeTextTertiary,
                        ),
                      ),
                      if (isSelected)
                        Positioned(
                          top: -2,
                          right: -2,
                          child: Container(
                            width: 16,
                            height: 16,
                            decoration: const BoxDecoration(
                              color: AppColors.modulePedidos,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.check_rounded,
                              size: 10,
                              color: Colors.white,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      item.produto.nome,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                        color:
                            esgotado
                                ? context.themeTextTertiary
                                : isSelected
                                ? AppColors.modulePedidos
                                : context.themeTextPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          currencyFormat.format(item.preco),
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color:
                                isSelected
                                    ? AppColors.modulePedidos
                                    : context.themeTextSecondary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          esgotado ? 'Esgotado' : '$maxQtd disponÃ­veis',
                          style: AppTypography.caption.copyWith(
                            color:
                                esgotado || qtd >= maxQtd
                                    ? AppColors.error
                                    : context.themeTextTertiary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  QuantityStepperField(
                    value: qtd.toInt(),
                    min: 0,
                    max: maxQtd,
                    enabled: maxQtd > 0,
                    accentColor: AppColors.modulePedidos,
                    decreaseTooltip: 'Diminuir quantidade',
                    increaseTooltip: 'Aumentar quantidade',
                    onChanged: (quantity) {
                      setState(() {
                        if (quantity == 0) {
                          _selectedItems.remove(item.produto.id);
                        } else {
                          _selectedItems[item.produto.id] = quantity.toDouble();
                        }
                      });
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      final mesa =
          _mesaController.text.trim().isEmpty
              ? null
              : _mesaController.text.trim();
      final obs =
          _obsController.text.trim().isEmpty
              ? null
              : _obsController.text.trim();
      final now = AppDateUtils.nowStorage();
      final pedido = await ref
          .read(pedidoRepositoryProvider)
          .createPedidoComItens(
            mesa: mesa,
            dataAbertura: now,
            observacoes: obs,
            quantidadesPorProduto: _selectedItems,
          );

      if (mounted) {
        final cardapio = ref.read(cardapioAtivoProvider).valueOrNull;
        ref.invalidate(estoquesProvider);
        ref.invalidate(getPedidosProvider(null));
        ref.invalidate(dashboardControllerProvider);
        if (cardapio != null) {
          ref.invalidate(cardapioItensProvider(cardapio.id));
        }
        ref.invalidate(cardapioAtivoProvider);
      }

      if (mounted) {
        Navigator.of(context).pop(pedido.id);
      }
    } catch (e) {
      if (mounted) {
        ErrorDialog.show(context, message: userErrorMessage(e));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }
}

class MenuItemDisplay {
  final Produto produto;
  final double preco;
  final double quantidadeDisponivel;
  const MenuItemDisplay(this.produto, this.preco, this.quantidadeDisponivel);
}

