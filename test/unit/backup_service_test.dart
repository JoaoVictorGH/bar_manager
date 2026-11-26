import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/features/backup/data/backup_service.dart';
import 'package:bar_manager/shared/services/database_service.dart';

void main() {
  late AppDatabase database;
  late BackupService service;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    service = BackupService(DatabaseService(database));
  });

  tearDown(() => database.close());

  List<int> pacote({int? schema, String? checksum}) {
    final dbBytes = List<int>.filled(100, 0);
    dbBytes.setRange(0, 16, utf8.encode('SQLite format 3\x00'));
    final metadata = utf8.encode(
      jsonEncode({
        'format': 'gestor-cezinha-backup',
        'formatVersion': BackupService.formatVersion,
        'schemaVersion': schema ?? database.schemaVersion,
        'createdAt': '2026-08-03T12:00:00.000Z',
        'sha256': checksum ?? sha256.convert(dbBytes).toString(),
        'summary': {'produtos': 8, 'pedidos': 25},
      }),
    );
    return ZipEncoder().encode(
      Archive()
        ..addFile(ArchiveFile('metadata.json', metadata.length, metadata))
        ..addFile(ArchiveFile('bar_manager.db', dbBytes.length, dbBytes)),
    )!;
  }

  test('valida pacote versionado e lÃª o resumo', () {
    final info = service.validarPacoteBytes(pacote());

    expect(info.schemaVersion, database.schemaVersion);
    expect(info.summary['produtos'], 8);
    expect(info.summary['pedidos'], 25);
    expect(info.databaseSize, 100);
  });

  test('rejeita checksum ou schema incompatÃ­vel', () {
    expect(
      () => service.validarPacoteBytes(pacote(checksum: 'corrompido')),
      throwsFormatException,
    );
    expect(
      () => service.validarPacoteBytes(
        pacote(schema: database.schemaVersion + 1),
      ),
      throwsFormatException,
    );
  });

  test('aceita backup de schema mais antigo para migraÃ§Ã£o', () {
    final info = service.validarPacoteBytes(pacote(schema: 15));

    expect(info.schemaVersion, 15);
  });
}

