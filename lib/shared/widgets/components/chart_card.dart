import 'package:flutter/material.dart';
import 'package:bar_manager/core/design/design_system.dart';
import 'package:bar_manager/shared/widgets/components/components.dart';

class ChartCard extends StatelessWidget {
  final String title;
  final IconData? icon;
  final Color? color;
  final Widget chart;
  final double height;

  const ChartCard({
    super.key,
    required this.title,
    this.icon,
    this.color,
    required this.chart,
    this.height = 200,
  });

  @override
  Widget build(BuildContext context) {
    return PremiumCard(
      child: Column(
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
              Expanded(
                child: Text(
                  title,
                  style: AppTypography.cardTitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          SizedBox(height: height, child: chart),
        ],
      ),
    );
  }
}

