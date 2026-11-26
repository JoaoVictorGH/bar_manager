import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bar_manager/core/database/app_database_service_provider.dart';
import 'package:bar_manager/shared/services/historico_service.dart';

final historicoServiceProvider = Provider<HistoricoService>((ref) {
  return HistoricoService(ref.watch(databaseServiceProvider));
});

