import 'package:flutter/material.dart';
import 'package:bar_manager/core/design/design_system.dart';

class TimelineItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final String? time;
  final Color color;
  final bool isLast;

  const TimelineItem({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.time,
    required this.color,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 32,
            child: Column(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 14, color: color),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 1,
                      color: context.themeDivider.withValues(alpha: 0.3),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.bodyMedium.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (subtitle != null)
                    Padding(
                      padding: EdgeInsets.only(top: AppSpacing.xxs),
                      child: Text(subtitle!, style: AppTypography.auxiliary),
                    ),
                ],
              ),
            ),
          ),
          if (time != null)
            Padding(
              padding: const EdgeInsets.only(left: AppSpacing.sm),
              child: Text(time!, style: AppTypography.caption),
            ),
        ],
      ),
    );
  }
}

