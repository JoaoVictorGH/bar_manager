import 'package:flutter/material.dart';
import 'package:bar_manager/core/design/design_system.dart';

enum PremiumButtonVariant { primary, secondary, danger, ghost }

class PremiumButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final PremiumButtonVariant variant;
  final bool isLoading;
  final bool isDisabled;
  final bool isSmall;
  final double? width;
  final Color? customColor;

  const PremiumButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.variant = PremiumButtonVariant.primary,
    this.isLoading = false,
    this.isDisabled = false,
    this.isSmall = false,
    this.width,
    this.customColor,
  });

  @override
  State<PremiumButton> createState() => _PremiumButtonState();
}

class _PremiumButtonState extends State<PremiumButton>
    with SingleTickerProviderStateMixin {
  bool _isPressed = false;
  bool _isHovered = false;

  bool get _enabled =>
      !widget.isLoading && !widget.isDisabled && widget.onPressed != null;

  @override
  Widget build(BuildContext context) {
    final height =
        widget.isSmall ? AppSpacing.buttonHeightSm : AppSpacing.buttonHeight;

    return AnimatedScale(
      scale: _isPressed ? 0.97 : (_isHovered ? 1.02 : 1.0),
      duration: AppAnimation.click,
      curve: AppAnimation.easeOutQuart,
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: GestureDetector(
          onTapDown: _enabled ? (_) => setState(() => _isPressed = true) : null,
          onTapUp: _enabled ? (_) => setState(() => _isPressed = false) : null,
          onTapCancel: () => setState(() => _isPressed = false),
          onTap: _enabled ? widget.onPressed : null,
          child: AnimatedContainer(
            duration: AppAnimation.fast,
            width: widget.width ?? (widget.isSmall ? null : double.infinity),
            height: height,
            padding: EdgeInsets.symmetric(
              horizontal: widget.isSmall ? AppSpacing.lg : AppSpacing.xl,
            ),
            decoration: BoxDecoration(
              borderRadius: AppRadius.buttonBorder,
              gradient: _getGradient(),
              boxShadow:
                  _enabled && _isPressed ? AppShadows.soft : AppShadows.button,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.sizeOf(context).width - 32,
              ),
              child: Row(
                mainAxisSize:
                    widget.isSmall ? MainAxisSize.min : MainAxisSize.max,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (widget.isLoading)
                    SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: _textColor().withValues(alpha: 0.6),
                      ),
                    )
                  else if (widget.icon != null) ...[
                    Icon(
                      widget.icon,
                      size: AppSpacing.iconMd,
                      color: _textColor(),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                  ],
                  Flexible(
                    child: Opacity(
                      opacity: widget.isLoading ? 0.6 : 1.0,
                      child: Text(
                        widget.isLoading ? '${widget.label}...' : widget.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.labelLarge.copyWith(
                          color: _textColor(),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  LinearGradient? _getGradient() {
    if (!_enabled) {
      return LinearGradient(
        colors: [context.themeSurfaceTertiary, context.themeSurfaceTertiary],
      );
    }
    switch (widget.variant) {
      case PremiumButtonVariant.primary:
        final base = widget.customColor ?? AppColors.primary;
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [base, base.withValues(alpha: 0.85)],
        );
      case PremiumButtonVariant.secondary:
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            context.themeSurface.withValues(alpha: 0.9),
            context.themeSurface.withValues(alpha: 0.7),
          ],
        );
      case PremiumButtonVariant.danger:
        return AppGradients.error;
      case PremiumButtonVariant.ghost:
        return null;
    }
  }

  Color _textColor() {
    if (!_enabled) return context.themeTextTertiary;
    switch (widget.variant) {
      case PremiumButtonVariant.primary:
        return AppColors.textOnPrimary;
      case PremiumButtonVariant.secondary:
        return context.themeTextPrimary;
      case PremiumButtonVariant.danger:
        return AppColors.textOnPrimary;
      case PremiumButtonVariant.ghost:
        return context.themeTextSecondary;
    }
  }
}

