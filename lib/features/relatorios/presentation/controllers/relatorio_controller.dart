import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart';
import 'package:bar_manager/core/constants/enums.dart';
import 'package:bar_manager/core/database/app_database_service_provider.dart';
import 'package:bar_manager/features/relatorios/data/repositories/relatorio_repository_impl.dart';
import 'package:bar_manager/features/relatorios/domain/repositories/relatorio_repository.dart';
import 'package:bar_manager/shared/services/database_service.dart';
import 'package:bar_manager/core/utils/date_utils.dart';
import 'package:bar_manager/features/relatorios/domain/services/previsao_demanda_service.dart';

final relatorioRepositoryProvider = Provider<RelatorioRepository>((ref) {
  return RelatorioRepositoryImpl(ref.watch(databaseServiceProvider));
});

final previsaoDemandaProvider =
    FutureProvider.autoDispose<List<PrevisaoProduto>>((ref) {
      return PrevisaoDemandaService(
        ref.watch(databaseServiceProvider),
      ).preverPara(DateTime.now().add(const Duration(days: 1)));
    });

final pressaoCustosProvider =
    FutureProvider.autoDispose.family<List<PressaoCusto>, int>((ref, dias) async {
      return ref.watch(relatorioRepositoryProvider).getPressaoCustos(dias);
    });

class RelatorioChartData {
  final List<double> receitaPorHora;
  final List<double> receitaPorDia;
  final List<String> diasLabels;
  final List<String> produtosNomes;
  final List<double> produtosValores;
  final double distribuicaoEc;
  final double distribuicaoM;

  const RelatorioChartData({
    this.receitaPorHora = const [],
    this.receitaPorDia = const [],
    this.diasLabels = const [],
    this.produtosNomes = const [],
    this.produtosValores = const [],
    this.distribuicaoEc = 0,
    this.distribuicaoM = 0,
  });
}

final relatorioChartDataProvider =
    FutureProvider.autoDispose<RelatorioChartData>((ref) async {
      final db = ref.watch(databaseServiceProvider);
      return _computeChartData(db);
    });

