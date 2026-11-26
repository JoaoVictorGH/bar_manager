import 'package:bar_manager/core/database/app_database.dart';

abstract class DespesaRepository {
  Future<List<Despesa>> getDespesas();
  Future<List<Despesa>> getDespesasByDate(String data);
  Future<List<Despesa>> getDespesasByPeriod(String dataInicio, String dataFim);
  Future<Despesa?> getDespesaById(int id);
  Future<Despesa> createDespesa({
    required String data,
    required String tipo,
    required String descricao,
    required double valor,
    int? insumoId,
    String? observacoes,
  });
  Future<Despesa> updateDespesa(
    int id, {
    String? data,
    String? tipo,
    String? descricao,
    double? valor,
    int? insumoId,
    String? observacoes,
  });
  Future<void> deleteDespesa(int id);
  Future<double> getTotalDespesasByDate(String data);
  Future<double> getTotalDespesasByPeriod(String dataInicio, String dataFim);
}

