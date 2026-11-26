import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_gradients.dart';

extension ThemeColorsX on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  Color get themeBackground =>
      isDark ? AppColors.background : AppColors.backgroundLight;

  Color get themeSurface => isDark ? AppColors.surface : AppColors.surfaceLight;

  Color get themeSurfaceSecondary =>
      isDark ? AppColors.surfaceSecondary : AppColors.surfaceLight;

  Color get themeSurfaceTertiary =>
      isDark ? AppColors.surfaceTertiary : const Color(0xFFE8E8E8);

  Color get themeCard => isDark ? AppColors.card : AppColors.cardLight;

  Color get themeCardElevated =>
      isDark ? AppColors.cardElevated : AppColors.cardLight;

  Color get themeTextPrimary =>
      isDark ? AppColors.textPrimary : AppColors.textDark;

  Color get themeTextSecondary =>
      isDark ? AppColors.textSecondary : const Color(0xFF525252);

  Color get themeTextTertiary =>
      isDark ? AppColors.textTertiary : const Color(0xFF6B625F);

  Color get themeBorder => isDark ? AppColors.border : AppColors.borderLight;

  Color get themeBorderSubtle =>
      isDark
          ? AppColors.border.withValues(alpha: 0.3)
          : AppColors.borderLight.withValues(alpha: 0.5);

  Color get themeDivider => isDark ? AppColors.divider : AppColors.borderLight;

  LinearGradient get themeBackgroundGradient =>
      isDark
          ? AppGradients.background
          : LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.backgroundLight, AppColors.backgroundLight],
          );

  LinearGradient themeModuleGradient(String module) {
    if (!isDark) {
      final base = AppColors.moduleGradient(module);
      return LinearGradient(
        begin: base.begin,
        end: base.end,
        colors: base.colors.map((c) => c.withValues(alpha: 0.85)).toList(),
      );
    }
    return AppColors.moduleGradient(module);
  }
}
