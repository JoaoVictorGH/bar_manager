import 'package:flutter/material.dart';
import 'package:bar_manager/core/design/design_system.dart';

class HeroCard extends StatefulWidget {
  final String title;
  final String value;
  final IconData icon;
  final LinearGradient gradient;
  final String? badge;
  final bool? isBadgePositive;
  final Widget? sparkline;
  final VoidCallback? onTap;
  final List<Widget>? children;

  const HeroCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.gradient,
    this.badge,
    this.isBadgePositive,
    this.sparkline,
    this.onTap,
    this.children,
  });

  @override
  State<HeroCard> createState() => _HeroCardState();
}

class _HeroCardState extends State<HeroCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final scale = _isPressed ? 0.99 : 1.0;
    return AnimatedScale(
      scale: scale,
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
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: AppRadius.cardBorder,
            color: AppColors.primaryDark,
            border: Border.all(
              color: AppColors.primaryLight.withValues(alpha: .35),
            ),
            boxShadow: AppShadows.cardNormal,
          ),
          child: Padding(
            padding: AppSpacing.cardPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      widget.icon,
                      size: AppSpacing.iconXxl,
                      color: AppColors.textOnPrimary,
                    ),
                    const Spacer(),
                    if (widget.badge != null) _buildBadge(),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(widget.value, style: AppTypography.heroValue),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  widget.title,
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.textOnPrimary.withValues(alpha: 0.8),
                  ),
                ),
                if (widget.sparkline != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  SizedBox(height: 30, child: widget.sparkline!),
                ],
                if (widget.children != null) ...widget.children!,
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBadge() {
    final positive = widget.isBadgePositive ?? true;
    final color = positive ? AppColors.success : AppColors.error;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: .18),
        borderRadius: AppRadius.badgeBorder,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            positive ? Icons.trending_up_rounded : Icons.trending_down_rounded,
            size: 14,
            color: color,
          ),
          const SizedBox(width: 2),
          Text(
            widget.badge!,
            style: AppTypography.captionBold.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}

