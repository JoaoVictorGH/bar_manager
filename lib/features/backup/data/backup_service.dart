import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:crypto/crypto.dart';
import 'package:drift/native.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'package:bar_manager/shared/services/database_service.dart';
import 'package:bar_manager/shared/services/failure.dart';
import 'package:bar_manager/core/database/app_database.dart';

class BackupInfo {
  const BackupInfo({
    required this.createdAt,
    required this.schemaVersion,
    required this.databaseBytes,
    this.summary = const {},
  });

  final DateTime createdAt;
  final int schemaVersion;
  final List<int> databaseBytes;
  final Map<String, int> summary;

  int get databaseSize => databaseBytes.length;
}

class BackupService {
  BackupService(this._database);

  static const formatVersion = 1;
  static const _maxBackupBytes = 1024 * 1024 * 1024;
  final DatabaseService _database;

  DatabaseService get database => _database;

  Future<Map<String, int>> getSummary() async {
    final resultados = await Future.wait([
      _database.produtos.get(),
      _database.categorias.get(),
      _database.insumos.get(),
      _database.pedidos.get(),
      _database.estoque.get(),
      _database.relatorios.get(),
    ]);
    return {
      'produtos': resultados[0].length,
      'categorias': resultados[1].length,
      'insumos': resultados[2].length,
      'pedidos': resultados[3].length,
      'estoques': resultados[4].length,
      'relatorios': resultados[5].length,
    };
  }

  List<int> createPackage({
    required List<int> databaseBytes,
    required DateTime createdAt,
    required Map<String, int> summary,
  }) {
    final metadata = utf8.encode(
      jsonEncode({
        'format': 'bar-manager-backup',
        'formatVersion': formatVersion,
        'schemaVersion': _database.db.schemaVersion,
        'createdAt': createdAt.toUtc().toIso8601String(),
        'sha256': sha256.convert(databaseBytes).toString(),
        'summary': summary,
      }),
    );
    final archive =
        Archive()
          ..addFile(ArchiveFile('metadata.json', metadata.length, metadata))
          ..addFile(
            ArchiveFile(
              'bar_manager.db',
              databaseBytes.length,
              databaseBytes,
            ),
          );
    final package = ZipEncoder().encode(archive);
    if (package == null) {
      throw DatabaseFailure('NÃ£o foi possÃ­vel gerar o pacote de backup.');
    }
    return package;
  }

  void _validarAssinaturaSqlite(List<int> bytes) {
    const assinatura = [
      0x53,
      0x51,
      0x4C,
      0x69,
      0x74,
      0x65,
      0x20,
      0x66,
      0x6F,
      0x72,
      0x6D,
      0x61,
      0x74,
      0x20,
      0x33,
      0x00,
    ];
    if (bytes.length < 100 ||
        bytes.length > _maxBackupBytes ||
        !List.generate(
          assinatura.length,
          (index) => bytes[index] == assinatura[index],
        ).every((valor) => valor)) {
      throw const FormatException('O conteÃºdo nÃ£o Ã© um banco SQLite vÃ¡lido.');
    }
  }

  Future<void> _validarIntegridadeBanco(File arquivo) async {
    final banco = AppDatabase(NativeDatabase(arquivo));
    try {
      final resultado =
          await banco.customSelect('PRAGMA integrity_check').get();
      final integro =
          resultado.length == 1 &&
          resultado.single.data.values.single.toString().toLowerCase() == 'ok';
      if (!integro) {
        throw const FormatException(
          'O banco do backup estÃ¡ corrompido e nÃ£o pode ser restaurado.',
        );
      }
      final referenciasInvalidas =
          await banco.customSelect('PRAGMA foreign_key_check').get();
      if (referenciasInvalidas.isNotEmpty) {
        throw const FormatException(
          'O backup possui relaÃ§Ãµes incompletas entre os dados.',
        );
      }

      final tabelas =
          (await banco
                  .customSelect(
                    "SELECT name FROM sqlite_master WHERE type = 'table'",
                  )
                  .get())
              .map((linha) => linha.read<String>('name'))
              .toSet();
      const obrigatorias = {
        'categorias',
        'produtos',
        'estoque',
        'cardapios',
        'pedidos',
        'caixa',
        'insumos',
        'despesas',
      };
      if (!tabelas.containsAll(obrigatorias)) {
        throw const FormatException(
          'O backup nÃ£o possui todas as informaÃ§Ãµes obrigatÃ³rias.',
        );
      }
    } on FormatException {
      rethrow;
    } catch (error) {
      throw FormatException('Falha ao verificar o banco do backup: $error');
    } finally {
      await banco.close();
    }
  }

