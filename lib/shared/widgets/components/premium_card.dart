import 'package:flutter/material.dart';
import 'package:bar_manager/core/design/design_system.dart';

class PremiumCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? height;
  final double? width;
  final LinearGradient? gradient;
  final Color? color;
  final Color? borderColor;
  final double? borderRadius;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final List<BoxShadow>? boxShadow;
  final bool glowOnHover;
  final bool noPadding;

  const PremiumCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.height,
    this.width,
    this.gradient,
    this.color,
    this.borderColor,
    this.borderRadius,
    this.onTap,
    this.onLongPress,
    this.boxShadow,
    this.glowOnHover = false,
    this.noPadding = false,
  });

  @override
  State<PremiumCard> createState() => _PremiumCardState();
}

class _PremiumCardState extends State<PremiumCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _isPressed ? 0.99 : 1.0,
      duration: AppAnimation.normal,
      curve: AppAnimation.easeOutQuart,
      child: AnimatedContainer(
        duration: AppAnimation.normal,
        curve: AppAnimation.easeOutQuart,
        height: widget.height,
        width: widget.width,
        margin: widget.margin ?? EdgeInsets.zero,
        decoration: _buildDecoration(),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(
              widget.borderRadius ?? AppRadius.card,
            ),
            onTap: widget.onTap,
            onLongPress: widget.onLongPress,
            onTapDown:
                widget.onTap != null
                    ? (_) => setState(() => _isPressed = true)
                    : null,
            onTapUp:
                widget.onTap != null
                    ? (_) => setState(() => _isPressed = false)
                    : null,
            onTapCancel: () => setState(() => _isPressed = false),
            child:
                widget.noPadding
                    ? widget.child
                    : Padding(
                      padding: widget.padding ?? AppSpacing.cardPadding,
                      child: widget.child,
                    ),
          ),
        ),
      ),
    );
  }

  Decoration _buildDecoration() {
    final border = Border.all(
      color: widget.borderColor ?? context.themeBorderSubtle,
      width: 1,
    );

    final shadows = widget.boxShadow ?? AppShadows.cardNormal;

    if (widget.gradient != null) {
      return BoxDecoration(
        borderRadius: BorderRadius.circular(
          widget.borderRadius ?? AppRadius.card,
        ),
        gradient: widget.gradient,
        border: border,
        boxShadow: shadows,
      );
    }

    return BoxDecoration(
      borderRadius: BorderRadius.circular(
        widget.borderRadius ?? AppRadius.card,
      ),
      color: widget.color ?? context.themeCard,
      border: border,
      boxShadow: shadows,
    );
  }
}

