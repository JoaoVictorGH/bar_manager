import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:bar_manager/core/design/design_system.dart';

class PremiumBottomSheet {
  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    required Widget child,
    IconData? icon,
    Color? color,
    double height = 0.6,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: AppColors.overlay,
      builder:
          (ctx) => Container(
            height: MediaQuery.of(context).size.height * height,
            decoration: BoxDecoration(
              borderRadius: AppRadius.bottomSheetBorder,
              color: context.themeCard,
              border: Border(top: BorderSide(color: context.themeBorderSubtle)),
            ),
            child: ClipRRect(
              borderRadius: AppRadius.bottomSheetBorder,
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: Column(
                  children: [
                    const SizedBox(height: AppSpacing.sm),
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: context.themeTextTertiary.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(AppRadius.full),
                      ),
                    ),
                    Padding(
                      padding: AppSpacing.cardPadding,
                      child: Row(
                        children: [
                          if (icon != null) ...[
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: (color ?? AppColors.primary).withValues(
                                  alpha: 0.12,
                                ),
                                borderRadius: BorderRadius.circular(
                                  AppRadius.smallWidget,
                                ),
                              ),
                              child: Icon(
                                icon,
                                size: 18,
                                color: color ?? AppColors.primary,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                          ],
                          Expanded(
                            child: Text(
                              title,
                              style: context.typography.titleLarge,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close_rounded, size: 20),
                            color: context.themeTextTertiary,
                            onPressed: () => Navigator.of(ctx).pop(),
                          ),
                        ],
                      ),
                    ),
                    Divider(height: 1, color: context.themeDivider),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: AppSpacing.cardPadding,
                        child: child,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
    );
  }
}

