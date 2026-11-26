import 'package:flutter/material.dart';
import 'package:bar_manager/core/design/design_system.dart';

class SectionTitle extends StatelessWidget {
  final String title;
  final IconData? icon;
  final Color? color;
  final String? seeAllLabel;
  final VoidCallback? onSeeAll;
  final bool showDivider;

  const SectionTitle({
    super.key,
    required this.title,
    this.icon,
    this.color,
    this.seeAllLabel,
    this.onSeeAll,
    this.showDivider = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (icon != null) ...[
              Container(
                width: AppSpacing.iconXl,
                height: AppSpacing.iconXl,
                decoration: BoxDecoration(
                  color: (color ?? AppColors.primary).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadius.smallWidget),
                ),
                child: Icon(
                  icon,
                  size: AppSpacing.iconSm,
                  color: color ?? AppColors.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
            ],
            Expanded(child: Text(title, style: context.typography.titleLarge)),
            if (seeAllLabel != null && onSeeAll != null)
              GestureDetector(
                onTap: onSeeAll,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  child: Text(
                    seeAllLabel!,
                    style: AppTypography.labelMedium.copyWith(
                      color: color ?? AppColors.primary,
                    ),
                  ),
                ),
              ),
          ],
        ),
        if (showDivider) ...[
          const SizedBox(height: AppSpacing.sm),
          Divider(
            height: 1,
            color: context.themeDivider.withValues(alpha: 0.3),
          ),
        ],
      ],
    );
  }
}

