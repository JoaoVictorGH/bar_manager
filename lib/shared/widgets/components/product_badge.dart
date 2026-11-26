import 'package:flutter/material.dart';
import 'package:bar_manager/core/design/design_system.dart';

class ProductBadge extends StatelessWidget {
  final String label;
  final bool isEc;

  const ProductBadge({super.key, required this.label, required this.isEc});

  @override
  Widget build(BuildContext context) {
    final color = isEc ? AppColors.moduleProdutos : AppColors.moduleCardapio;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: AppRadius.badgeBorder,
      ),
      child: Text(
        label,
        style: AppTypography.labelSmall.copyWith(
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

