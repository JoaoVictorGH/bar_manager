import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bar_manager/shared/services/database_service.dart';
import 'app_database_provider.dart';

final databaseServiceProvider = Provider<DatabaseService>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return DatabaseService(db);
});

