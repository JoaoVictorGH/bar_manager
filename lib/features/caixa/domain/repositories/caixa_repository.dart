import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/features/caixa/domain/entities/caixa_resumo.dart';

abstract class CaixaRepository {
  Future<List<CaixaData>> getCaixas();
  Future<CaixaData?> getCaixaAberto();
  Future<CaixaResumo> getResumoAtual(int caixaId);
  Future<CaixaData> abrirCaixa(String dataAbertura, double saldoInicial);
  Future<CaixaData> fecharCaixa(
    int caixaId,
    String dataFechamento,
    double saldoFinal,
    double receitaEc,
    double receitaM,
    double receitaTotal,
    int pedidosFinalizados,
    int pedidosCancelados,
    String? observacoes, {
    double? dinheiroContado,
  });
}

