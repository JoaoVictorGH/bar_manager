import 'dart:io';

import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bar_manager/core/design/design_system.dart';
import 'package:bar_manager/core/design/responsive_layout.dart';
import 'package:bar_manager/shared/widgets/components/components.dart';
import 'package:bar_manager/shared/widgets/app_shell.dart';
import 'package:bar_manager/core/utils/date_utils.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:bar_manager/core/database/app_database_service_provider.dart';
import 'package:bar_manager/core/database/app_database_reload_scope.dart';
import 'package:bar_manager/features/backup/data/backup_service.dart';
import 'package:bar_manager/shared/services/database_service.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/features/dashboard/presentation/controllers/dashboard_controller.dart';

final backupServiceProvider = Provider<BackupService>((ref) {
  return BackupService(ref.read(databaseServiceProvider));
});

class BackupPage extends ConsumerStatefulWidget {
  const BackupPage({super.key});

  @override
  ConsumerState<BackupPage> createState() => _BackupPageState();
}

class _BackupPageState extends ConsumerState<BackupPage> {
  bool _isExporting = false;
  bool _isImporting = false;
  bool _isManualBackup = false;

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  Future<void> _exportBackup() async {
    setState(() => _isExporting = true);
    try {
      await ref.read(backupServiceProvider).exportarECompartilhar();
      ref.invalidate(backupPendenteProvider);
      if (mounted) {
        AnimatedSnackBar.show(
          context: context,
          message: 'Backup validado e pronto para compartilhar.',
          icon: Icons.check_rounded,
          color: AppColors.success,
        );
        setState(() {});
      }
    } catch (e) {
      if (mounted) {
        AnimatedSnackBar.show(
          context: context,
          message: 'Erro ao exportar: $e',
          icon: Icons.error_outline_rounded,
          color: AppColors.error,
        );
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  Future<void> _runManualBackup() async {
    setState(() => _isManualBackup = true);
    try {
      final backupService = ref.read(backupServiceProvider);
      final directory = await getApplicationDocumentsDirectory();
      final stamp = DateTime.now().toUtc().toIso8601String().replaceAll(':', '-');
      final snapshot = File(p.join(directory.path, 'snapshot_$stamp.db'));
      final escaped = snapshot.path.replaceAll("'", "''");
      await backupService.database.db.customStatement("VACUUM INTO '$escaped'");

      final databaseBytes = await snapshot.readAsBytes();
      if (databaseBytes.isEmpty) {
        throw 'Falha ao criar snapshot do banco.';
      }

      final createdAt = DateTime.now();
      final package = backupService.createPackage(
        databaseBytes: databaseBytes,
        createdAt: createdAt,
        summary: await backupService.getSummary(),
      );
      
      final output = File(
        p.join(directory.path, 'backup_bar_manager_$stamp.gcz'),
      );
      await output.writeAsBytes(package, flush: true);
      
      // Update last manual backup date
      await backupService.database.db
          .into(backupService.database.db.configuracoes)
          .insertOnConflictUpdate(
            ConfiguracoesCompanion(
              chave: const Value('ultimo_backup_manual'),
              valor: Value(createdAt.toUtc().toIso8601String()),
            ),
          );
      
      ref.invalidate(backupPendenteProvider);
      if (mounted) {
        AnimatedSnackBar.show(
          context: context,
          message: 'Backup manual criado com sucesso.',
          icon: Icons.check_rounded,
          color: AppColors.success,
        );
        setState(() {});
      }
      
      if (await snapshot.exists()) await snapshot.delete();
    } catch (e) {
      if (mounted) {
        AnimatedSnackBar.show(
          context: context,
          message: 'Erro ao criar backup manual: $e',
          icon: Icons.error_outline_rounded,
          color: AppColors.error,
        );
      }
    } finally {
      if (mounted) setState(() => _isManualBackup = false);
    }
  }

  Future<void> _importBackup() async {
    BackupInfo? info;
    try {
      info =
          await ref.read(backupServiceProvider).selecionarEValidar();
    } catch (e) {
      if (mounted) {
        AnimatedSnackBar.show(
          context: context,
          message: 'Arquivo invÃ¡lido ou corrompido: $e',
          icon: Icons.error_outline_rounded,
          color: AppColors.error,
        );
      }
      return;
    }
    if (info == null || !mounted) return;
    final resumo = _formatBackupSummary(info);
    final confirm = await PremiumDialog.show(
      context: context,
      title: 'Restaurar backup validado',
      message:
          'Backup de ${AppDateUtils.formatDateTimeBR(info.createdAt)} â€¢ '
          'versÃ£o ${info.schemaVersion} â€¢ ${_formatFileSize(info.databaseSize)}. '
          '$resumo'
          'Uma cÃ³pia dos dados atuais serÃ¡ criada antes da substituiÃ§Ã£o. '
          'A restauraÃ§Ã£o substituirÃ¡ integralmente o banco atual.',
      confirmLabel: 'Restaurar',
      icon: Icons.warning_rounded,
      confirmColor: AppColors.error,
      isDanger: true,
    );
    if (confirm != true || !mounted) return;
    final reloadDatabase = AppDatabaseReloadScope.of(context).reloadDatabase;
    setState(() => _isImporting = true);
    try {
      await ref.read(backupServiceProvider).restaurar(info);
      if (mounted) {
        AnimatedSnackBar.show(
          context: context,
          message: 'Dados restaurados. Atualizando o aplicativoâ€¦',
          icon: Icons.check_rounded,
          color: AppColors.success,
        );
      }
      await reloadDatabase();
    } catch (e) {
      try {
        await reloadDatabase();
      } catch (_) {}
      if (mounted) {
        AnimatedSnackBar.show(
          context: context,
          message: 'Erro ao restaurar: $e',
          icon: Icons.error_outline_rounded,
          color: AppColors.error,
        );
      }
    } finally {
      if (mounted) setState(() => _isImporting = false);
    }
  }

  String _formatBackupSummary(BackupInfo info) {
    if (info.summary.isEmpty) return '';
    final partes = <String>[];
    void add(String chave, String label) {
      final valor = info.summary[chave];
      if (valor != null) partes.add('$valor $label');
    }

    add('produtos', 'produtos');
    add('insumos', 'insumos');
    add('pedidos', 'pedidos');
    return partes.isEmpty ? '' : '${partes.join(' â€¢ ')}. ';
  }

Future<void> _deleteBackups() async {
    final confirm = await PremiumDialog.show(
      context: context,
      title: 'Limpar Backups',
      message: 'Deseja excluir todos os arquivos de backup?',
      confirmLabel: 'Limpar',
      icon: Icons.delete_sweep_rounded,
      confirmColor: AppColors.error,
      isDanger: true,
    );
    if (confirm != true || !mounted) return;

    try {
      final backupDir = await getApplicationDocumentsDirectory();
      int count = 0;
      for (final f in Directory(backupDir.path).listSync()) {
        if (f is File &&
            p.basename(f.path).startsWith('backup_bar_manager') &&
            p.basename(f.path).endsWith('.gcz')) {
          await f.delete();
          count++;
        }
      }
      if (mounted) {
        AnimatedSnackBar.show(
          context: context,
          message: '$count backup(s) excluÃ­do(s)',
          icon: Icons.check_rounded,
          color: AppColors.success,
        );
        setState(() {});
      }
    } catch (e) {
      if (mounted) {
        AnimatedSnackBar.show(
          context: context,
          message: '$e',
          icon: Icons.error_outline_rounded,
          color: AppColors.error,
        );
      }
    }
  }

  Future<String?> _lastAutoBackupDate() async {
    try {
      final service = ref.read(databaseServiceProvider);
      final configs = await service.configuracoes
          .filter((f) => f.chave.equals('ultimo_backup_automatico'))
          .get();
      if (configs.isNotEmpty) {
        final date = DateTime.tryParse(configs.first.valor);
        if (date != null) {
          return '${AppDateUtils.formatDateTimeBR(date.toLocal())} (automÃ¡tico)';
        }
      }
    } catch (_) {}
    return null;
  }

  Future<String?> _lastManualBackupDate() async {
    try {
      final service = ref.read(databaseServiceProvider);
      final configs = await service.configuracoes
          .filter((f) => f.chave.equals('ultimo_backup_manual'))
          .get();
      if (configs.isNotEmpty) {
        final date = DateTime.tryParse(configs.first.valor);
        if (date != null) {
          return '${AppDateUtils.formatDateTimeBR(date.toLocal())} (manual)';
        }
      }
    } catch (_) {}
    return null;
  }

  Future<bool> _isAutoBackupEnabled() async {
    try {
      final service = ref.read(databaseServiceProvider);
      final configs = await service.configuracoes
          .filter((f) => f.chave.equals('backup_automatico_semanal'))
          .get();
      return configs.isNotEmpty && configs.first.valor == 'true';
    } catch (_) {
      return true;
    }
  }

  Future<int> _countBackups() async {
    try {
      final backupDir = await getApplicationDocumentsDirectory();
      return Directory(backupDir.path)
          .listSync()
          .whereType<File>()
          .where(
            (f) =>
                p.basename(f.path).startsWith('backup_bar_manager') &&
                p.basename(f.path).endsWith('.gcz'),
          )
          .length;
    } catch (_) {
      return 0;
    }
  }

  Future<String?> _lastBackupDate() async {
    try {
      final backupDir = await getApplicationDocumentsDirectory();
      final files =
          Directory(backupDir.path)
              .listSync()
              .whereType<File>()
              .where(
                (f) =>
                    p.basename(f.path).startsWith('backup_bar_manager') &&
                    p.basename(f.path).endsWith('.gcz'),
              )
              .toList()
            ..sort(
              (a, b) => b.lastModifiedSync().compareTo(a.lastModifiedSync()),
            );
      final size = files.isNotEmpty ? files.first.lengthSync() : 0;
      if (files.isEmpty) return null;
      final date = files.first.lastModifiedSync();
      return '${AppDateUtils.formatDateTimeBR(date)} (${_formatFileSize(size)})';
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      title: 'Backup',
      body: FutureBuilder<int>(
        future: _countBackups(),
        builder: (context, countSnapshot) {
          final backupCount = countSnapshot.data ?? 0;
          return FutureBuilder<String?>(
            future: _lastBackupDate(),
            builder: (context, dateSnapshot) {
              final lastDate = dateSnapshot.data;

              return FutureBuilder<bool>(
                future: _isAutoBackupEnabled(),
                builder: (context, autoEnabledSnapshot) {
                  final autoEnabled = autoEnabledSnapshot.data ?? true;
                  return FutureBuilder<String?>(
                    future: _lastAutoBackupDate(),
                    builder: (context, autoDateSnapshot) {
                      final lastAutoDate = autoDateSnapshot.data;
                      return FutureBuilder<String?>(
                        future: _lastManualBackupDate(),
                        builder: (context, manualDateSnapshot) {
                          final lastManualDate = manualDateSnapshot.data;

                          return ListView(
                            padding: EdgeInsets.all(context.responsivePadding),
                            children: [
                              _buildBackupInfoCard(lastDate, backupCount),
                              if (autoEnabled) ...[
                                const SizedBox(height: AppSpacing.lg),
                                _buildAutoBackupCard(lastAutoDate),
                              ],
                              const SizedBox(height: AppSpacing.lg),
                              Text(
                                'Exporte uma cÃ³pia para outro aparelho, crie um backup manual ou restaure todos os dados de um arquivo validado.',
                                style: context.typography.bodySmall,
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              _buildActionsSection(backupCount, lastManualDate),
                              const SizedBox(height: AppSpacing.huge),
                            ],
                          );
                        },
                      );
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildBackupInfoCard(String? lastDate, int backupCount) {
    return PremiumCard(
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.moduleRelatorios.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(AppRadius.smallWidget),
            ),
            child: const Icon(
              Icons.backup_rounded,
              size: 28,
              color: AppColors.moduleRelatorios,
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Ãšltimo Backup', style: AppTypography.titleLarge),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  lastDate ?? 'Nenhum backup realizado',
                  style: AppTypography.bodySmall,
                ),
                const SizedBox(height: AppSpacing.xs),
                StatusBadge(
                  type: backupCount > 0 ? StatusType.ativo : StatusType.inativo,
                  customLabel:
                      backupCount > 0
                          ? '$backupCount arquivo(s)'
                          : 'Sem backups',
                  customColor:
                      backupCount > 0
                          ? AppColors.success
                          : AppColors.textTertiary,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAutoBackupCard(String? lastAutoDate) {
    return PremiumCard(
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(AppRadius.smallWidget),
            ),
            child: const Icon(
              Icons.schedule_rounded,
              size: 28,
              color: AppColors.success,
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('Backup AutomÃ¡tico Semanal', style: AppTypography.titleLarge),
                    const SizedBox(width: AppSpacing.sm),
                    StatusBadge(
                      type: StatusType.ativo,
                      customLabel: 'Ativado',
                      customColor: AppColors.success,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  lastAutoDate ?? 'Ainda nÃ£o executado (executa apÃ³s 1 semana)',
                  style: AppTypography.bodySmall,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Ocorre automaticamente em segundo plano a cada 7 dias.',
                  style: AppTypography.bodySmall.copyWith(
                    color: context.themeTextTertiary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionsSection(int backupCount, String? lastManualDate) {
    return Column(
      children: [
        PremiumButton(
          label: 'Exportar e compartilhar',
          icon: Icons.ios_share_rounded,
          isLoading: _isExporting,
          isDisabled: _isExporting,
          onPressed: _exportBackup,
        ),
        const SizedBox(height: AppSpacing.md),
        PremiumButton(
          label: 'Importar de um arquivo',
          icon: Icons.file_open_rounded,
          variant: PremiumButtonVariant.secondary,
          isLoading: _isImporting,
          isDisabled: _isImporting,
          onPressed: _importBackup,
        ),
        const SizedBox(height: AppSpacing.md),
        PremiumButton(
          label: 'Criar backup manual',
          icon: Icons.backup_rounded,
          variant: PremiumButtonVariant.primary,
          isLoading: _isManualBackup,
          isDisabled: _isManualBackup,
          onPressed: _runManualBackup,
        ),
        if (lastManualDate != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Ãšltimo manual: $lastManualDate',
            style: AppTypography.bodySmall.copyWith(
              color: context.themeTextTertiary,
            ),
          ),
        ],
        if (backupCount > 0) ...[
          const SizedBox(height: AppSpacing.md),
          PremiumButton(
            label: 'Limpar Backups',
            icon: Icons.delete_sweep_rounded,
            variant: PremiumButtonVariant.danger,
            onPressed: _deleteBackups,
          ),
        ],
      ],
    );
  }
}

