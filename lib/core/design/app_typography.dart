import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTypography {
  AppTypography._();

  static const String fontFamily = 'Inter';

  static const TextStyle display = TextStyle(
    fontSize: 42,
    fontWeight: FontWeight.w700,
    letterSpacing: -1.0,
    fontFamily: fontFamily,
  );
  static const TextStyle pageTitle = TextStyle(
    fontSize: 34,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.75,
    fontFamily: fontFamily,
  );
  static const TextStyle sectionTitle = TextStyle(
    fontSize: 26,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.5,
    fontFamily: fontFamily,
  );
  static const TextStyle cardTitle = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    fontFamily: fontFamily,
  );
  static const TextStyle body = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w500,
    fontFamily: fontFamily,
  );
  static const TextStyle auxiliary = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    fontFamily: fontFamily,
  );
  static const TextStyle caption = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    fontFamily: fontFamily,
  );

  static const TextStyle displayLarge = TextStyle(
    fontSize: 40,
    fontWeight: FontWeight.w700,
    letterSpacing: -1.0,
    fontFamily: fontFamily,
  );
  static const TextStyle displayMedium = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.75,
    fontFamily: fontFamily,
  );
  static const TextStyle displaySmall = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
    fontFamily: fontFamily,
  );
  static const TextStyle headlineLarge = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.25,
    fontFamily: fontFamily,
  );
  static const TextStyle headlineMedium = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.25,
    fontFamily: fontFamily,
  );
  static const TextStyle headlineSmall = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    fontFamily: fontFamily,
  );
  static const TextStyle titleLarge = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    fontFamily: fontFamily,
  );
  static const TextStyle titleMedium = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w500,
    fontFamily: fontFamily,
  );
  static const TextStyle titleSmall = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    fontFamily: fontFamily,
  );
  static const TextStyle bodyLarge = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w400,
    fontFamily: fontFamily,
  );
  static const TextStyle bodyMedium = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    fontFamily: fontFamily,
  );
  static const TextStyle bodySmall = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    fontFamily: fontFamily,
  );
  static const TextStyle labelLarge = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    fontFamily: fontFamily,
  );
  static const TextStyle labelMedium = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    fontFamily: fontFamily,
  );
  static const TextStyle labelSmall = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    fontFamily: fontFamily,
  );
  static const TextStyle currencyLarge = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
    fontFamily: fontFamily,
  );
  static const TextStyle currencyMedium = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.25,
    fontFamily: fontFamily,
  );
  static const TextStyle currencySmall = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    fontFamily: fontFamily,
  );
  static const TextStyle statLarge = TextStyle(
    fontSize: 36,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.75,
    fontFamily: fontFamily,
  );
  static const TextStyle statMedium = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
    fontFamily: fontFamily,
  );
  static const TextStyle statSmall = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    fontFamily: fontFamily,
  );
  static const TextStyle captionBold = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    fontFamily: fontFamily,
  );

  static const TextStyle heroValue = TextStyle(
    fontSize: 40,
    fontWeight: FontWeight.w700,
    letterSpacing: -1.0,
    color: AppColors.textOnPrimary,
    fontFamily: fontFamily,
  );
}

extension ThemeTypographyX on BuildContext {
  TypographyProxy get typography => TypographyProxy(this);
}

class TypographyProxy {
  final BuildContext _context;
  TypographyProxy(this._context);
  bool get _isDark => Theme.of(_context).brightness == Brightness.dark;
  Color get _primary => _isDark ? AppColors.textPrimary : AppColors.textDark;
  Color get _secondary =>
      _isDark ? AppColors.textSecondary : const Color(0xFF525252);
  Color get _tertiary =>
      _isDark ? AppColors.textTertiary : const Color(0xFF6B625F);

  TextStyle get display => AppTypography.display.copyWith(color: _primary);
  TextStyle get pageTitle => AppTypography.pageTitle.copyWith(color: _primary);
  TextStyle get sectionTitle =>
      AppTypography.sectionTitle.copyWith(color: _primary);
  TextStyle get cardTitle => AppTypography.cardTitle.copyWith(color: _primary);
  TextStyle get body => AppTypography.body.copyWith(color: _primary);
  TextStyle get auxiliary =>
      AppTypography.auxiliary.copyWith(color: _secondary);
  TextStyle get caption => AppTypography.caption.copyWith(color: _tertiary);
  TextStyle get captionBold =>
      AppTypography.captionBold.copyWith(color: _secondary);

  TextStyle get headlineLarge =>
      AppTypography.headlineLarge.copyWith(color: _primary);
  TextStyle get headlineMedium =>
      AppTypography.headlineMedium.copyWith(color: _primary);
  TextStyle get headlineSmall =>
      AppTypography.headlineSmall.copyWith(color: _primary);
  TextStyle get titleLarge =>
      AppTypography.titleLarge.copyWith(color: _primary);
  TextStyle get titleMedium =>
      AppTypography.titleMedium.copyWith(color: _primary);
  TextStyle get titleSmall =>
      AppTypography.titleSmall.copyWith(color: _secondary);
  TextStyle get bodyLarge => AppTypography.bodyLarge.copyWith(color: _primary);
  TextStyle get bodyMedium =>
      AppTypography.bodyMedium.copyWith(color: _primary);
  TextStyle get bodySmall =>
      AppTypography.bodySmall.copyWith(color: _secondary);
  TextStyle get labelLarge =>
      AppTypography.labelLarge.copyWith(color: _primary);
  TextStyle get labelMedium =>
      AppTypography.labelMedium.copyWith(color: _secondary);
  TextStyle get labelSmall =>
      AppTypography.labelSmall.copyWith(color: _tertiary);
  TextStyle get currencyLarge =>
      AppTypography.currencyLarge.copyWith(color: _primary);
  TextStyle get currencyMedium =>
      AppTypography.currencyMedium.copyWith(color: _primary);
  TextStyle get currencySmall =>
      AppTypography.currencySmall.copyWith(color: _primary);
  TextStyle get statLarge => AppTypography.statLarge.copyWith(color: _primary);
  TextStyle get statMedium =>
      AppTypography.statMedium.copyWith(color: _primary);
  TextStyle get statSmall => AppTypography.statSmall.copyWith(color: _primary);
}
