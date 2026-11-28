import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bar_manager/core/design/design_system.dart';
import 'package:bar_manager/core/config/establishment_config.dart';

class AppLogo extends ConsumerWidget {
  final double height;
  final bool showBorder;

  const AppLogo({super.key, this.height = 100, this.showBorder = true});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final establishmentConfig = ref.watch(establishmentConfigProvider);
    final logoBytes = establishmentConfig.logoBytes;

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
        child: logoBytes != null
            ? Image.memory(
                logoBytes,
                fit: BoxFit.contain,
                width: double.infinity,
                height: height,
              )
            : Image.asset(
                'assets/images/logo_app.jpeg',
                fit: BoxFit.contain,
                width: double.infinity,
                height: height,
              ),
      ),
    );
  }
}

