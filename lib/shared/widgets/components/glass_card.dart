import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:bar_manager/core/design/design_system.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? height;
  final double? width;
  final double? borderRadius;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.height,
    this.width,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius ?? AppRadius.card),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: AnimatedContainer(
          duration: AppAnimation.normal,
          height: height,
          width: width,
          margin: margin ?? EdgeInsets.zero,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius ?? AppRadius.card),
            color:
                context.isDark
                    ? AppColors.textOnPrimary.withValues(alpha: 0.05)
                    : AppColors.textDark.withValues(alpha: 0.04),
            border: Border.all(
              color:
                  context.isDark
                      ? AppColors.textOnPrimary.withValues(alpha: 0.08)
                      : AppColors.textDark.withValues(alpha: 0.08),
              width: 1,
            ),
          ),
          child: Padding(
            padding: padding ?? AppSpacing.cardPadding,
            child: child,
          ),
        ),
      ),
    );
  }
}

