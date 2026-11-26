import 'package:flutter/material.dart';
import 'package:bar_manager/core/design/design_system.dart';

class PremiumProgressBar extends StatelessWidget {
  final double value;
  final double max;
  final double height;
  final bool animated;

  const PremiumProgressBar({
    super.key,
    required this.value,
    this.max = 100,
    this.height = 8,
    this.animated = true,
  });

  @override
  Widget build(BuildContext context) {
    final fraction = (value / max).clamp(0.0, 1.0);
    final color =
        fraction < 0.3
            ? AppColors.error
            : fraction < 0.6
            ? AppColors.warning
            : AppColors.success;

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.full),
      child: Container(
        height: height,
        width: double.infinity,
        color: context.themeSurfaceTertiary,
        child:
            animated
                ? TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: fraction),
                  duration: AppAnimation.medium,
                  curve: AppAnimation.easeOutQuart,
                  builder:
                      (_, v, __) => FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: v,
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(AppRadius.full),
                            gradient: LinearGradient(
                              colors: [color, color.withValues(alpha: 0.8)],
                            ),
                          ),
                        ),
                      ),
                )
                : FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: fraction,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppRadius.full),
                      gradient: LinearGradient(
                        colors: [color, color.withValues(alpha: 0.8)],
                      ),
                    ),
                  ),
                ),
      ),
    );
  }
}

