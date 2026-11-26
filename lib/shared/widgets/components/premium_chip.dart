import 'package:flutter/material.dart';
import 'package:bar_manager/core/design/design_system.dart';

class PremiumChip extends StatefulWidget {
  final String label;
  final IconData? icon;
  final bool isSelected;
  final Color? selectedColor;
  final Color? unselectedColor;
  final VoidCallback? onTap;
  final bool isSmall;

  const PremiumChip({
    super.key,
    required this.label,
    this.icon,
    required this.isSelected,
    this.selectedColor,
    this.unselectedColor,
    this.onTap,
    this.isSmall = false,
  });

  @override
  State<PremiumChip> createState() => _PremiumChipState();
}

class _PremiumChipState extends State<PremiumChip> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final color =
        widget.isSelected
            ? (widget.selectedColor ?? AppColors.primary)
            : (widget.unselectedColor ?? context.themeSurfaceTertiary);

    return AnimatedScale(
      scale: _isHovered ? 1.03 : 1.0,
      duration: AppAnimation.hover,
      curve: AppAnimation.easeOutQuart,
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: AppAnimation.medium,
            curve: AppAnimation.easeOutQuart,
            padding: EdgeInsets.symmetric(
              horizontal: widget.isSmall ? AppSpacing.md : AppSpacing.lg,
              vertical: widget.isSmall ? AppSpacing.xs : AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              borderRadius: AppRadius.chipBorder,
              gradient:
                  widget.isSelected
                      ? LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [color, color.withValues(alpha: 0.85)],
                      )
                      : null,
              color: widget.isSelected ? null : color,
              border: Border.all(
                color:
                    widget.isSelected
                        ? Colors.transparent
                        : context.themeBorderSubtle,
                width: 0.5,
              ),
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.sizeOf(context).width - 32,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.icon != null) ...[
                    Icon(
                      widget.icon,
                      size: widget.isSmall ? 14 : 16,
                      color:
                          widget.isSelected
                              ? AppColors.textOnPrimary
                              : context.themeTextSecondary,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                  ],
                  Flexible(
                    child: Text(
                      widget.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: (widget.isSmall
                              ? AppTypography.captionBold
                              : AppTypography.auxiliary)
                          .copyWith(
                            fontWeight:
                                widget.isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                            color:
                                widget.isSelected
                                    ? AppColors.textOnPrimary
                                    : context.themeTextSecondary,
                          ),
                    ),
                  ),
                  if (widget.isSelected) ...[
                    const SizedBox(width: AppSpacing.xs),
                    Icon(
                      Icons.close_rounded,
                      size: 14,
                      color: AppColors.textOnPrimary,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

