import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bar_manager/core/design/design_system.dart';
import 'package:bar_manager/features/cardapio/presentation/controllers/cardapio_controller.dart';
import 'package:bar_manager/features/estoque/presentation/controllers/estoque_controller.dart';
import 'package:bar_manager/features/produtos/presentation/controllers/categoria_controller.dart';
import 'package:bar_manager/features/produtos/presentation/controllers/produto_controller.dart';
import 'package:bar_manager/shared/services/user_error_message.dart';
import 'package:bar_manager/shared/widgets/components/components.dart';
import 'package:intl/intl.dart';

class TodayMenuProductCarousel extends ConsumerWidget {
  const TodayMenuProductCarousel({
    super.key,
    required this.cardapioId,
    required this.searchQuery,
    required this.selectedCategoryId,
    required this.onSearchChanged,
    required this.onCategorySelected,
    required this.onOpenMenu,
  });

  final int cardapioId;
  final String searchQuery;
  final int? selectedCategoryId;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<int?> onCategorySelected;
  final VoidCallback onOpenMenu;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final menuItems = ref.watch(cardapioItensProvider(cardapioId));
    final products = ref.watch(produtosListProvider);
    final categories = ref.watch(categoriasListProvider);
    final stock = ref.watch(estoquesProvider);

    final failure =
        menuItems.error ?? products.error ?? categories.error ?? stock.error;
    if (failure != null) {
      return EmptyState(
        icon: Icons.error_outline_rounded,
        title: 'NÃ£o foi possÃ­vel carregar os produtos',
        message: userErrorMessage(failure),
      );
    }

    if (!menuItems.hasValue ||
        !products.hasValue ||
        !categories.hasValue ||
        !stock.hasValue) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: SkeletonCard(height: 236, hasIcon: false, hasLines: true),
      );
    }

    final items = menuItems.requireValue;
    final productMap = {
      for (final product in products.requireValue) product.id: product,
    };
    final categoryMap = {
      for (final category in categories.requireValue) category.id: category,
    };
    final stockMap = {
      for (final balance in stock.requireValue)
        balance.produtoId: balance.quantidadeAtual.toInt(),
    };
    final availableItems =
        items.where((item) => productMap.containsKey(item.produtoId)).where((
            item,
          ) {
            final product = productMap[item.produtoId]!;
            if (selectedCategoryId != null &&
                product.categoriaId != selectedCategoryId) {
              return false;
            }
            final category = categoryMap[product.categoriaId]?.nome ?? '';
            final query = searchQuery.trim().toLowerCase();
            return query.isEmpty ||
                product.nome.toLowerCase().contains(query) ||
                category.toLowerCase().contains(query);
          }).toList()
          ..sort(
            (a, b) => productMap[a.produtoId]!.nome.toLowerCase().compareTo(
              productMap[b.produtoId]!.nome.toLowerCase(),
            ),
          );
    final categoryIds =
        items
            .map((item) => productMap[item.produtoId]?.categoriaId)
            .whereType<int>()
            .toSet()
            .toList()
          ..sort(
            (a, b) => (categoryMap[a]?.nome ?? '').compareTo(
              categoryMap[b]?.nome ?? '',
            ),
          );
    final options = [
      const CurvedCategoryOption(
        value: null,
        label: 'Todas',
        icon: Icons.grid_view_rounded,
      ),
      for (final id in categoryIds)
        CurvedCategoryOption(
          value: id,
          label: categoryMap[id]?.nome ?? 'Categoria',
          icon: _categoryIcon(categoryMap[id]?.nome ?? ''),
        ),
    ];

    if (items.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PremiumSearchField(
            hintText: 'Buscar no cardÃ¡pio...',
            onChanged: onSearchChanged,
          ),
          const SizedBox(height: AppSpacing.lg),
          EmptyState(
            icon: Icons.restaurant_menu_rounded,
            title: 'CardÃ¡pio sem produtos',
            message: 'Adicione produtos para montar a vitrine de hoje.',
            actionLabel: 'Gerenciar cardÃ¡pio',
            actionIcon: Icons.edit_outlined,
            onAction: onOpenMenu,
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PremiumSearchField(
          hintText: 'Buscar no cardÃ¡pio...',
          onChanged: onSearchChanged,
        ),
        const SizedBox(height: AppSpacing.sm),
        CategoryArcCarousel(
          options: options,
          selectedValue: selectedCategoryId,
          onSelected: onCategorySelected,
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: Text(
                'Produtos no cardÃ¡pio',
                style: AppTypography.titleMedium.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Text(
              '${availableItems.length}',
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        if (availableItems.isEmpty)
          const EmptyState(
            icon: Icons.search_off_rounded,
            title: 'Nenhum produto encontrado',
            message: 'Altere a busca ou a categoria selecionada.',
          )
        else
          SizedBox(
            height: 250,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: availableItems.length,
              separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.md),
              itemBuilder: (context, index) {
                final item = availableItems[index];
                final product = productMap[item.produtoId]!;
                final category =
                    categoryMap[product.categoriaId]?.nome ?? 'Sem categoria';
                final balance = stockMap[product.id] ?? 0;
                return _MenuProductCard(
                  key: ValueKey('menu-product-card-${product.id}'),
                  name: product.nome,
                  category: category,
                  price: product.preco,
                  available: item.quantidadeDisponivel.toInt(),
                  stock: balance,
                  active: product.ativo,
                  onTap: onOpenMenu,
                );
              },
            ),
          ),
      ],
    );
  }
}

