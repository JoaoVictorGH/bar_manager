import 'package:flutter/material.dart';
import 'package:bar_manager/core/design/design_system.dart';
import 'package:bar_manager/core/theme/app_animations.dart';

class SecondaryButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final bool isDisabled;
  final bool isFullWidth;
  final bool isSmall;
  final Color? color;
  final Color? textColor;

  const SecondaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.isLoading = false,
    this.isDisabled = false,
    this.isFullWidth = true,
    this.isSmall = false,
    this.color,
    this.textColor,
  });

  @override
  State<SecondaryButton> createState() => _SecondaryButtonState();
}

class _SecondaryButtonState extends State<SecondaryButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: AppAnimations.durationFast,
      vsync: this,
    );
    _scaleAnim = Tween<double>(begin: 1.0, end: 0.97).animate(
      CurvedAnimation(parent: _controller, curve: AppAnimations.easeOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _enabled =>
      widget.onPressed != null && !widget.isDisabled && !widget.isLoading;

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? AppColors.primary;
    final textColor = widget.textColor ?? color;

    Widget button = AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final scale = _enabled ? _scaleAnim.value : 1.0;
        return Transform.scale(
          scale: scale,
          child: AnimatedContainer(
            duration: AppAnimations.durationFast,
            height:
                widget.isSmall
                    ? AppSpacing.buttonHeightSm
                    : AppSpacing.buttonHeight,
            width: widget.isFullWidth ? double.infinity : null,
            decoration: BoxDecoration(
              color:
                  _enabled
                      ? color.withValues(alpha: 0.1)
                      : context.themeTextTertiary.withValues(alpha: 0.05),
              borderRadius: AppSpacing.borderRadiusMd,
              border: Border.all(
                color:
                    _enabled
                        ? color.withValues(alpha: 0.3)
                        : context.themeTextTertiary.withValues(alpha: 0.1),
                width: 1,
              ),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: _enabled ? widget.onPressed : null,
                onTapDown: _enabled ? (_) => _controller.forward() : null,
                onTapUp: _enabled ? (_) => _controller.reverse() : null,
                onTapCancel: _enabled ? () => _controller.reverse() : null,
                borderRadius: AppSpacing.borderRadiusMd,
                splashColor: color.withValues(alpha: 0.15),
                highlightColor: Colors.transparent,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: widget.isSmall ? AppSpacing.md : AppSpacing.xl,
                  ),
                  child: Row(
                    mainAxisSize:
                        widget.isFullWidth
                            ? MainAxisSize.max
                            : MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (widget.isLoading)
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: textColor,
                          ),
                        )
                      else ...[
                        if (widget.icon != null) ...[
                          Icon(
                            widget.icon,
                            size:
                                widget.isSmall
                                    ? AppSpacing.iconSm
                                    : AppSpacing.iconMd,
                            color: textColor,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                        ],
                      ],
                      Text(
                        widget.isLoading ? 'Carregando...' : widget.label,
                        style: (widget.isSmall
                                ? AppTypography.labelMedium
                                : AppTypography.labelLarge)
                            .copyWith(color: textColor),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );

    return button;
  }
}

