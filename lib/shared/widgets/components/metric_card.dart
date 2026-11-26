import 'package:flutter/material.dart';
import 'package:bar_manager/core/design/design_system.dart';

class MetricCard extends StatefulWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final String? comparison;
  final bool? isComparisonPositive;
  final Widget? sparkline;
  final VoidCallback? onTap;
  final bool compact;

  const MetricCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    this.comparison,
    this.isComparisonPositive,
    this.sparkline,
    this.onTap,
    this.compact = false,
  });

  @override
  State<MetricCard> createState() => _MetricCardState();
}

class _MetricCardState extends State<MetricCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _isPressed ? 0.99 : 1.0,
      duration: AppAnimation.click,
      curve: AppAnimation.easeOutQuart,
      child: GestureDetector(
        onTapDown:
            widget.onTap != null
                ? (_) => setState(() => _isPressed = true)
                : null,
        onTapUp:
            widget.onTap != null
                ? (_) => setState(() => _isPressed = false)
                : null,
        onTapCancel: () => setState(() => _isPressed = false),
        onTap: widget.onTap,
        child: Container(
          padding:
              widget.compact
                  ? AppSpacing.cardPaddingSm
                  : AppSpacing.cardPadding,
          decoration: BoxDecoration(
            borderRadius: AppRadius.cardBorder,
            color: context.themeCard,
            border: Border.all(
              color: widget.color.withValues(alpha: 0.2),
              width: 1,
            ),
            boxShadow: AppShadows.cardNormal,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: widget.compact ? 32 : 40,
                    height: widget.compact ? 32 : 40,
                    decoration: BoxDecoration(
                      color: widget.color.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(
                        AppRadius.smallWidget,
                      ),
                    ),
                    child: Icon(
                      widget.icon,
                      size: widget.compact ? 16 : 20,
                      color: widget.color,
                    ),
                  ),
                  const Spacer(),
                  if (widget.comparison != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs,
                        vertical: AppSpacing.xxs,
                      ),
                      decoration: BoxDecoration(
                        color:
                            (widget.isComparisonPositive ?? true)
                                ? AppColors.success.withValues(alpha: 0.15)
                                : AppColors.error.withValues(alpha: 0.15),
                        borderRadius: AppRadius.badgeBorder,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            (widget.isComparisonPositive ?? true)
                                ? Icons.trending_up_rounded
                                : Icons.trending_down_rounded,
                            size: 12,
                            color:
                                (widget.isComparisonPositive ?? true)
                                    ? AppColors.success
                                    : AppColors.error,
                          ),
                          Text(
                            widget.comparison!,
                            style: AppTypography.labelSmall.copyWith(
                              fontWeight: FontWeight.w700,
                              color:
                                  (widget.isComparisonPositive ?? true)
                                      ? AppColors.success
                                      : AppColors.error,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              SizedBox(height: widget.compact ? AppSpacing.sm : AppSpacing.md),
              Text(
                widget.value,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style:
                    widget.compact
                        ? context.typography.statSmall
                        : context.typography.statMedium,
              ),
              SizedBox(height: AppSpacing.xxs),
              Text(
                widget.title,
                style: context.typography.auxiliary,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (widget.sparkline != null) ...[
                const SizedBox(height: AppSpacing.sm),
                SizedBox(height: 24, child: widget.sparkline!),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