class _MenuProductCard extends StatelessWidget {
  const _MenuProductCard({
    super.key,
    required this.name,
    required this.category,
    required this.price,
    required this.available,
    required this.stock,
    required this.active,
    required this.onTap,
  });

  final String name;
  final String category;
  final double price;
  final int available;
  final int stock;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final soldOut = !active || available <= 0 || stock <= 0;
    final currency = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');

    return SizedBox(
      width: 176,
      child: Semantics(
        button: true,
        label: 'Abrir cardÃ¡pio para editar $name',
        child: InkWell(
          onTap: onTap,
          borderRadius: AppSpacing.borderRadiusLg,
          child: Container(
            decoration: BoxDecoration(
              color: context.themeCard,
              borderRadius: AppSpacing.borderRadiusLg,
              border: Border.all(color: context.themeBorderSubtle),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 5,
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.primary.withValues(alpha: .18),
                          AppColors.surfaceSecondary,
                        ],
                      ),
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Icon(
                          _categoryIcon(category),
                          size: 48,
                          color: AppColors.primary,
                        ),
                        Positioned(
                          top: AppSpacing.sm,
                          right: AppSpacing.sm,
                          child: Container(
                            constraints: const BoxConstraints(minHeight: 28),
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm,
                              vertical: AppSpacing.xs,
                            ),
                            decoration: BoxDecoration(
                              color:
                                  soldOut
                                      ? AppColors.error.withValues(alpha: .15)
                                      : AppColors.background.withValues(
                                        alpha: .82,
                                      ),
                              borderRadius: AppSpacing.borderRadiusFull,
                            ),
                            child: Text(
                              soldOut ? 'IndisponÃ­vel' : '$available un.',
                              style: AppTypography.caption.copyWith(
                                color:
                                    soldOut
                                        ? AppColors.error
                                        : AppColors.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  flex: 6,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          category,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.caption.copyWith(
                            color: context.themeTextSecondary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Expanded(
                          child: Text(
                            name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.labelLarge.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Text(
                          currency.format(price),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.titleSmall.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

IconData _categoryIcon(String name) {
  final normalized = name.toLowerCase();
  if (normalized.contains('bebid') || normalized.contains('drink')) {
    return Icons.local_bar_rounded;
  }
  if (normalized.contains('espet') || normalized.contains('churras')) {
    return Icons.outdoor_grill_rounded;
  }
  if (normalized.contains('petisc') || normalized.contains('porÃ§')) {
    return Icons.tapas_rounded;
  }
  if (normalized.contains('sobrem') || normalized.contains('doce')) {
    return Icons.cake_rounded;
  }
  if (normalized.contains('lanche') || normalized.contains('hamb')) {
    return Icons.lunch_dining_rounded;
  }
  return Icons.restaurant_menu_rounded;
}

