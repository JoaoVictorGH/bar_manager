import 'package:flutter/material.dart';
import 'package:bar_manager/core/design/design_system.dart';

class HeroHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final LinearGradient gradient;
  final List<Widget>? stats;
  final Widget? backgroundIcon;

  const HeroHeader({
    super.key,
    required this.title,
    this.subtitle,
    required this.icon,
    required this.gradient,
    this.stats,
    this.backgroundIcon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        borderRadius: AppRadius.cardBorder,
        color: context.themeCard,
        border: Border.all(color: gradient.colors.first.withValues(alpha: .3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: AppSpacing.iconXxl,
                height: AppSpacing.iconXxl,
                decoration: BoxDecoration(
                  color: gradient.colors.first.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadius.smallWidget),
                ),
                child: Icon(
                  icon,
                  size: AppSpacing.iconLg,
                  color: gradient.colors.first,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTypography.headlineSmall.copyWith(
                        color: context.themeTextPrimary,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: AppTypography.auxiliary.copyWith(
                          color: context.themeTextSecondary,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (stats != null) ...[
            const SizedBox(height: AppSpacing.lg),
            Divider(height: 1, color: context.themeBorderSubtle),
            const SizedBox(height: AppSpacing.md),
            Row(
              children:
                  stats!.asMap().entries.map((entry) {
                    return Expanded(child: entry.value);
                  }).toList(),
            ),
          ],
        ],
      ),
    );
  }
}

class HeroStat extends StatelessWidget {
  final String label;
  final String value;

  const HeroStat({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: AppTypography.cardTitle.copyWith(
            color: context.themeTextPrimary,
          ),
        ),
        Text(
          label,
          style: AppTypography.caption.copyWith(
            color: context.themeTextSecondary,
          ),
        ),
      ],
    );
  }
}

