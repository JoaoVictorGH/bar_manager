import 'package:bar_manager/core/database/app_database.dart';

abstract class InsumoRepository {
  Future<List<Insumo>> getInsumos();
  Future<List<Insumo>> getInsumosAtivos();
  Future<Insumo?> getInsumoById(int id);
  Future<Insumo> createInsumo({
    required String nome,
    required String unidade,
    double precoAtual = 0,
    String? descricao,
    String responsavel = 'EC',
  });
  Future<Insumo> updateInsumo(
    int id, {
    String? nome,
    String? unidade,
    double? precoAtual,
    String? descricao,
    String? responsavel,
    bool? ativo,
  });
  Future<void> deleteInsumo(int id);
}

