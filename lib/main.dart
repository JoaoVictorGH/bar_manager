import 'dart:async' show runZonedGuarded;
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:logger/logger.dart';
import 'package:window_manager/window_manager.dart';
import 'app.dart';
import 'core/config/app_config.dart';
import 'core/database/app_database.dart';
import 'core/database/app_database_provider.dart';
import 'core/database/app_database_reload_scope.dart';
import 'shared/services/database_service.dart';

Future<ThemeMode> _loadThemeFromDb(AppDatabase db) async {
  try {
    final service = DatabaseService(db);
    final configs =
        await service.configuracoes.filter((f) => f.chave.equals('tema')).get();
    if (configs.isNotEmpty) {
      switch (configs.first.valor) {
        case 'claro':
          return ThemeMode.light;
        case 'escuro':
          return ThemeMode.dark;
      }
    }
  } catch (_) {}
  return ThemeMode.system;
}

Future<bool> _loadComfortableViewFromDb(AppDatabase db) async {
  try {
    final service = DatabaseService(db);
    final configs =
        await service.configuracoes
            .filter((f) => f.chave.equals('visual_confortavel'))
            .get();
    return configs.isNotEmpty && configs.first.valor == 'true';
  } catch (_) {
    return false;
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  ErrorWidget.builder = (FlutterErrorDetails details) {
    debugPrint('${details.exception}\n${details.stack}');
    return Material(
      color: Colors.red.shade50,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, color: Colors.red.shade700, size: 48),
              const SizedBox(height: 12),
              Text(
                'Ocorreu um erro inesperado',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.red.shade900,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                kDebugMode ? '${details.exception}' : 'Tente novamente.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.red.shade700),
              ),
            ],
          ),
        ),
      ),
    );
  };

  runZonedGuarded(
    () async {
      if (!Platform.isAndroid) {
        await windowManager.ensureInitialized();
        await windowManager.waitUntilReadyToShow(
          WindowOptions(
            size: const Size(412, 732),
            minimumSize: const Size(360, 640),
            center: true,
            title: 'Gestor Cezinha',
            titleBarStyle: TitleBarStyle.normal,
          ),
          () async {
            await windowManager.show();
            await windowManager.focus();
          },
        );
      }

      await initializeDateFormatting('pt_BR');

      final logger = Logger(
        printer: PrettyPrinter(
          methodCount: 0,
          errorMethodCount: 5,
          lineLength: 120,
          colors: true,
          printEmojis: true,
        ),
      );

      final database = await AppDatabase.create(logger: logger);

      final initialTheme = await _loadThemeFromDb(database);
      final initialComfortableView = await _loadComfortableViewFromDb(database);

      runApp(
        _DatabaseBootstrap(
          initialDatabase: database,
          initialTheme: initialTheme,
          initialComfortableView: initialComfortableView,
          logger: logger,
        ),
      );
    },
    (error, stackTrace) {
      debugPrint('Uncaught error: $error');
      debugPrintStack(stackTrace: stackTrace);
    },
  );
}

class _DatabaseBootstrap extends StatefulWidget {
  const _DatabaseBootstrap({
    required this.initialDatabase,
    required this.initialTheme,
    required this.initialComfortableView,
    required this.logger,
  });

  final AppDatabase initialDatabase;
  final ThemeMode initialTheme;
  final bool initialComfortableView;
  final Logger logger;

  @override
  State<_DatabaseBootstrap> createState() => _DatabaseBootstrapState();
}

class _DatabaseBootstrapState extends State<_DatabaseBootstrap> {
  late AppDatabase _database;
  late ThemeMode _theme;
  late bool _comfortableView;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _database = widget.initialDatabase;
    _theme = widget.initialTheme;
    _comfortableView = widget.initialComfortableView;
  }

  Future<void> _reloadDatabase() async {
    try {
      await _database.close();
    } catch (_) {}
    final database = await AppDatabase.create(logger: widget.logger);
    final theme = await _loadThemeFromDb(database);
    final comfortableView = await _loadComfortableViewFromDb(database);
    if (!mounted) {
      await database.close();
      return;
    }
    setState(() {
      _database = database;
      _theme = theme;
      _comfortableView = comfortableView;
      _generation++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppDatabaseReloadScope(
      reloadDatabase: _reloadDatabase,
      child: ProviderScope(
        key: ValueKey(_generation),
        overrides: [
          appDatabaseProvider.overrideWithValue(_database),
          appConfigProvider.overrideWith((ref) {
            final notifier = AppConfigNotifier();
            notifier.setThemeMode(_theme);
            notifier.setComfortableView(_comfortableView);
            return notifier;
          }),
        ],
        child: const GestorCezinhaApp(),
      ),
    );
  }
}
