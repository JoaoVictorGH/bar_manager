import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:bar_manager/core/constants/enums.dart';
import 'package:flutter/foundation.dart';
import 'package:bar_manager/shared/services/database_service.dart';

class HistoricoService {
  final DatabaseService _db;

  HistoricoService(this._db);

  Future<void> registrar({
    required String entidade,
    int? entidadeId,
    required HistoricoAcao acao,
    Map<String, dynamic>? dadosAnteriores,
    Map<String, dynamic>? dadosNovos,
  }) async {
    try {
      await _db.historico.create(
        (c) => c(
          entidade: entidade,
          entidadeId:
              entidadeId != null ? Value(entidadeId) : const Value.absent(),
          acao: acao.value,
          dadosAnteriores: Value(
            dadosAnteriores != null ? jsonEncode(dadosAnteriores) : null,
          ),
          dadosNovos: Value(dadosNovos != null ? jsonEncode(dadosNovos) : null),
        ),
      );
    } catch (e) {
      debugPrint('HistoricoService: Erro ao registrar histÃ³rico: $e');
    }
  }
}

