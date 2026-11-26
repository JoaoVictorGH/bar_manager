import 'package:flutter/material.dart';
import 'package:bar_manager/core/design/design_system.dart';

class CurvedCategoryOption {
  const CurvedCategoryOption({
    required this.value,
    required this.label,
    required this.icon,
  });

  final int? value;
  final String label;
  final IconData icon;
}

class CurvedCategorySelector extends StatelessWidget {
  const CurvedCategorySelector({
    super.key,
    required this.options,
    required this.selectedValue,
    required this.onSelected,
  });

  final List<CurvedCategoryOption> options;
  final int? selectedValue;
  final ValueChanged<int?> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final offsets = [12.0, 4.0, 0.0, 4.0];

    return SizedBox(
      height: 112,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var index = 0; index < options.length; index++)
              _buildOption(
                context,
                options[index],
                index,
                offsets[index % offsets.length],
                theme,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildOption(
    BuildContext context,
    CurvedCategoryOption option,
    int index,
    double verticalOffset,
    ThemeData theme,
  ) {
    final selected = selectedValue == option.value;
    final color =
        selected
            ? AppColors.primary
            : theme.colorScheme.onSurface.withValues(alpha: .72);

    return Transform.translate(
      offset: Offset(0, verticalOffset),
      child: SizedBox(
        width: 76,
        child: Semantics(
          button: true,
          selected: selected,
          label: option.label,
          child: InkWell(
            key: ValueKey('category-${option.value ?? 'all'}'),
            borderRadius: AppSpacing.borderRadiusXl,
            onTap: () => onSelected(option.value),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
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
                              : theme.colorScheme.surfaceContainerHighest,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color:
                            selected
                                ? AppColors.primaryLight
                                : context.themeBorderSubtle,
                        width: selected ? 2 : 1,
                      ),
                      boxShadow:
                          selected
                              ? [
                                BoxShadow(
                                  color: AppColors.primary.withValues(
                                    alpha: .2,
                                  ),
                                  blurRadius: 12,
                                  offset: const Offset(0, 3),
                                ),
                              ]
                              : null,
                    ),
                    child: Icon(
                      option.icon,
                      color: selected ? AppColors.textOnPrimary : color,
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
      ),
    );
  }
}

