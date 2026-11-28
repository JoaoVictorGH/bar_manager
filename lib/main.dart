import 'dart:async' show runZonedGuarded;
import 'dart:io' show Platform, File;

import 'package:drift/drift.dart' hide Column;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:logger/logger.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:window_manager/window_manager.dart';
import 'app.dart';
import 'core/config/app_config.dart';
import 'core/config/establishment_config.dart';
import 'core/database/app_database.dart';
import 'core/database/app_database_provider.dart';
import 'core/database/app_database_reload_scope.dart';
import 'features/backup/data/backup_service.dart';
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

Future<void> _checkAndRunWeeklyBackup(AppDatabase db) async {
  try {
    final service = DatabaseService(db);
    final configs = await service.configuracoes
        .filter((f) => f.chave.equals('backup_automatico_semanal'))
        .get();
    
    if (configs.isEmpty || configs.first.valor != 'true') {
      return; // Automatic backup disabled
    }

    final lastBackupConfigs = await service.configuracoes
        .filter((f) => f.chave.equals('ultimo_backup_automatico'))
        .get();
    
    final now = DateTime.now();
    if (lastBackupConfigs.isNotEmpty) {
      final lastBackup = DateTime.tryParse(lastBackupConfigs.first.valor);
      if (lastBackup != null) {
        final daysSinceLastBackup = now.difference(lastBackup).inDays;
        if (daysSinceLastBackup < 7) {
          return; // Less than a week since last backup
        }
      }
    }

    // Run automatic backup
    final backupService = BackupService(service);
    final directory = await getApplicationDocumentsDirectory();
    final stamp = DateTime.now().toUtc().toIso8601String().replaceAll(':', '-');
    final snapshot = File(p.join(directory.path, 'snapshot_$stamp.db'));
    final escaped = snapshot.path.replaceAll("'", "''");
    await db.customStatement("VACUUM INTO '$escaped'");

    final databaseBytes = await snapshot.readAsBytes();
    if (databaseBytes.isEmpty) return;

    final createdAt = DateTime.now();
    final package = backupService.createPackage(
      databaseBytes: databaseBytes,
      createdAt: createdAt,
      summary: await backupService.getSummary(),
    );
    
    final output = File(
      p.join(directory.path, 'backup_bar_manager_auto_$stamp.gcz'),
    );
    await output.writeAsBytes(package, flush: true);
    
    // Update last automatic backup date
    await service.db.into(service.db.configuracoes).insertOnConflictUpdate(
      ConfiguracoesCompanion(
        chave: const Value('ultimo_backup_automatico'),
        valor: Value(createdAt.toUtc().toIso8601String()),
      ),
    );
    
    if (await snapshot.exists()) await snapshot.delete();
  } catch (_) {
    // Silently fail - automatic backup is best effort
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
            title: 'bar_manager',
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

      // Check and run automatic weekly backup
      await _checkAndRunWeeklyBackup(database);

      final service = DatabaseService(database);
      final establishmentNotifier = EstablishmentConfigNotifier();
      await establishmentNotifier.loadFromDb(service);

      final initialTheme = await _loadThemeFromDb(database);
      final initialComfortableView = await _loadComfortableViewFromDb(database);

      runApp(
        _DatabaseBootstrap(
          initialDatabase: database,
          initialTheme: initialTheme,
          initialComfortableView: initialComfortableView,
          logger: logger,
          establishmentNotifier: establishmentNotifier,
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
    required this.establishmentNotifier,
  });

  final AppDatabase initialDatabase;
  final ThemeMode initialTheme;
  final bool initialComfortableView;
  final Logger logger;
  final EstablishmentConfigNotifier establishmentNotifier;

  @override
  State<_DatabaseBootstrap> createState() => _DatabaseBootstrapState();
}

class _DatabaseBootstrapState extends State<_DatabaseBootstrap> {
  late AppDatabase _database;
  late ThemeMode _theme;
  late bool _comfortableView;
  late EstablishmentConfigNotifier _establishmentNotifier;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _database = widget.initialDatabase;
    _theme = widget.initialTheme;
    _comfortableView = widget.initialComfortableView;
    _establishmentNotifier = widget.establishmentNotifier;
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
          establishmentConfigProvider.overrideWith((ref) => _establishmentNotifier),
        ],
        child: const GestorCezinhaApp(),
      ),
    );
  }
}
