import 'dart:convert' show base64Decode, base64Encode;
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/shared/services/database_service.dart';

class EstablishmentConfig {
  final String name;
  final Uint8List? logoBytes;

  const EstablishmentConfig({
    this.name = 'Meu Estabelecimento',
    this.logoBytes,
  });

  EstablishmentConfig copyWith({String? name, Uint8List? logoBytes}) {
    return EstablishmentConfig(
      name: name ?? this.name,
      logoBytes: logoBytes ?? this.logoBytes,
    );
  }
}

class EstablishmentConfigNotifier extends StateNotifier<EstablishmentConfig> {
  EstablishmentConfigNotifier() : super(const EstablishmentConfig());

  Future<void> loadFromDb(DatabaseService service) async {
    try {
      final nameConfigs = await service.configuracoes
          .filter((f) => f.chave.equals('nome_estabelecimento'))
          .get();
      final logoConfigs = await service.configuracoes
          .filter((f) => f.chave.equals('logo_base64'))
          .get();

      String name = 'Meu Estabelecimento';
      Uint8List? logoBytes;

      if (nameConfigs.isNotEmpty) {
        name = nameConfigs.first.valor;
      }

      if (logoConfigs.isNotEmpty && logoConfigs.first.valor.isNotEmpty) {
        try {
          logoBytes = base64Decode(logoConfigs.first.valor);
        } catch (_) {}
      }

      state = EstablishmentConfig(name: name, logoBytes: logoBytes);
    } catch (_) {
      state = const EstablishmentConfig();
    }
  }

  Future<void> updateName(DatabaseService service, String newName) async {
    await service.db.into(service.db.configuracoes).insertOnConflictUpdate(
      ConfiguracoesCompanion(
        chave: const Value('nome_estabelecimento'),
        valor: Value(newName),
      ),
    );
    state = state.copyWith(name: newName);
  }

  Future<void> updateLogo(DatabaseService service, Uint8List? logoBytes) async {
    String? base64Logo;
    if (logoBytes != null) {
      base64Logo = base64Encode(logoBytes);
    }
    await service.db.into(service.db.configuracoes).insertOnConflictUpdate(
      ConfiguracoesCompanion(
        chave: const Value('logo_base64'),
        valor: Value(base64Logo ?? ''),
      ),
    );
    state = state.copyWith(logoBytes: logoBytes);
  }
}

final establishmentConfigProvider =
    StateNotifierProvider<EstablishmentConfigNotifier, EstablishmentConfig>((
  ref,
) {
  return EstablishmentConfigNotifier();
});