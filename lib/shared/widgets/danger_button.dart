import 'package:flutter/material.dart';
import 'package:bar_manager/core/design/design_system.dart';
import 'package:bar_manager/core/theme/app_animations.dart';

class DangerButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final bool isDisabled;
  final bool isFullWidth;
  final bool isSmall;

  const DangerButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.isLoading = false,
    this.isDisabled = false,
    this.isFullWidth = true,
    this.isSmall = false,
  });

  @override
  State<DangerButton> createState() => _DangerButtonState();
}

class _DangerButtonState extends State<DangerButton>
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
              gradient: _enabled ? AppColors.gradientError : null,
              color:
                  _enabled
                      ? null
                      : context.themeTextTertiary.withValues(alpha: 0.3),
              borderRadius: AppSpacing.borderRadiusMd,
              boxShadow:
                  _enabled
                      ? [
                        BoxShadow(
                          color: AppColors.error.withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ]
                      : null,
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: _enabled ? widget.onPressed : null,
                onTapDown: _enabled ? (_) => _controller.forward() : null,
                onTapUp: _enabled ? (_) => _controller.reverse() : null,
                onTapCancel: _enabled ? () => _controller.reverse() : null,
                borderRadius: AppSpacing.borderRadiusMd,
                splashColor: Colors.white.withValues(alpha: 0.15),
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
                        const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.textOnPrimary,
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
                            color: AppColors.textOnPrimary,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                        ],
                      ],
                      Text(
                        widget.isLoading ? 'Carregando...' : widget.label,
                        style: (widget.isSmall
                                ? AppTypography.labelMedium
                                : AppTypography.labelLarge)
                            .copyWith(color: AppColors.textOnPrimary),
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

