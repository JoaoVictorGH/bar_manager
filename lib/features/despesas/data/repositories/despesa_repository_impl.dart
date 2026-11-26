import 'package:drift/drift.dart';
import 'package:bar_manager/core/constants/enums.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/shared/services/database_service.dart';
import 'package:bar_manager/shared/services/failure.dart';
import 'package:bar_manager/shared/services/historico_service.dart';
import 'package:bar_manager/features/despesas/domain/repositories/despesa_repository.dart';
import 'package:bar_manager/core/utils/money.dart';

class DespesaRepositoryImpl implements DespesaRepository {
  final DatabaseService _db;
  final HistoricoService? _historico;

  DespesaRepositoryImpl(this._db, [this._historico]);

  Future<String> _resolverDiaOperacional(String data) async {
    final instante = DateTime.tryParse(data);
    if (instante == null || data.length < 10) {
      throw const ValidationFailure('A data da despesa Ã© invÃ¡lida.');
    }
    final rows =
        await _db.db
            .customSelect(
              '''
          SELECT data_abertura
          FROM caixa
          WHERE data_abertura <= ?
            AND (data_fechamento IS NULL OR data_fechamento >= ?)
          ORDER BY data_abertura DESC
          LIMIT 1
          ''',
              variables: [Variable.withString(data), Variable.withString(data)],
            )
            .get();
    return rows.isNotEmpty
        ? rows.first.read<String>('data_abertura').substring(0, 10)
        : data.substring(0, 10);
  }

  Future<void> _validarDiaEditavel(String diaOperacional) async {
    final encerrados =
        await _db.db
            .customSelect(
              '''
              SELECT COUNT(*) AS total
              FROM caixa
              WHERE status = 'fechado'
                AND SUBSTR(data_abertura, 1, 10) = ?
              ''',
              variables: [Variable.withString(diaOperacional)],
            )
            .getSingle();
    if (encerrados.read<int>('total') > 0) {
      throw const ValidationFailure(
        'Este dia jÃ¡ foi encerrado e suas despesas nÃ£o podem mais ser alteradas.',
      );
    }
  }

  @override
  Future<List<Despesa>> getDespesas() async {
    try {
      return await _db.despesas.get();
    } catch (e) {
      throw DatabaseFailure('Erro ao buscar despesas', exception: e);
    }
  }

  @override
  Future<List<Despesa>> getDespesasByDate(String data) async {
    try {
      return await _db.despesas
          .filter((f) => f.diaOperacional.equals(data))
          .get();
    } catch (e) {
      throw DatabaseFailure('Erro ao buscar despesas por data', exception: e);
    }
  }

  @override
  Future<List<Despesa>> getDespesasByPeriod(
    String dataInicio,
    String dataFim,
  ) async {
    try {
      final result =
          await _db.db
              .customSelect(
                'SELECT * FROM despesas '
                'WHERE dia_operacional >= ? AND dia_operacional <= ? '
                'ORDER BY data ASC',
                variables: [
                  Variable.withString(dataInicio),
                  Variable.withString(dataFim),
                ],
              )
              .get();
      return result
          .map(
            (row) => Despesa(
              id: row.data['id'] as int,
              data: row.data['data'] as String,
              diaOperacional: row.data['dia_operacional'] as String,
              tipo: row.data['tipo'] as String,
              descricao: row.data['descricao'] as String,
              valor: (row.data['valor'] as num).toDouble(),
              insumoId: row.data['insumo_id'] as int?,
              observacoes: row.data['observacoes'] as String?,
              createdAt: row.read<DateTime>('created_at'),
              updatedAt: row.read<DateTime?>('updated_at'),
            ),
          )
          .toList();
    } catch (e) {
      throw DatabaseFailure(
        'Erro ao buscar despesas por perÃ­odo',
        exception: e,
      );
    }
  }

  @override
  Future<Despesa?> getDespesaById(int id) async {
    try {
      final result = await _db.despesas.filter((f) => f.id.equals(id)).get();
      return result.isNotEmpty ? result.first : null;
    } catch (e) {
      throw DatabaseFailure('Erro ao buscar despesa', exception: e);
    }
  }

  @override
  Future<Despesa> createDespesa({
    required String data,
    required String tipo,
    required String descricao,
    required double valor,
    int? insumoId,
    String? observacoes,
  }) async {
    try {
      if (descricao.trim().isEmpty) {
        throw const ValidationFailure('Informe a descriÃ§Ã£o da despesa.');
      }
      if (tipo != DespesaTipo.fixa.value &&
          tipo != DespesaTipo.variavel.value) {
        throw const ValidationFailure('O tipo da despesa Ã© invÃ¡lido.');
      }
      if (!valor.isFinite || valor <= 0) {
        throw const ValidationFailure(
          'O valor da despesa deve ser maior que zero.',
        );
      }
      final diaOperacional = await _resolverDiaOperacional(data);
      await _validarDiaEditavel(diaOperacional);
      final id = await _db.despesas.create(
        (c) => c(
          data: data,
          diaOperacional: Value(diaOperacional),
          tipo: tipo,
          descricao: descricao,
          valor: Money.normalize(valor),
          insumoId: insumoId != null ? Value(insumoId) : const Value.absent(),
          observacoes: Value(observacoes),
        ),
      );

      await _historico?.registrar(
        entidade: 'Despesa',
        entidadeId: id,
        acao: HistoricoAcao.criar,
        dadosNovos: {
          'data': data,
          'tipo': tipo,
          'descricao': descricao,
          'valor': valor,
        },
      );

      final result = await _db.despesas.filter((f) => f.id.equals(id)).get();
      return result.first;
    } on Failure {
      rethrow;
    } catch (e) {
      throw DatabaseFailure('Erro ao criar despesa', exception: e);
    }
  }

