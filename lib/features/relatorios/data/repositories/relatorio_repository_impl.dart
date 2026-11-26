import 'package:drift/drift.dart';
import 'package:bar_manager/core/constants/enums.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/features/relatorios/domain/repositories/relatorio_repository.dart';
import 'package:bar_manager/shared/services/database_service.dart';
import 'package:bar_manager/shared/services/failure.dart';
import 'package:bar_manager/core/utils/money.dart';
import 'dart:convert';

class RelatorioRepositoryImpl implements RelatorioRepository {
  final DatabaseService _databaseService;

  RelatorioRepositoryImpl(this._databaseService);

  @override
  Future<List<Relatorio>> getRelatorios() async {
    try {
      return await _databaseService.relatorios.get();
    } catch (e) {
      throw DatabaseFailure('Erro ao carregar relatÃ³rios', exception: e);
    }
  }

  @override
  Future<Relatorio> gerarRelatorio(
    String tipo,
    String dataInicio,
    String dataFim, {
    String? filtroEcM,
  }) async {
    try {
      if (dataInicio.compareTo(dataFim) > 0) {
        throw ValidationFailure(
          'A data inicial nÃ£o pode ser posterior Ã  data final.',
        );
      }
      if (filtroEcM != null &&
          filtroEcM != ProdutoTipo.ec.value &&
          filtroEcM != ProdutoTipo.m.value) {
        throw ValidationFailure('ResponsÃ¡vel financeiro invÃ¡lido.');
      }

      const baseCte = '''
        WITH totais AS (
          SELECT pedido_id, COALESCE(SUM(subtotal), 0) AS bruto
          FROM itens_pedido
          GROUP BY pedido_id
        )
      ''';
      const periodo = '''
        COALESCE(
          SUBSTR(cx.data_abertura, 1, 10),
          SUBSTR(ped.data_fechamento, 1, 10)
        ) >= ? AND COALESCE(
          SUBSTR(cx.data_abertura, 1, 10),
          SUBSTR(ped.data_fechamento, 1, 10)
        ) <= ?
      ''';
      final filtroResponsavel =
          filtroEcM == null
              ? ''
              : "AND COALESCE(NULLIF(ip.produto_tipo_snapshot, ''), pr.tipo) = ?";
      final variables = <Variable>[
        Variable.withString(dataInicio),
        Variable.withString(dataFim),
        if (filtroEcM != null) Variable.withString(filtroEcM),
      ];

      final resumo =
          await _databaseService.db.customSelect('''
                $baseCte
                SELECT
                  COUNT(DISTINCT ped.id) AS total_pedidos,
                  COALESCE(SUM(ip.quantidade), 0) AS produtos_vendidos,
                  COALESCE(SUM(
                    ip.subtotal * ped.valor_total / NULLIF(t.bruto, 0)
                  ), 0) AS receita_total,
                  COALESCE(SUM(
                    ip.quantidade * ip.custo_unitario_snapshot
                  ), 0) AS custo_produtos,
                  COALESCE(SUM(
                    ip.subtotal * ped.desconto / NULLIF(t.bruto, 0)
                  ), 0) AS descontos,
                  COALESCE(SUM(CASE WHEN
                    COALESCE(NULLIF(ip.produto_tipo_snapshot, ''), pr.tipo) = 'EC'
                    THEN ip.subtotal * ped.valor_total / NULLIF(t.bruto, 0)
                    ELSE 0 END), 0) AS receita_ec,
                  COALESCE(SUM(CASE WHEN
                    COALESCE(NULLIF(ip.produto_tipo_snapshot, ''), pr.tipo) = 'M'
                    THEN ip.subtotal * ped.valor_total / NULLIF(t.bruto, 0)
                    ELSE 0 END), 0) AS receita_m,
                  COALESCE(SUM(
                    (ip.subtotal * ped.valor_total / NULLIF(t.bruto, 0)) *
                    ped.receita_pix / NULLIF(ped.valor_total, 0)
                  ), 0) AS receita_pix,
                  COALESCE(SUM(
                    (ip.subtotal * ped.valor_total / NULLIF(t.bruto, 0)) *
                    ped.receita_cartao / NULLIF(ped.valor_total, 0)
                  ), 0) AS receita_cartao,
                  COALESCE(SUM(
                    (ip.subtotal * ped.valor_total / NULLIF(t.bruto, 0)) *
                    (ped.receita_dinheiro - ped.troco) /
                    NULLIF(ped.valor_total, 0)
                  ), 0) AS receita_dinheiro
                FROM pedidos ped
                JOIN itens_pedido ip ON ip.pedido_id = ped.id
                LEFT JOIN produtos pr ON pr.id = ip.produto_id
                LEFT JOIN caixa cx ON cx.id = ped.caixa_id
                LEFT JOIN totais t ON t.pedido_id = ped.id
                WHERE ped.status = 'finalizado'
                  AND $periodo
                  $filtroResponsavel
                ''', variables: variables).getSingle();

      final produtosRows =
          await _databaseService.db.customSelect('''
        $baseCte
        SELECT
          COALESCE(NULLIF(ip.produto_nome_snapshot, ''), pr.nome) AS produto,
          COALESCE(NULLIF(ip.categoria_nome_snapshot, ''), cat.nome) AS categoria,
          COALESCE(NULLIF(ip.produto_tipo_snapshot, ''), pr.tipo) AS responsavel,
          SUM(ip.quantidade) AS quantidade,
          COALESCE(SUM(
            ip.subtotal * ped.valor_total / NULLIF(t.bruto, 0)
          ), 0) AS receita,
          COALESCE(SUM(
            ip.quantidade * ip.custo_unitario_snapshot
          ), 0) AS custo
        FROM pedidos ped
        JOIN itens_pedido ip ON ip.pedido_id = ped.id
        LEFT JOIN produtos pr ON pr.id = ip.produto_id
        LEFT JOIN categorias cat ON cat.id = pr.categoria_id
        LEFT JOIN caixa cx ON cx.id = ped.caixa_id
        LEFT JOIN totais t ON t.pedido_id = ped.id
        WHERE ped.status = 'finalizado'
          AND $periodo
          $filtroResponsavel
        GROUP BY ip.produto_id, ip.produto_nome_snapshot,
          ip.categoria_nome_snapshot, ip.produto_tipo_snapshot,
          pr.nome, cat.nome, pr.tipo
        ORDER BY quantidade DESC, receita DESC
        LIMIT 20
        ''', variables: variables).get();

      final despesasRow =
          await _databaseService.db
              .customSelect(
                'SELECT COALESCE(SUM(valor), 0) AS total '
                'FROM despesas '
                'WHERE dia_operacional >= ? AND dia_operacional <= ?',
                variables: [
                  Variable.withString(dataInicio),
                  Variable.withString(dataFim),
                ],
              )
              .getSingle();

      final receitaTotal = Money.normalize(
        (resumo.data['receita_total'] as num?)?.toDouble() ?? 0,
      );
      final custoProdutos = Money.normalize(
        (resumo.data['custo_produtos'] as num?)?.toDouble() ?? 0,
      );
      final despesasGerais = Money.normalize(
        (despesasRow.data['total'] as num?)?.toDouble() ?? 0,
      );
      final despesasConsideradas = filtroEcM == null ? despesasGerais : 0.0;
      final lucro = Money.normalize(
        receitaTotal - custoProdutos - despesasConsideradas,
      );
      final totalPedidos = (resumo.data['total_pedidos'] as num?)?.toInt() ?? 0;
      final produtosVendidos =
          (resumo.data['produtos_vendidos'] as num?)?.toInt() ?? 0;
      final ticketMedio =
          totalPedidos > 0 ? Money.normalize(receitaTotal / totalPedidos) : 0.0;
      final produtos =
          produtosRows
              .map(
                (row) => {
                  'produto': row.data['produto'] as String? ?? 'Produto',
                  'categoria': row.data['categoria'] as String? ?? '',
                  'responsavel': row.data['responsavel'] as String? ?? '',
                  'quantidade':
                      (row.data['quantidade'] as num?)?.toDouble() ?? 0,
                  'receita': (row.data['receita'] as num?)?.toDouble() ?? 0,
                  'custo': (row.data['custo'] as num?)?.toDouble() ?? 0,
                },
              )
              .toList();
      final dados = {
        'tipo': tipo,
        'dataInicio': dataInicio,
        'dataFim': dataFim,
        'receitaTotal': receitaTotal,
        'totalPedidos': totalPedidos,
        'produtosVendidos': produtosVendidos,
        'ticketMedio': ticketMedio,
        'custoProdutos': custoProdutos,
        'despesas': despesasGerais,
        'despesasConsideradas': despesasConsideradas,
        'lucro': lucro,
        'descontos': (resumo.data['descontos'] as num?)?.toDouble() ?? 0,
        'receitaPix': (resumo.data['receita_pix'] as num?)?.toDouble() ?? 0,
        'receitaCartao':
            (resumo.data['receita_cartao'] as num?)?.toDouble() ?? 0,
        'receitaDinheiro':
            (resumo.data['receita_dinheiro'] as num?)?.toDouble() ?? 0,
        'receitaEc': (resumo.data['receita_ec'] as num?)?.toDouble() ?? 0,
        'receitaM': (resumo.data['receita_m'] as num?)?.toDouble() ?? 0,
        'produtos': produtos,
        'produtoMaisVendido': produtos.firstOrNull,
      };
      final dadosJson = jsonEncode(dados);

      final id = await _databaseService.relatorios.create(
        (c) => c(
          tipo: tipo,
          dataInicio: dataInicio,
          dataFim: dataFim,
          filtroEcM: Value(filtroEcM),
          receitaTotal: Value(receitaTotal),
          totalPedidos: Value(totalPedidos),
          produtosVendidos: Value(produtosVendidos),
          ticketMedio: Value(ticketMedio),
          lucroEstimado: Value(lucro),
          dadosJson: Value(dadosJson),
        ),
      );
      final result =
          await _databaseService.relatorios
              .filter((f) => f.id.equals(id))
              .get();
      return result.first;
    } on Failure {
      rethrow;
    } catch (e) {
      throw DatabaseFailure('Erro ao gerar relatÃ³rio', exception: e);
    }
  }