  Future<File> exportarECompartilhar() async {
    final directory = await getApplicationDocumentsDirectory();
    final stamp = DateTime.now().toUtc().toIso8601String().replaceAll(':', '-');
    final snapshot = File(p.join(directory.path, 'snapshot_$stamp.db'));
    final escaped = snapshot.path.replaceAll("'", "''");
    await _database.db.customStatement("VACUUM INTO '$escaped'");

try {
      final databaseBytes = await snapshot.readAsBytes();
      _validarAssinaturaSqlite(databaseBytes);
      final criadoEm = DateTime.now();
      final package = createPackage(
        databaseBytes: databaseBytes,
        createdAt: criadoEm,
        summary: await getSummary(),
      );
      final output = File(
        p.join(directory.path, 'backup_bar_manager_$stamp.gcz'),
      );
      await output.writeAsBytes(package, flush: true);
      await _database.db
.into(_database.db.configuracoes)
          .insertOnConflictUpdate(
            ConfiguracoesCompanion.insert(
              chave: 'ultimo_backup_compartilhavel',
              valor: DateTime.now().toUtc().toIso8601String(),
            ),
          );
      final establishmentName = await _getEstablishmentName();
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(output.path)],
          subject: 'Backup $establishmentName',
          text: 'Backup completo de $establishmentName.',
        ),
      );
      return output;
    } finally {
      if (await snapshot.exists()) await snapshot.delete();
    }
  }

  Future<String> _getEstablishmentName() async {
    try {
      final configs = await _database.configuracoes
          .filter((f) => f.chave.equals('nome_estabelecimento'))
          .get();
      if (configs.isNotEmpty) {
        return configs.first.valor;
      }
    } catch (_) {}
    return 'Meu Estabelecimento';
  }

  Future<BackupInfo?> selecionarEValidar() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['gcz'],
      withData: true,
    );
    final selecionado = result?.files.single;
    final bytes =
        selecionado?.bytes ??
        (selecionado?.path == null
            ? null
            : await File(selecionado!.path!).readAsBytes());
    if (bytes == null) return null;
    if (bytes.length > _maxBackupBytes) {
      throw const FormatException('O arquivo de backup Ã© grande demais.');
    }

    return validarPacoteBytes(bytes);
  }

  BackupInfo validarPacoteBytes(List<int> bytes) {
    try {
      final archive = ZipDecoder().decodeBytes(bytes);
      final metadataFile = archive.findFile('metadata.json');
      final databaseFile = archive.findFile('bar_manager.db');
      if (metadataFile == null || databaseFile == null) {
        throw const FormatException('ConteÃºdo obrigatÃ³rio ausente.');
      }
      final metadata =
          jsonDecode(utf8.decode(metadataFile.content as List<int>))
              as Map<String, dynamic>;
      final databaseBytes = databaseFile.content as List<int>;
      _validarAssinaturaSqlite(databaseBytes);
      if (metadata['format'] != 'gestor-cezinha-backup' ||
          metadata['formatVersion'] != formatVersion ||
          metadata['sha256'] != sha256.convert(databaseBytes).toString()) {
        throw const FormatException('VersÃ£o ou checksum invÃ¡lido.');
      }
      final backupSchema = metadata['schemaVersion'] as int?;
      if (backupSchema == null || backupSchema > _database.db.schemaVersion) {
        throw const FormatException(
          'Este backup foi feito em uma versÃ£o mais nova do aplicativo e '
          'nÃ£o pode ser aberto nesta versÃ£o. Atualize o aplicativo e tente '
          'novamente.',
        );
      }
      final rawSummary = metadata['summary'];
      final summary = <String, int>{};
      if (rawSummary is Map) {
        for (final entry in rawSummary.entries) {
          final valor = entry.value;
          if (valor is num) summary[entry.key.toString()] = valor.toInt();
        }
      }
      return BackupInfo(
        createdAt: DateTime.parse(metadata['createdAt'] as String).toLocal(),
        schemaVersion: metadata['schemaVersion'] as int,
        databaseBytes: databaseBytes,
        summary: summary,
      );
    } on FormatException {
      rethrow;
    } catch (e) {
      throw FormatException('Pacote de backup invÃ¡lido: $e');
    }
  }

  Future<void> restaurar(BackupInfo info) async {
    final directory = await getApplicationDocumentsDirectory();
    final current = File(p.join(directory.path, AppDatabase.databaseFileName));
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final snapshot = File(p.join(directory.path, 'pre_restore_$stamp.db'));
    final recoveryPackage = File(
      p.join(directory.path, 'backup_bar_manager_pre_restore_$stamp.gcz'),
    );
    final pending = File(p.join(directory.path, 'restore_pending_$stamp.db'));
    final previous = File(p.join(directory.path, 'restore_previous_$stamp.db'));
    _validarAssinaturaSqlite(info.databaseBytes);

    try {
      await pending.writeAsBytes(info.databaseBytes, flush: true);
      await _validarIntegridadeBanco(pending);

      if (await current.exists()) {
        final escaped = snapshot.path.replaceAll("'", "''");
        await _database.db.customStatement("VACUUM INTO '$escaped'");
        final snapshotBytes = await snapshot.readAsBytes();
await recoveryPackage.writeAsBytes(
          createPackage(
            databaseBytes: snapshotBytes,
            createdAt: DateTime.now(),
            summary: await getSummary(),
          ),
          flush: true,
        );
      }
      await _database.db.close();

      // Arquivos auxiliares pertencem Ã  conexÃ£o antiga. Mesmo apÃ³s o close,
      // algumas versÃµes do SQLite/Android podem mantÃª-los no diretÃ³rio; eles
      // nunca devem ser reutilizados com o banco que acabou de ser restaurado.
      for (final suffix in const ['-wal', '-shm', '-journal']) {
        final sidecar = File('${current.path}$suffix');
        if (await sidecar.exists()) await sidecar.delete();
      }

      if (await current.exists()) await current.rename(previous.path);
      try {
        await pending.rename(current.path);
        if (await previous.exists()) await previous.delete();
      } catch (_) {
        if (await current.exists()) await current.delete();
        if (await previous.exists()) await previous.rename(current.path);
        rethrow;
      }
    } finally {
      if (await snapshot.exists()) await snapshot.delete();
      if (await pending.exists()) await pending.delete();
    }
  }
}