Future<RelatorioChartData> _computeChartData(DatabaseService db) async {
  final hojeStr = AppDateUtils.todayStorage();
  final dias = List.generate(7, (i) {
    final d = DateTime.now().subtract(Duration(days: 6 - i));
    return AppDateUtils.formatStorage(d);
  });

  final diasLabels = List.generate(7, (i) {
    final d = DateTime.now().subtract(Duration(days: 6 - i));
    final weekdays = ['Dom', 'Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sab'];
    return weekdays[d.weekday % 7];
  });

  final caixas = await db.caixa.get();
  final caixasAbertos =
      caixas
          .where((caixa) => caixa.status == CaixaStatus.aberto.value)
          .toList();
  final caixasHoje =
      caixas
          .where(
            (caixa) =>
                caixa.dataAbertura.startsWith(hojeStr) ||
                (caixa.dataFechamento?.startsWith(hojeStr) ?? false),
          )
          .toList()
        ..sort((a, b) => b.id.compareTo(a.id));
  final caixaOperacional = caixasAbertos.firstOrNull ?? caixasHoje.firstOrNull;

  // Receita lÃ­quida por hora do turno operacional: 18h atÃ© 5h.
  final horario = List.filled(12, 0.0);
  final horaFiltro =
      caixaOperacional == null
          ? "COALESCE(SUBSTR(c.data_abertura, 1, 10), SUBSTR(p.data_fechamento, 1, 10)) = ?"
          : 'p.caixa_id = ?';
  final horaRows =
      await db.db
          .customSelect(
            'SELECT CAST(SUBSTR(p.data_fechamento, 12, 2) AS INTEGER) AS hora, '
            'COALESCE(SUM(p.valor_total), 0) AS receita '
            'FROM pedidos p LEFT JOIN caixa c ON c.id = p.caixa_id '
            "WHERE p.status = 'finalizado' AND $horaFiltro GROUP BY hora",
            variables: [
              caixaOperacional == null
                  ? Variable.withString(hojeStr)
                  : Variable.withInt(caixaOperacional.id),
            ],
          )
          .get();
  for (final row in horaRows) {
    final hora = (row.data['hora'] as num?)?.toInt() ?? -1;
    final idx = hora >= 18 ? hora - 18 : hora + 6;
    if (idx >= 0 && idx < horario.length) {
      horario[idx] = (row.data['receita'] as num?)?.toDouble() ?? 0;
    }
  }

  // Receita por dia operacional, usando a abertura do caixa como referÃªncia.
  final receitaPorDia = List<double>.filled(7, 0);
  final diaRows =
      await db.db
          .customSelect(
            '''
    SELECT COALESCE(
      SUBSTR(c.data_abertura, 1, 10), SUBSTR(p.data_fechamento, 1, 10)
    ) AS dia, COALESCE(SUM(p.valor_total), 0) AS receita
    FROM pedidos p
    LEFT JOIN caixa c ON c.id = p.caixa_id
    WHERE p.status = 'finalizado'
      AND COALESCE(
        SUBSTR(c.data_abertura, 1, 10), SUBSTR(p.data_fechamento, 1, 10)
      ) >= ?
      AND COALESCE(
        SUBSTR(c.data_abertura, 1, 10), SUBSTR(p.data_fechamento, 1, 10)
      ) <= ?
    GROUP BY dia
    ''',
            variables: [
              Variable.withString(dias.first),
              Variable.withString(dias.last),
            ],
          )
          .get();
  final receitasPorData = {
    for (final row in diaRows)
      row.read<String>('dia'): (row.data['receita'] as num?)?.toDouble() ?? 0.0,
  };
  for (var i = 0; i < dias.length; i++) {
    receitaPorDia[i] = receitasPorData[dias[i]] ?? 0;
  }

  final topRows =
      await db.db
          .customSelect(
            '''
    SELECT
      COALESCE(NULLIF(ip.produto_nome_snapshot, ''), pr.nome) AS produto,
      COALESCE(NULLIF(ip.categoria_nome_snapshot, ''), cat.nome) AS categoria,
      SUM(ip.quantidade) AS quantidade
    FROM itens_pedido ip
    JOIN pedidos p ON p.id = ip.pedido_id
    LEFT JOIN produtos pr ON pr.id = ip.produto_id
    LEFT JOIN categorias cat ON cat.id = pr.categoria_id
    LEFT JOIN caixa c ON c.id = p.caixa_id
    WHERE p.status = 'finalizado'
      AND COALESCE(
        SUBSTR(c.data_abertura, 1, 10), SUBSTR(p.data_fechamento, 1, 10)
      ) >= ?
      AND COALESCE(
        SUBSTR(c.data_abertura, 1, 10), SUBSTR(p.data_fechamento, 1, 10)
      ) <= ?
    GROUP BY ip.produto_id, ip.produto_nome_snapshot,
      ip.categoria_nome_snapshot, pr.nome, cat.nome
    ORDER BY quantidade DESC
    LIMIT 5
    ''',
            variables: [
              Variable.withString(dias.first),
              Variable.withString(dias.last),
            ],
          )
          .get();
  final produtosNomes =
      topRows.map((row) {
        final produto = row.data['produto'] as String? ?? 'Produto';
        final categoria = row.data['categoria'] as String? ?? '';
        return categoria.isEmpty ? produto : '$categoria â€¢ $produto';
      }).toList();
  final produtosValores =
      topRows
          .map((row) => (row.data['quantidade'] as num?)?.toDouble() ?? 0)
          .toList();

  final distribuicaoRow =
      await db.db
          .customSelect(
            '''
    WITH totais AS (
      SELECT pedido_id, COALESCE(SUM(subtotal), 0) AS bruto
      FROM itens_pedido GROUP BY pedido_id
    )
    SELECT
      COALESCE(SUM(CASE WHEN
        COALESCE(NULLIF(ip.produto_tipo_snapshot, ''), pr.tipo) = 'EC'
        THEN ip.subtotal * p.valor_total / NULLIF(t.bruto, 0)
        ELSE 0 END), 0) AS receita_ec,
      COALESCE(SUM(CASE WHEN
        COALESCE(NULLIF(ip.produto_tipo_snapshot, ''), pr.tipo) = 'M'
        THEN ip.subtotal * p.valor_total / NULLIF(t.bruto, 0)
        ELSE 0 END), 0) AS receita_m
    FROM itens_pedido ip
    JOIN pedidos p ON p.id = ip.pedido_id
    LEFT JOIN produtos pr ON pr.id = ip.produto_id
    LEFT JOIN caixa c ON c.id = p.caixa_id
    LEFT JOIN totais t ON t.pedido_id = p.id
    WHERE p.status = 'finalizado'
      AND COALESCE(
        SUBSTR(c.data_abertura, 1, 10), SUBSTR(p.data_fechamento, 1, 10)
      ) >= ?
      AND COALESCE(
        SUBSTR(c.data_abertura, 1, 10), SUBSTR(p.data_fechamento, 1, 10)
      ) <= ?
    ''',
            variables: [
              Variable.withString(dias.first),
              Variable.withString(dias.last),
            ],
          )
          .getSingle();
  final receitaEc =
      (distribuicaoRow.data['receita_ec'] as num?)?.toDouble() ?? 0;
  final receitaM = (distribuicaoRow.data['receita_m'] as num?)?.toDouble() ?? 0;
  final totalEcM = receitaEc + receitaM;
  final distEc = totalEcM > 0 ? receitaEc / totalEcM : 0.0;
  final distM = totalEcM > 0 ? receitaM / totalEcM : 0.0;

  return RelatorioChartData(
    receitaPorHora: horario,
    receitaPorDia: receitaPorDia,
    diasLabels: diasLabels,
    produtosNomes: produtosNomes,
    produtosValores: produtosValores,
    distribuicaoEc: distEc,
    distribuicaoM: distM,
  );
}

