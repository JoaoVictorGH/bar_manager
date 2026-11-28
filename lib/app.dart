import 'dart:ui' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bar_manager/core/config/app_config.dart';
import 'package:bar_manager/core/config/establishment_config.dart';
import 'package:bar_manager/core/config/app_router.dart';

class GestorCezinhaApp extends ConsumerWidget {
  const GestorCezinhaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appConfig = ref.watch(appConfigProvider);
    final establishmentConfig = ref.watch(establishmentConfigProvider);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          final router = appRouter;
          if (router.routeInformationProvider.value.uri.toString() != '/') {
            router.go('/');
          }
        }
      },
      child: MaterialApp.router(
        title: establishmentConfig.name,
        debugShowCheckedModeBanner: false,
        theme: appConfig.themeData,
        darkTheme: appConfig.darkThemeData,
        themeMode: appConfig.themeMode,
        routerConfig: appRouter,
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [
          Locale('pt', 'BR'),
          Locale('en', 'US'),
        ],
        scrollBehavior: _TouchScrollBehavior(),
        builder:
            (context, child) => MediaQuery.withClampedTextScaling(
              minScaleFactor: appConfig.comfortableView ? 1.15 : 1,
              maxScaleFactor: 1.5,
              child: child!,
            ),
      ),
    );
  }
}

class _TouchScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.stylus,
    PointerDeviceKind.unknown,
  };
}

