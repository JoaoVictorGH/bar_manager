import 'package:flutter/material.dart';
import 'package:bar_manager/core/design/design_system.dart';

class ProgressIndicatorCard extends StatelessWidget {
  final String label;
  final String? value;
  final double progress;
  final Color? color;
  final double height;

  const ProgressIndicatorCard({
    super.key,
    required this.label,
    this.value,
    required this.progress,
    this.color,
    this.height = 8,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.primary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: AppTypography.auxiliary)),
            if (value != null) Text(value!, style: AppTypography.captionBold),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.full),
          child: Container(
            height: height,
            color: context.themeSurfaceTertiary,
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: progress.clamp(0.0, 1.0),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  gradient: LinearGradient(
                    colors: [
                      progress < 0.3
                          ? AppColors.error
                          : progress < 0.6
                          ? AppColors.warning
                          : c,
                      c,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