  @override
  Future<List<PressaoCusto>> getPressaoCustos(int dias) async {
    try {
      final db = _databaseService.db;
      final inicio = DateTime.now().subtract(Duration(days: dias));
      final rows =
          await db.customSelect(
            '''
        WITH historico AS (
          SELECT c.*,
            LAG(c.custo_unitario_base) OVER (
              PARTITION BY c.insumo_id
              ORDER BY c.data_compra, c.id
            ) AS custo_anterior,
            ROW_NUMBER() OVER (
              PARTITION BY c.insumo_id
              ORDER BY c.data_compra DESC, c.id DESC
            ) AS posicao
          FROM compras_insumos c
        )
        SELECT i.nome AS insumo, i.unidade,
          h.custo_unitario_base AS custo_atual,
          h.custo_anterior,
          ((h.custo_unitario_base / h.custo_anterior) - 1) * 100 AS variacao,
          COUNT(DISTINCT pi.produto_id) AS produtos_impactados
        FROM historico h
        JOIN insumos i ON i.id = h.insumo_id
        LEFT JOIN produto_insumos pi ON pi.insumo_id = h.insumo_id
        WHERE h.posicao = 1
          AND h.data_compra >= ?
          AND h.custo_anterior > 0
          AND h.custo_unitario_base > h.custo_anterior
        GROUP BY h.insumo_id, i.nome, i.unidade,
          h.custo_unitario_base, h.custo_anterior
        ORDER BY variacao DESC, i.nome ASC
        LIMIT 10
        ''',
            variables: [Variable.withDateTime(inicio)],
          )
          .get();
      return rows
          .map(
            (row) => PressaoCusto(
              insumo: row.read<String>('insumo'),
              unidade: row.read<String>('unidade'),
              custoAtual: (row.data['custo_atual'] as num).toDouble(),
              custoAnterior: (row.data['custo_anterior'] as num).toDouble(),
              variacaoPercentual: (row.data['variacao'] as num).toDouble(),
              produtosImpactados:
                  (row.data['produtos_impactados'] as num).toInt(),
            ),
          )
          .toList();
    } on Failure {
      rethrow;
    } catch (e) {
      throw DatabaseFailure('Erro ao calcular pressÃ£o de custos', exception: e);
    }
  }

  @override
  Future<void> deleteRelatorio(int id) async {
    try {
      final existentes =
          await _databaseService.relatorios
              .filter((f) => f.id.equals(id))
              .get();
      if (existentes.isEmpty) {
        throw const NotFoundFailure('RelatÃ³rio nÃ£o encontrado.');
      }
      if (existentes.first.tipo == RelatorioTipo.fechamentoCaixa.value) {
        throw const ValidationFailure(
          'O relatÃ³rio automÃ¡tico do fechamento nÃ£o pode ser excluÃ­do.',
        );
      }
      await _databaseService.relatorios.filter((f) => f.id.equals(id)).delete();
    } on Failure {
      rethrow;
    } catch (e) {
      throw DatabaseFailure('Erro ao excluir relatÃ³rio', exception: e);
    }
  }
}

