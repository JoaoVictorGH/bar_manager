import 'package:flutter/material.dart';
import 'package:bar_manager/core/design/design_system.dart';

class AppLogo extends StatelessWidget {
  final double height;
  final bool showBorder;

  const AppLogo({super.key, this.height = 100, this.showBorder = true});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: context.themeSurface,
        borderRadius: AppRadius.cardBorder,
        border:
            showBorder
                ? Border.all(
                  color: context.themeBorderSubtle,
                  strokeAlign: BorderSide.strokeAlignInside,
                )
                : null,
      ),
      alignment: Alignment.center,
      child: ClipRRect(
        borderRadius: AppRadius.cardBorder,
        child: Image.asset(
          'assets/images/logo_app.jpeg',
          fit: BoxFit.contain,
          width: double.infinity,
          height: height,
        ),
      ),
    );
  }
}