  @override
  Future<Despesa> updateDespesa(
    int id, {
    String? data,
    String? tipo,
    String? descricao,
    double? valor,
    int? insumoId,
    String? observacoes,
  }) async {
    try {
      final atuais = await _db.despesas.filter((f) => f.id.equals(id)).get();
      if (atuais.isEmpty) throw const NotFoundFailure('Despesa nÃ£o encontrada');
      await _validarDiaEditavel(atuais.first.diaOperacional);
      if (descricao != null && descricao.trim().isEmpty) {
        throw const ValidationFailure('Informe a descriÃ§Ã£o da despesa.');
      }
      if (tipo != null &&
          tipo != DespesaTipo.fixa.value &&
          tipo != DespesaTipo.variavel.value) {
        throw const ValidationFailure('O tipo da despesa Ã© invÃ¡lido.');
      }
      if (valor != null && (!valor.isFinite || valor <= 0)) {
        throw const ValidationFailure(
          'O valor da despesa deve ser maior que zero.',
        );
      }
      final diaOperacional =
          data == null ? null : await _resolverDiaOperacional(data);
      if (diaOperacional != null) await _validarDiaEditavel(diaOperacional);
      await _db.despesas
          .filter((f) => f.id.equals(id))
          .update(
            (c) => c(
              data: data != null ? Value(data) : const Value.absent(),
              diaOperacional:
                  diaOperacional != null
                      ? Value(diaOperacional)
                      : const Value.absent(),
              tipo: tipo != null ? Value(tipo) : const Value.absent(),
              descricao:
                  descricao != null ? Value(descricao) : const Value.absent(),
              valor:
                  valor != null
                      ? Value(Money.normalize(valor))
                      : const Value.absent(),
              insumoId:
                  insumoId != null ? Value(insumoId) : const Value.absent(),
              observacoes:
                  observacoes != null
                      ? Value(observacoes)
                      : const Value.absent(),
              updatedAt: Value(DateTime.now()),
            ),
          );
      final result = await _db.despesas.filter((f) => f.id.equals(id)).get();
      if (result.isEmpty) throw NotFoundFailure('Despesa nÃ£o encontrada');
      return result.first;
    } on Failure {
      rethrow;
    } catch (e) {
      throw DatabaseFailure('Erro ao atualizar despesa', exception: e);
    }
  }

  @override
  Future<void> deleteDespesa(int id) async {
    try {
      final atuais = await _db.despesas.filter((f) => f.id.equals(id)).get();
      if (atuais.isEmpty) throw const NotFoundFailure('Despesa nÃ£o encontrada');
      await _validarDiaEditavel(atuais.first.diaOperacional);
      await _historico?.registrar(
        entidade: 'Despesa',
        entidadeId: id,
        acao: HistoricoAcao.deletar,
      );
      final deleted =
          await _db.despesas.filter((f) => f.id.equals(id)).delete();
      if (deleted == 0) throw NotFoundFailure('Despesa nÃ£o encontrada');
    } on Failure {
      rethrow;
    } catch (e) {
      throw DatabaseFailure('Erro ao deletar despesa', exception: e);
    }
  }

  @override
  Future<double> getTotalDespesasByDate(String data) async {
    try {
      final result =
          await _db.db
              .customSelect(
                'SELECT COALESCE(SUM(valor), 0) as total '
                'FROM despesas WHERE dia_operacional = ?',
                variables: [Variable.withString(data)],
              )
              .get();
      return (result.first.data['total'] as num?)?.toDouble() ?? 0.0;
    } catch (e) {
      throw DatabaseFailure('Erro ao calcular despesas do dia', exception: e);
    }
  }

  @override
  Future<double> getTotalDespesasByPeriod(
    String dataInicio,
    String dataFim,
  ) async {
    try {
      final result =
          await _db.db
              .customSelect(
                'SELECT COALESCE(SUM(valor), 0) as total FROM despesas '
                'WHERE dia_operacional >= ? AND dia_operacional <= ?',
                variables: [
                  Variable.withString(dataInicio),
                  Variable.withString(dataFim),
                ],
              )
              .get();
      return (result.first.data['total'] as num?)?.toDouble() ?? 0.0;
    } catch (e) {
      throw DatabaseFailure(
        'Erro ao calcular despesas do perÃ­odo',
        exception: e,
      );
    }
  }
}

