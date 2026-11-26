import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_animation.dart';
import 'app_colors.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get darkTheme => _buildDarkTheme();
  static ThemeData get lightTheme => _buildLightTheme();

  static ThemeData _buildDarkTheme() {
    final colorScheme = _darkColorScheme;
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.background,
      appBarTheme: _appBarTheme(),
      cardTheme: _cardTheme(),
      elevatedButtonTheme: _elevatedButtonTheme(),
      filledButtonTheme: _filledButtonTheme(),
      outlinedButtonTheme: _outlinedButtonTheme(),
      textButtonTheme: _textButtonTheme(),
      inputDecorationTheme: _inputDecorationTheme(),
      chipTheme: _chipTheme(),
      floatingActionButtonTheme: _floatingActionButtonTheme(),
      bottomNavigationBarTheme: _bottomNavTheme(),
      drawerTheme: _drawerTheme(),
      snackBarTheme: _snackBarTheme(),
      dialogTheme: _dialogTheme(),
      dividerTheme: _dividerTheme(),
      switchTheme: _switchTheme(),
      popupMenuTheme: _popupMenuTheme(),
      dropdownMenuTheme: _dropdownMenuTheme(),
      iconTheme: _iconTheme(),
      textTheme: _textTheme(),
      pageTransitionsTheme: AppAnimation.pageTransitions,
      progressIndicatorTheme: _progressIndicatorTheme(),
      tooltipTheme: _tooltipTheme(),
      navigationBarTheme: _navigationBarTheme(),
      navigationRailTheme: _navigationRailTheme(),
      menuTheme: _menuTheme(),
      menuBarTheme: _menuBarTheme(),
      sliderTheme: _sliderTheme(),
      checkboxTheme: _checkboxTheme(),
      radioTheme: _radioTheme(),
      timePickerTheme: _timePickerTheme(),
      datePickerTheme: _datePickerTheme(),
      bannerTheme: _bannerTheme(),
      listTileTheme: _listTileTheme(),
    );
  }

  static ThemeData _buildLightTheme() {
    final colorScheme = _lightColorScheme;
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.backgroundLight,
      appBarTheme: _appBarTheme(isDark: false),
      cardTheme: _cardTheme(isDark: false),
      elevatedButtonTheme: _elevatedButtonTheme(),
      filledButtonTheme: _filledButtonTheme(),
      outlinedButtonTheme: _outlinedButtonTheme(),
      textButtonTheme: _textButtonTheme(),
      inputDecorationTheme: _inputDecorationTheme(isDark: false),
      chipTheme: _chipTheme(isDark: false),
      floatingActionButtonTheme: _floatingActionButtonTheme(),
      bottomNavigationBarTheme: _bottomNavTheme(isDark: false),
      drawerTheme: _drawerTheme(isDark: false),
      snackBarTheme: _snackBarTheme(isDark: false),
      dialogTheme: _dialogTheme(isDark: false),
      dividerTheme: _dividerTheme(isDark: false),
      switchTheme: _switchTheme(isDark: false),
      popupMenuTheme: _popupMenuTheme(isDark: false),
      dropdownMenuTheme: _dropdownMenuTheme(isDark: false),
      iconTheme: _iconTheme(isDark: false),
      textTheme: _textTheme(isDark: false),
      pageTransitionsTheme: AppAnimation.pageTransitions,
      progressIndicatorTheme: _progressIndicatorTheme(isDark: false),
      tooltipTheme: _tooltipTheme(isDark: false),
      navigationBarTheme: _navigationBarTheme(isDark: false),
      navigationRailTheme: _navigationRailTheme(isDark: false),
      menuTheme: _menuTheme(isDark: false),
      menuBarTheme: _menuBarTheme(isDark: false),
      sliderTheme: _sliderTheme(isDark: false),
      checkboxTheme: _checkboxTheme(isDark: false),
      radioTheme: _radioTheme(isDark: false),
      timePickerTheme: _timePickerTheme(isDark: false),
      datePickerTheme: _datePickerTheme(isDark: false),
      bannerTheme: _bannerTheme(isDark: false),
      listTileTheme: _listTileTheme(isDark: false),
    );
  }

  static const ColorScheme _darkColorScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: AppColors.primary,
    onPrimary: AppColors.textOnPrimary,
    primaryContainer: AppColors.primaryContainer,
    onPrimaryContainer: Color(0xFFFFDAD6),
    secondary: AppColors.secondary,
    onSecondary: AppColors.textOnPrimary,
    secondaryContainer: AppColors.secondaryContainer,
    onSecondaryContainer: Color(0xFFA3F5B5),
    tertiary: AppColors.info,
    onTertiary: AppColors.textOnPrimary,
    tertiaryContainer: Color(0xFF002A6B),
    onTertiaryContainer: Color(0xFFCCE1FF),
    error: AppColors.error,
    onError: AppColors.textOnPrimary,
    errorContainer: Color(0xFF93000A),
    onErrorContainer: Color(0xFFFFDAD6),
    surface: AppColors.background,
    onSurface: AppColors.textPrimary,
    surfaceContainerHighest: AppColors.surface,
    outline: Color(0xFF4A4A4A),
    outlineVariant: Color(0xFF333333),
  );

  static const ColorScheme _lightColorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.primary,
    onPrimary: AppColors.textOnPrimary,
    primaryContainer: Color(0xFFFFDAD6),
    onPrimaryContainer: Color(0xFF410004),
    secondary: AppColors.secondary,
    onSecondary: AppColors.textOnPrimary,
    secondaryContainer: Color(0xFFA3F5B5),
    onSecondaryContainer: Color(0xFF005222),
    tertiary: AppColors.info,
    onTertiary: AppColors.textOnPrimary,
    tertiaryContainer: Color(0xFFCCE1FF),
    onTertiaryContainer: Color(0xFF002A6B),
    error: AppColors.error,
    onError: AppColors.textOnPrimary,
    errorContainer: Color(0xFFFFDAD6),
    onErrorContainer: Color(0xFF93000A),
    surface: AppColors.backgroundLight,
    onSurface: AppColors.textDark,
    surfaceContainerHighest: Color(0xFFE8E8E8),
    outline: Color(0xFFCCCCCC),
    outlineVariant: Color(0xFFDDDDDD),
  );

  static AppBarTheme _appBarTheme({bool isDark = true}) => AppBarTheme(
    backgroundColor: Colors.transparent,
    foregroundColor: isDark ? AppColors.textPrimary : AppColors.textDark,
    elevation: 0,
    scrolledUnderElevation: AppSpacing.elevationSm,
    centerTitle: false,
    titleSpacing: AppSpacing.lg,
    titleTextStyle: AppTypography.titleLarge.copyWith(
      color: isDark ? AppColors.textPrimary : AppColors.textDark,
    ),
    iconTheme: IconThemeData(
      color: isDark ? AppColors.textPrimary : AppColors.textDark,
      size: AppSpacing.iconLg,
    ),
    actionsIconTheme: IconThemeData(
      color: isDark ? AppColors.textSecondary : const Color(0xFF6B625F),
      size: AppSpacing.iconLg,
    ),
    surfaceTintColor: Colors.transparent,
    systemOverlayStyle:
        isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
  );

  static CardThemeData _cardTheme({bool isDark = true}) => CardThemeData(
    color: isDark ? AppColors.card : AppColors.cardLight,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    shadowColor: Colors.transparent,
    shape: RoundedRectangleBorder(
      borderRadius: const BorderRadius.all(
        Radius.circular(AppSpacing.radiusLg),
      ),
      side: BorderSide(
        color:
            isDark
                ? AppColors.border.withValues(alpha: 0.65)
                : AppColors.borderLight.withValues(alpha: 0.85),
        width: 1,
      ),
    ),
    margin: EdgeInsets.zero,
    clipBehavior: Clip.antiAlias,
  );

  static ElevatedButtonThemeData _elevatedButtonTheme() =>
      ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.textOnPrimary,
          elevation: 0,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xl,
            vertical: AppSpacing.md,
          ),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(
              Radius.circular(AppSpacing.radiusMd),
            ),
          ),
          textStyle: AppTypography.labelLarge.copyWith(
            color: AppColors.textOnPrimary,
          ),
          iconSize: AppSpacing.iconMd,
          iconColor: AppColors.textOnPrimary,
          minimumSize: const Size(48, 52),
        ),
      );

  static FilledButtonThemeData _filledButtonTheme() => FilledButtonThemeData(
    style: FilledButton.styleFrom(
      backgroundColor: AppColors.primary,
      foregroundColor: AppColors.textOnPrimary,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.md,
      ),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppSpacing.radiusMd)),
      ),
      textStyle: AppTypography.labelLarge.copyWith(
        color: AppColors.textOnPrimary,
      ),
      iconSize: AppSpacing.iconMd,
      minimumSize: const Size(48, 52),
    ),
  );

  static OutlinedButtonThemeData _outlinedButtonTheme() =>
      OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          side: BorderSide(
            color: AppColors.primary.withValues(alpha: 0.5),
            width: 1.0,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xl,
            vertical: AppSpacing.md,
          ),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(
              Radius.circular(AppSpacing.radiusMd),
            ),
          ),
          textStyle: AppTypography.labelLarge,
          iconSize: AppSpacing.iconMd,
          minimumSize: const Size(48, 52),
        ),
      );

  static TextButtonThemeData _textButtonTheme() => TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: AppColors.primary,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppSpacing.radiusSm)),
      ),
      textStyle: AppTypography.labelLarge,
      iconSize: AppSpacing.iconMd,
    ),
  );

  static InputDecorationTheme _inputDecorationTheme({
    bool isDark = true,
  }) => InputDecorationTheme(
    filled: true,
    fillColor: isDark ? AppColors.surfaceSecondary : AppColors.surfaceLight,
    border: OutlineInputBorder(
      borderRadius: const BorderRadius.all(
        Radius.circular(AppSpacing.radiusMd),
      ),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: const BorderRadius.all(
        Radius.circular(AppSpacing.radiusMd),
      ),
      borderSide: BorderSide(
        color:
            isDark
                ? AppColors.border.withValues(alpha: 0.5)
                : AppColors.borderLight,
        width: 1.0,
      ),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: const BorderRadius.all(
        Radius.circular(AppSpacing.radiusMd),
      ),
      borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: const BorderRadius.all(
        Radius.circular(AppSpacing.radiusMd),
      ),
      borderSide: const BorderSide(color: AppColors.error, width: 1.0),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: const BorderRadius.all(
        Radius.circular(AppSpacing.radiusMd),
      ),
      borderSide: const BorderSide(color: AppColors.error, width: 1.5),
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    hintStyle: AppTypography.bodyMedium.copyWith(
      color: isDark ? AppColors.textTertiary : const Color(0xFF6B625F),
    ),
    labelStyle: AppTypography.bodyMedium.copyWith(
      color: isDark ? AppColors.textSecondary : const Color(0xFF6B625F),
    ),
    prefixIconColor: isDark ? AppColors.textTertiary : const Color(0xFF6B625F),
    suffixIconColor: isDark ? AppColors.textTertiary : const Color(0xFF6B625F),
  );

  static ChipThemeData _chipTheme({bool isDark = true}) => ChipThemeData(
    backgroundColor: AppColors.surfaceTertiary,
    selectedColor: AppColors.primary.withValues(alpha: 0.2),
    labelStyle: AppTypography.labelMedium,
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.sm,
      vertical: AppSpacing.xxs,
    ),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(AppSpacing.radiusFull)),
    ),
    side: BorderSide(
      color:
          isDark
              ? AppColors.border.withValues(alpha: 0.5)
              : AppColors.borderLight,
    ),
  );

  static FloatingActionButtonThemeData _floatingActionButtonTheme() =>
      FloatingActionButtonThemeData(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textOnPrimary,
        elevation: AppSpacing.elevationMd,
        focusElevation: AppSpacing.elevationLg,
        hoverElevation: AppSpacing.elevationLg,
        highlightElevation: AppSpacing.elevationSm,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(AppSpacing.radiusLg)),
        ),
        iconSize: AppSpacing.iconLg,
        extendedSizeConstraints: const BoxConstraints(
          minHeight: 56,
          minWidth: 56,
        ),
        smallSizeConstraints: const BoxConstraints(minHeight: 40, minWidth: 40),
        largeSizeConstraints: const BoxConstraints(minHeight: 64, minWidth: 64),
      );

  static BottomNavigationBarThemeData _bottomNavTheme({bool isDark = true}) =>
      BottomNavigationBarThemeData(
        backgroundColor: isDark ? AppColors.surface : AppColors.cardLight,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textTertiary,
        type: BottomNavigationBarType.fixed,
        elevation: AppSpacing.elevationLg,
        selectedLabelStyle: AppTypography.labelMedium.copyWith(
          color: AppColors.primary,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: AppTypography.labelMedium,
      );

  static DrawerThemeData _drawerTheme({bool isDark = true}) => DrawerThemeData(
    backgroundColor: isDark ? AppColors.surface : AppColors.cardLight,
    surfaceTintColor: Colors.transparent,
    elevation: AppSpacing.elevationLg,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.only(
        topRight: Radius.circular(AppSpacing.radiusXl),
        bottomRight: Radius.circular(AppSpacing.radiusXl),
      ),
    ),
  );

  static SnackBarThemeData _snackBarTheme({bool isDark = true}) =>
      SnackBarThemeData(
        backgroundColor: isDark ? AppColors.cardElevated : AppColors.cardLight,
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(AppSpacing.radiusMd)),
        ),
        contentTextStyle: AppTypography.bodyMedium.copyWith(
          color: isDark ? AppColors.textPrimary : AppColors.textDark,
        ),
        elevation: AppSpacing.elevationMd,
      );

  static DialogThemeData _dialogTheme({bool isDark = true}) => DialogThemeData(
    backgroundColor: isDark ? AppColors.card : AppColors.cardLight,
    surfaceTintColor: Colors.transparent,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(AppSpacing.radiusXl)),
    ),
    titleTextStyle: AppTypography.headlineSmall.copyWith(
      color: isDark ? AppColors.textPrimary : AppColors.textDark,
    ),
    contentTextStyle: AppTypography.bodyMedium.copyWith(
      color: isDark ? AppColors.textSecondary : AppColors.textTertiary,
    ),
    elevation: AppSpacing.elevationLg,
  );

  static DividerThemeData _dividerTheme({bool isDark = true}) =>
      DividerThemeData(
        color: isDark ? AppColors.divider : AppColors.borderLight,
        thickness: 1,
        space: 1,
      );

  static SwitchThemeData _switchTheme({bool isDark = true}) => SwitchThemeData(
    thumbColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.selected)) return AppColors.primary;
      return AppColors.textTertiary;
    }),
    trackColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.selected)) {
        return AppColors.primary.withValues(alpha: 0.4);
      }
      return isDark ? AppColors.border : AppColors.borderLight;
    }),
    trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
  );

  static PopupMenuThemeData _popupMenuTheme({bool isDark = true}) =>
      PopupMenuThemeData(
        color: isDark ? AppColors.card : AppColors.cardLight,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(AppSpacing.radiusMd)),
        ),
        elevation: AppSpacing.elevationMd,
      );

  static DropdownMenuThemeData _dropdownMenuTheme({bool isDark = true}) =>
      DropdownMenuThemeData(
        inputDecorationTheme: _inputDecorationTheme(isDark: isDark),
      );

  static IconThemeData _iconTheme({bool isDark = true}) => IconThemeData(
    color: isDark ? AppColors.textPrimary : AppColors.textDark,
    size: AppSpacing.iconLg,
  );

  static TextTheme _textTheme({bool isDark = true}) {
    final textColor = isDark ? AppColors.textPrimary : AppColors.textDark;
    final textSecondary =
        isDark ? AppColors.textSecondary : const Color(0xFF525252);
    return TextTheme(
      displayLarge: AppTypography.displayLarge.copyWith(color: textColor),
      displayMedium: AppTypography.displayMedium.copyWith(color: textColor),
      displaySmall: AppTypography.displaySmall.copyWith(color: textColor),
      headlineLarge: AppTypography.headlineLarge.copyWith(color: textColor),
      headlineMedium: AppTypography.headlineMedium.copyWith(color: textColor),
      headlineSmall: AppTypography.headlineSmall.copyWith(color: textColor),
      titleLarge: AppTypography.titleLarge.copyWith(color: textColor),
      titleMedium: AppTypography.titleMedium.copyWith(color: textColor),
      titleSmall: AppTypography.titleSmall.copyWith(color: textColor),
      bodyLarge: AppTypography.bodyLarge.copyWith(color: textColor),
      bodyMedium: AppTypography.bodyMedium.copyWith(color: textColor),
      bodySmall: AppTypography.bodySmall.copyWith(color: textSecondary),
      labelLarge: AppTypography.labelLarge.copyWith(color: textColor),
      labelMedium: AppTypography.labelMedium.copyWith(color: textSecondary),
      labelSmall: AppTypography.labelSmall.copyWith(color: textSecondary),
    );
  }

  static ProgressIndicatorThemeData _progressIndicatorTheme({
    bool isDark = true,
  }) => ProgressIndicatorThemeData(
    color: AppColors.primary,
    linearTrackColor: isDark ? AppColors.surfaceVariant : AppColors.borderLight,
    circularTrackColor:
        isDark ? AppColors.surfaceVariant : AppColors.borderLight,
  );

  static TooltipThemeData _tooltipTheme({bool isDark = true}) =>
      TooltipThemeData(
        decoration: BoxDecoration(
          color: isDark ? AppColors.cardElevated : AppColors.cardLight,
          borderRadius: const BorderRadius.all(
            Radius.circular(AppSpacing.radiusSm),
          ),
        ),
        textStyle: AppTypography.labelMedium.copyWith(
          color: isDark ? AppColors.textPrimary : AppColors.textDark,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
      );

  static NavigationBarThemeData _navigationBarTheme({bool isDark = true}) =>
      NavigationBarThemeData(
        backgroundColor: isDark ? AppColors.surface : AppColors.cardLight,
        indicatorColor: AppColors.primary.withValues(alpha: 0.12),
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppTypography.labelMedium.copyWith(
              color: isDark ? AppColors.primaryLight : AppColors.primary,
            );
          }
          return AppTypography.labelMedium.copyWith(
            color: isDark ? AppColors.textTertiary : const Color(0xFF6B625F),
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(
              color: isDark ? AppColors.primaryLight : AppColors.primary,
              size: AppSpacing.iconLg,
            );
          }
          return IconThemeData(
            color: isDark ? AppColors.textTertiary : const Color(0xFF6B625F),
            size: AppSpacing.iconMd,
          );
        }),
        elevation: 0,
      );

  static NavigationRailThemeData _navigationRailTheme({bool isDark = true}) =>
      NavigationRailThemeData(
        backgroundColor: isDark ? AppColors.surface : AppColors.cardLight,
        indicatorColor: AppColors.primary.withValues(alpha: 0.15),
        labelType: NavigationRailLabelType.all,
      );

  static MenuThemeData _menuTheme({bool isDark = true}) => MenuThemeData(
    style: MenuStyle(
      backgroundColor: WidgetStateProperty.all(
        isDark ? AppColors.card : AppColors.cardLight,
      ),
      shape: WidgetStateProperty.all(
        const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(AppSpacing.radiusMd)),
        ),
      ),
      elevation: WidgetStateProperty.all(AppSpacing.elevationMd),
    ),
  );

  static MenuBarThemeData _menuBarTheme({bool isDark = true}) =>
      MenuBarThemeData(
        style: MenuStyle(
          backgroundColor: WidgetStateProperty.all(
            isDark ? AppColors.surface : AppColors.cardLight,
          ),
        ),
      );

  static SliderThemeData _sliderTheme({bool isDark = true}) => SliderThemeData(
    activeTrackColor: AppColors.primary,
    inactiveTrackColor: isDark ? AppColors.border : AppColors.borderLight,
    thumbColor: AppColors.primary,
    overlayColor: AppColors.primary.withValues(alpha: 0.12),
    valueIndicatorColor: AppColors.primary,
    valueIndicatorTextStyle: AppTypography.labelMedium.copyWith(
      color: AppColors.textOnPrimary,
    ),
  );

  static CheckboxThemeData _checkboxTheme({bool isDark = true}) =>
      CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppColors.primary;
          return Colors.transparent;
        }),
        checkColor: WidgetStateProperty.all(AppColors.textOnPrimary),
        side: BorderSide(
          color: isDark ? AppColors.border : AppColors.borderLight,
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(AppSpacing.radiusXs)),
        ),
      );

  static RadioThemeData _radioTheme({bool isDark = true}) => RadioThemeData(
    fillColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.selected)) return AppColors.primary;
      return isDark ? AppColors.textTertiary : const Color(0xFF6B625F);
    }),
  );

  static TimePickerThemeData _timePickerTheme({bool isDark = true}) =>
      TimePickerThemeData(
        backgroundColor: isDark ? AppColors.card : AppColors.cardLight,
        hourMinuteColor:
            isDark ? AppColors.surfaceSecondary : AppColors.surfaceLight,
        hourMinuteTextColor:
            isDark ? AppColors.textPrimary : AppColors.textDark,
        dialHandColor: AppColors.primary,
        dialBackgroundColor:
            isDark ? AppColors.surfaceSecondary : AppColors.surfaceLight,
        dialTextColor: isDark ? AppColors.textPrimary : AppColors.textDark,
        entryModeIconColor: AppColors.primary,
      );

  static DatePickerThemeData _datePickerTheme({bool isDark = true}) =>
      DatePickerThemeData(
        backgroundColor: isDark ? AppColors.card : AppColors.cardLight,
        surfaceTintColor: Colors.transparent,
        headerBackgroundColor: AppColors.primary,
        headerForegroundColor: AppColors.textOnPrimary,
        dayForegroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.textOnPrimary;
          }
          return isDark ? AppColors.textPrimary : AppColors.textDark;
        }),
        dayBackgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppColors.primary;
          return Colors.transparent;
        }),
        todayForegroundColor: WidgetStateProperty.all(AppColors.primary),
        todayBackgroundColor: WidgetStateProperty.all(
          AppColors.primary.withValues(alpha: 0.12),
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(AppSpacing.radiusMd)),
        ),
      );

  static MaterialBannerThemeData _bannerTheme({bool isDark = true}) =>
      MaterialBannerThemeData(
        backgroundColor: isDark ? AppColors.card : AppColors.cardLight,
        surfaceTintColor: Colors.transparent,
      );

  static ListTileThemeData _listTileTheme({bool isDark = true}) =>
      ListTileThemeData(
        tileColor: Colors.transparent,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.xs,
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(AppSpacing.radiusMd)),
        ),
        titleTextStyle: AppTypography.bodyMedium.copyWith(
          color: isDark ? AppColors.textPrimary : AppColors.textDark,
        ),
        subtitleTextStyle: AppTypography.bodySmall.copyWith(
          color: AppColors.textSecondary,
        ),
        leadingAndTrailingTextStyle: AppTypography.bodyMedium,
        iconColor: isDark ? AppColors.textSecondary : AppColors.textTertiary,
      );
}
