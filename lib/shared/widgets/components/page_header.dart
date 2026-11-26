import 'package:flutter/material.dart';
import 'package:bar_manager/core/design/design_system.dart';

class PageHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData? icon;
  final LinearGradient? gradient;
  final List<Widget>? actions;
  final Widget? leading;

  const PageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.gradient,
    this.actions,
    this.leading,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppSpacing.appBarHeight,
      padding: AppSpacing.horizontalPadding,
      child: Row(
        children: [
          leading ?? const SizedBox(width: 48),
          const SizedBox(width: AppSpacing.md),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTypography.pageTitle),
              if (subtitle != null)
                Text(subtitle!, style: AppTypography.auxiliary),
            ],
          ),
          const Spacer(),
          if (actions != null) ...actions!,
        ],
      ),
    );
  }
}

