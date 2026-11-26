import 'package:flutter/material.dart';
import 'package:bar_manager/core/design/design_system.dart';
import 'package:bar_manager/shared/widgets/components/components.dart';

class BottomActionBar extends StatelessWidget {
  final String? title;
  final String? subtitle;
  final String buttonLabel;
  final IconData? buttonIcon;
  final VoidCallback onButtonPressed;
  final Color? buttonColor;
  final bool isLoading;
  final Widget? leading;

  const BottomActionBar({
    super.key,
    this.title,
    this.subtitle,
    required this.buttonLabel,
    this.buttonIcon,
    required this.onButtonPressed,
    this.buttonColor,
    this.isLoading = false,
    this.leading,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        MediaQuery.of(context).padding.bottom + AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: context.themeSurface,
        border: Border(
          top: BorderSide(color: context.themeDivider.withValues(alpha: 0.3)),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            if (leading != null) ...[
              leading!,
              const SizedBox(width: AppSpacing.md),
            ],
            if (title != null || subtitle != null)
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (title != null)
                      Text(
                        title!,
                        style: context.typography.titleMedium.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    if (subtitle != null)
                      Text(subtitle!, style: context.typography.auxiliary),
                  ],
                ),
              ),
            const SizedBox(width: AppSpacing.md),
            PremiumButton(
              label: buttonLabel,
              icon: buttonIcon,
              onPressed: onButtonPressed,
              isLoading: isLoading,
              isSmall: true,
              customColor: buttonColor,
            ),
          ],
        ),
      ),
    );
  }
}

