import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bar_manager/core/design/design_system.dart';

class AppConfig {
  final ThemeMode themeMode;
  final bool comfortableView;

  const AppConfig({
    this.themeMode = ThemeMode.system,
    this.comfortableView = false,
  });

  AppConfig copyWith({ThemeMode? themeMode, bool? comfortableView}) {
    return AppConfig(
      themeMode: themeMode ?? this.themeMode,
      comfortableView: comfortableView ?? this.comfortableView,
    );
  }

  VisualDensity get _density =>
      comfortableView
          ? const VisualDensity(horizontal: 0, vertical: 1)
          : VisualDensity.standard;

  ThemeData get themeData =>
      AppTheme.lightTheme.copyWith(visualDensity: _density);
  ThemeData get darkThemeData =>
      AppTheme.darkTheme.copyWith(visualDensity: _density);
}

class AppConfigNotifier extends StateNotifier<AppConfig> {
  AppConfigNotifier() : super(const AppConfig());

  void setThemeMode(ThemeMode mode) {
    state = state.copyWith(themeMode: mode);
  }

  void setComfortableView(bool value) {
    state = state.copyWith(comfortableView: value);
  }

  Future<void> loadFromDb() async {
    // Carregado externamente via override do provider
  }
}

final appConfigProvider = StateNotifierProvider<AppConfigNotifier, AppConfig>((
  ref,
) {
  return AppConfigNotifier();
});

