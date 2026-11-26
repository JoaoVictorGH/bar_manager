import 'package:flutter/material.dart';
import 'package:bar_manager/core/design/design_system.dart';
import 'package:bar_manager/shared/widgets/components/curved_category_selector.dart';

class CategoryArcCarousel extends StatefulWidget {
  const CategoryArcCarousel({
    super.key,
    required this.options,
    required this.selectedValue,
    required this.onSelected,
  });

  final List<CurvedCategoryOption> options;
  final int? selectedValue;
  final ValueChanged<int?> onSelected;

  @override
  State<CategoryArcCarousel> createState() => _CategoryArcCarouselState();
}

class _CategoryArcCarouselState extends State<CategoryArcCarousel> {
  static const int _itemsPerPage = 4;
  late final PageController _pageController;
  int _currentPage = 0;

  int get _pageCount =>
      widget.options.isEmpty
          ? 1
          : (widget.options.length + _itemsPerPage - 1) ~/ _itemsPerPage;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void didUpdateWidget(covariant CategoryArcCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.options.length != widget.options.length ||
        oldWidget.selectedValue != widget.selectedValue) {
      final selectedIndex = widget.options.indexWhere(
        (option) => option.value == widget.selectedValue,
      );
      final page =
          selectedIndex >= 0
              ? selectedIndex ~/ _itemsPerPage
              : _currentPage.clamp(0, _pageCount - 1).toInt();
      if (page != _currentPage) {
        _currentPage = page;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _pageController.hasClients) {
            _pageController.animateToPage(
              page,
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
            );
          }
        });
      }
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              tooltip: 'Categorias anteriores',
              onPressed:
                  _currentPage > 0
                      ? () => _pageController.previousPage(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                      )
                      : null,
              icon: const Icon(Icons.chevron_left_rounded),
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            ),
            for (var page = 0; page < _pageCount; page++)
              AnimatedContainer(
                key: ValueKey('category-page-indicator-$page'),
                duration: const Duration(milliseconds: 160),
                width: page == _currentPage ? 14 : 5,
                height: 5,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  color:
                      page == _currentPage
                          ? AppColors.primary
                          : context.themeBorderSubtle,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
              ),
            IconButton(
              tooltip: 'PrÃ³ximas categorias',
              onPressed:
                  _currentPage < _pageCount - 1
                      ? () => _pageController.nextPage(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                      )
                      : null,
              icon: const Icon(Icons.chevron_right_rounded),
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            ),
          ],
        ),
        SizedBox(
          height: 100,
          child: PageView.builder(
            controller: _pageController,
            itemCount: _pageCount,
            onPageChanged: (page) => setState(() => _currentPage = page),
            itemBuilder: (context, page) {
              final start = page * _itemsPerPage;
              final end =
                  start + _itemsPerPage < widget.options.length
                      ? start + _itemsPerPage
                      : widget.options.length;
              final pageOptions = widget.options.sublist(start, end);

              return Row(
                children: [
                  for (var index = 0; index < _itemsPerPage; index++)
                    Expanded(
                      child:
                          index < pageOptions.length
                              ? _buildOption(context, pageOptions[index], index)
                              : const SizedBox.shrink(),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildOption(
    BuildContext context,
    CurvedCategoryOption option,
    int index,
  ) {
    final selected = option.value == widget.selectedValue;
    final verticalOffset = switch (index) {
      0 || 3 => 10.0,
      _ => 0.0,
    };

    return Transform.translate(
      offset: Offset(0, verticalOffset),
      child: Semantics(
        button: true,
        selected: selected,
        label: option.label,
        child: InkWell(
          key: ValueKey('home-category-${option.value ?? 'all'}'),
          borderRadius: AppSpacing.borderRadiusXl,
          onTap: () => widget.onSelected(option.value),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color:
                        selected
                            ? AppColors.primary
                            : AppColors.surfaceSecondary,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color:
                          selected
                              ? AppColors.primaryLight
                              : context.themeBorderSubtle,
                    ),
                    boxShadow:
                        selected
                            ? [
                              BoxShadow(
                                color: AppColors.primary.withValues(alpha: .2),
                                blurRadius: 12,
                                offset: const Offset(0, 3),
                              ),
                            ]
                            : null,
                  ),
                  child: Icon(
                    option.icon,
                    color:
                        selected
                            ? AppColors.textOnPrimary
                            : context.themeTextSecondary,
                    size: 23,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  option.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: AppTypography.caption.copyWith(
                    color:
                        selected
                            ? AppColors.primary
                            : context.themeTextSecondary,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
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

