import 'package:drift/drift.dart';
import 'package:bar_manager/core/constants/enums.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/shared/services/database_service.dart';
import 'package:bar_manager/shared/services/failure.dart';
import 'package:bar_manager/features/caixa/domain/repositories/caixa_repository.dart';
import 'package:bar_manager/features/dashboard/domain/entities/dashboard_data.dart';
import 'package:bar_manager/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:intl/intl.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  final DatabaseService _db;
  final CaixaRepository _caixaRepository;

  DashboardRepositoryImpl(this._db, this._caixaRepository);

  String _hojeStr() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  Future<CaixaData?> _caixaOperacional() async {
    final aberto = await _caixaRepository.getCaixaAberto();
    if (aberto != null) return aberto;
    final hoje = _hojeStr();
    final rows = await _db.caixa.get();
    final operacoes =
        rows
            .where(
              (caixa) =>
                  caixa.dataAbertura.startsWith(hoje) ||
                  (caixa.dataFechamento?.startsWith(hoje) ?? false),
            )
            .toList()
          ..sort((a, b) => b.id.compareTo(a.id));
    return operacoes.isEmpty ? null : operacoes.first;
  }

  Future<int?> _caixaOperacionalId() async {
    return (await _caixaOperacional())?.id;
  }

  @override
  Future<DashboardMetrics> getMetrics() async {
    try {
      final produtosResult =
          await _db.db
              .customSelect(
                'SELECT '
                'COUNT(*) as total, '
                'SUM(CASE WHEN ativo = 1 THEN 1 ELSE 0 END) as ativos '
                'FROM produtos',
              )
              .get();

      final categoriasCount =
          await _db.db
              .customSelect('SELECT COUNT(*) as total FROM categorias')
              .get();

      final estoqueResult =
          await _db.db
              .customSelect(
                'SELECT '
                'SUM(CASE WHEN e.quantidade_atual <= 0 THEN 1 ELSE 0 END) as esgotados, '
                'SUM(CASE WHEN e.quantidade_atual > 0 AND e.quantidade_atual <= e.quantidade_minima AND e.quantidade_minima > 0 THEN 1 ELSE 0 END) as baixo '
                'FROM estoque e '
                'JOIN produtos p ON p.id = e.produto_id AND p.ativo = 1',
              )
              .get();

      return DashboardMetrics(
        totalProdutos: produtosResult.first.data['total'] as int,
        totalCategorias: categoriasCount.first.data['total'] as int,
        produtosAtivos:
            (produtosResult.first.data['ativos'] as num?)?.toInt() ?? 0,
        produtosEsgotados: (estoqueResult.first.data['esgotados'] as int?) ?? 0,
        estoqueBaixo: (estoqueResult.first.data['baixo'] as int?) ?? 0,
      );
    } catch (e) {
      throw DatabaseFailure(
        'Erro ao buscar mÃ©tricas do dashboard',
        exception: e,
      );
    }
  }

  @override
  Future<PedidosHojeMetrics> getPedidosHoje() async {
    try {
      final caixaId = await _caixaOperacionalId();
      final filtro =
          caixaId != null ? 'caixa_id = ?' : "data_abertura LIKE ? || '%'";
      final variavel =
          caixaId != null
              ? Variable.withInt(caixaId)
              : Variable.withString(_hojeStr());
      final result =
          await _db.db
              .customSelect(
                'SELECT '
                'COUNT(*) as total, '
                "SUM(CASE WHEN status = 'em_andamento' THEN 1 ELSE 0 END) as em_andamento, "
                "SUM(CASE WHEN status = 'finalizado' THEN 1 ELSE 0 END) as finalizados, "
                "SUM(CASE WHEN status = 'cancelado' THEN 1 ELSE 0 END) as cancelados "
                'FROM pedidos WHERE $filtro',
                variables: [variavel],
              )
              .get();

      final row = result.first;
      return PedidosHojeMetrics(
        total: row.data['total'] as int,
        emAndamento: row.data['em_andamento'] as int? ?? 0,
        finalizados: row.data['finalizados'] as int? ?? 0,
        cancelados: row.data['cancelados'] as int? ?? 0,
      );
    } catch (e) {
      throw DatabaseFailure('Erro ao buscar pedidos de hoje', exception: e);
    }
  }

  @override
  Future<ReceitaHojeMetrics> getReceitaHoje() async {
    try {
      final caixaId = await _caixaOperacionalId();
      if (caixaId != null) {
        final resumo = await _caixaRepository.getResumoAtual(caixaId);
        final ticketMedio =
            resumo.pedidosFinalizados > 0
                ? resumo.receitaTotal / resumo.pedidosFinalizados
                : 0.0;
        return ReceitaHojeMetrics(
          receitaTotal: resumo.receitaTotal,
          receitaEc: resumo.receitaEc,
          receitaM: resumo.receitaM,
          receitaPix: resumo.receitaPix,
          receitaCartao: resumo.receitaCartao,
          receitaDinheiro: resumo.receitaDinheiro,
          ticketMedio: ticketMedio,
          produtosVendidos: resumo.produtosVendidos,
        );
      }
      final filtro = "ped.data_fechamento LIKE ? || '%'";
      final variavel = Variable.withString(_hojeStr());

      final receitaResult =
          await _db.db
              .customSelect(
                'SELECT '
                'COALESCE(SUM(ip.subtotal), 0) as receita_total, '
                'COALESCE(SUM(CASE WHEN p.tipo = \'EC\' THEN ip.subtotal END), 0) as receita_ec, '
                'COALESCE(SUM(CASE WHEN p.tipo != \'EC\' THEN ip.subtotal END), 0) as receita_m, '
                'COUNT(DISTINCT ped.id) as total_finalizados, '
                'COALESCE(SUM(ip.quantidade), 0) as produtos_vendidos '
                'FROM pedidos ped '
                'LEFT JOIN itens_pedido ip ON ip.pedido_id = ped.id '
                'LEFT JOIN produtos p ON p.id = ip.produto_id '
                "WHERE ped.status = 'finalizado' AND $filtro",
                variables: [variavel],
              )
              .get();

      final receitaRow = receitaResult.first;
      final receitaTotal =
          (receitaRow.data['receita_total'] as num?)?.toDouble() ?? 0.0;
      final totalFinalizados =
          receitaRow.data['total_finalizados'] as int? ?? 0;
      final ticketMedio =
          totalFinalizados > 0 ? receitaTotal / totalFinalizados : 0.0;

      final pagamentoResult =
          await _db.db
              .customSelect(
                'SELECT '
                'COALESCE(SUM(receita_pix), 0) as pix, '
                'COALESCE(SUM(receita_cartao), 0) as cartao, '
                'COALESCE(SUM(receita_dinheiro - troco), 0) as dinheiro '
                'FROM pedidos ped '
                "WHERE ped.status = 'finalizado' AND $filtro",
                variables: [variavel],
              )
              .get();

      final pagRow = pagamentoResult.first;

      return ReceitaHojeMetrics(
        receitaTotal: receitaTotal,
        receitaEc: (receitaRow.data['receita_ec'] as num?)?.toDouble() ?? 0.0,
        receitaM: (receitaRow.data['receita_m'] as num?)?.toDouble() ?? 0.0,
        receitaPix: (pagRow.data['pix'] as num?)?.toDouble() ?? 0.0,
        receitaCartao: (pagRow.data['cartao'] as num?)?.toDouble() ?? 0.0,
        receitaDinheiro: (pagRow.data['dinheiro'] as num?)?.toDouble() ?? 0.0,
        ticketMedio: ticketMedio,
        produtosVendidos:
            (receitaRow.data['produtos_vendidos'] as num?)?.toInt() ?? 0,
      );
    } catch (e) {
      throw DatabaseFailure('Erro ao buscar receita de hoje', exception: e);
    }
  }

  @override
  Future<List<ProdutoVendido>> getProdutosMaisVendidos() async {
    try {
      final caixaId = await _caixaOperacionalId();
      final filtro =
          caixaId != null
              ? 'ped.caixa_id = ?'
              : "ped.data_fechamento LIKE ? || '%'";
      final variavel =
          caixaId != null
              ? Variable.withInt(caixaId)
              : Variable.withString(_hojeStr());
      final result =
          await _db.db
              .customSelect(
                'WITH totais AS ('
                ' SELECT pedido_id, COALESCE(SUM(subtotal), 0) AS bruto'
                ' FROM itens_pedido GROUP BY pedido_id'
                ') '
                'SELECT '
                "COALESCE(NULLIF(ip.produto_nome_snapshot, ''), pr.nome) AS nome, "
                "COALESCE(NULLIF(ip.categoria_nome_snapshot, ''), c.nome) AS categoria, "
                "COALESCE(NULLIF(ip.produto_tipo_snapshot, ''), pr.tipo) AS tipo, "
                'SUM(ip.quantidade) AS quantidade, '
                'COALESCE(SUM(ip.subtotal * ped.valor_total / NULLIF(t.bruto, 0)), 0) AS receita, '
                'COALESCE(SUM(ip.quantidade * ip.custo_unitario_snapshot), 0) AS custo '
                'FROM itens_pedido ip '
                'JOIN pedidos ped ON ped.id = ip.pedido_id '
                'JOIN produtos pr ON pr.id = ip.produto_id '
                'JOIN categorias c ON c.id = pr.categoria_id '
                'LEFT JOIN totais t ON t.pedido_id = ped.id '
                "WHERE ped.status = 'finalizado' AND $filtro "
                'GROUP BY ip.produto_id, '
                'ip.produto_nome_snapshot, ip.categoria_nome_snapshot, '
                'ip.produto_tipo_snapshot, pr.nome, c.nome, pr.tipo '
                'ORDER BY quantidade DESC '
                'LIMIT 5',
                variables: [variavel],
              )
              .get();

      return result
          .map(
            (row) => ProdutoVendido(
              nome: row.data['nome'] as String,
              quantidade: (row.data['quantidade'] as num).toInt(),
              categoria: row.data['categoria'] as String? ?? '',
              tipo: row.data['tipo'] as String? ?? '',
              receita: (row.data['receita'] as num?)?.toDouble() ?? 0,
              custo: (row.data['custo'] as num?)?.toDouble() ?? 0,
            ),
          )
          .toList();
    } catch (e) {
      throw DatabaseFailure(
        'Erro ao buscar produtos mais vendidos',
        exception: e,
      );
    }
  }

  @override
  Future<CaixaMetrics> getCaixaMetrics() async {
    try {
      final caixa = await _caixaOperacional();
      final resumo =
          caixa == null
              ? null
              : await _caixaRepository.getResumoAtual(caixa.id);
      return CaixaMetrics(
        status: caixa?.status,
        dataAbertura: caixa?.dataAbertura,
        saldoInicial: caixa?.saldoInicial ?? 0,
        receitaTotal: resumo?.receitaTotal ?? 0,
      );
    } catch (e) {
      throw DatabaseFailure(
        'Erro ao buscar o estado do caixa no dashboard',
        exception: e,
      );
    }
  }

  @override
  Future<ComparativoPeriodo> getComparativoHoje() async {
    try {
      final atual = await _caixaOperacional();
      if (atual == null) {
        return const ComparativoPeriodo(
          receitaAtual: 0,
          receitaAnterior: 0,
          pedidosAtual: 0,
          pedidosAnterior: 0,
          ticketMedioAtual: 0,
          ticketMedioAnterior: 0,
        );
      }

      final resumoAtual = await _caixaRepository.getResumoAtual(atual.id);
      final anteriores =
          (await _db.caixa.get())
              .where(
                (caixa) =>
                    caixa.id < atual.id &&
                    caixa.status == CaixaStatus.fechado.value,
              )
              .toList()
            ..sort((a, b) => b.id.compareTo(a.id));
      final anterior = anteriores.firstOrNull;

      final pedidosAtual = resumoAtual.pedidosFinalizados;
      final pedidosAnterior = anterior?.pedidosFinalizados ?? 0;
      final receitaAtual = resumoAtual.receitaTotal;
      final receitaAnterior = anterior?.receitaTotal ?? 0;

      return ComparativoPeriodo(
        receitaAtual: receitaAtual,
        receitaAnterior: receitaAnterior,
        pedidosAtual: pedidosAtual,
        pedidosAnterior: pedidosAnterior,
        ticketMedioAtual: pedidosAtual > 0 ? receitaAtual / pedidosAtual : 0,
        ticketMedioAnterior:
            pedidosAnterior > 0 ? receitaAnterior / pedidosAnterior : 0,
      );
    } catch (e) {
      throw DatabaseFailure(
        'Erro ao calcular o comparativo do dashboard',
        exception: e,
      );
    }
  }

  @override
  Future<DashboardData> getDashboardData() async {
    final results = await Future.wait([
      getMetrics(),
      getPedidosHoje(),
      getReceitaHoje(),
      getProdutosMaisVendidos(),
      getCaixaMetrics(),
      getComparativoHoje(),
      getDespesasHoje(),
    ]);

    final pedidosRecentes =
        await (() async {
          final caixaId = await _caixaOperacionalId();
          if (caixaId == null) return <Pedido>[];
          return (_db.db.select(_db.db.pedidos)
                ..where((pedido) => pedido.caixaId.equals(caixaId))
                ..orderBy([(pedido) => OrderingTerm.desc(pedido.id)])
                ..limit(6))
              .get();
        })();

    return DashboardData(
      metrics: results[0] as DashboardMetrics,
      pedidosHoje: results[1] as PedidosHojeMetrics,
      receitaHoje: results[2] as ReceitaHojeMetrics,
      produtosMaisVendidos: results[3] as List<ProdutoVendido>,
      caixa: results[4] as CaixaMetrics,
      comparativo: results[5] as ComparativoPeriodo,
      despesasHoje: results[6] as DespesasHojeMetrics,
      ultimosPedidos: pedidosRecentes,
    );
  }

  @override
  Future<DespesasHojeMetrics> getDespesasHoje() async {
    try {
      final caixa = await _caixaOperacional();
      final dataInicio = caixa?.dataAbertura.substring(0, 10) ?? _hojeStr();
      final dataFim = (caixa?.dataFechamento ?? _hojeStr()).substring(0, 10);
      final result =
          await _db.db
              .customSelect(
                'SELECT '
                'COALESCE(SUM(valor), 0) as total, '
                "COALESCE(SUM(CASE WHEN tipo = 'fixa' THEN valor END), 0) as fixas, "
                "COALESCE(SUM(CASE WHEN tipo = 'variavel' THEN valor END), 0) as variaveis "
                'FROM despesas '
                'WHERE dia_operacional >= ? AND dia_operacional <= ?',
                variables: [
                  Variable.withString(dataInicio),
                  Variable.withString(dataFim),
                ],
              )
              .get();

      final row = result.first;
      final resumo =
          caixa == null
              ? null
              : await _caixaRepository.getResumoAtual(caixa.id);
      final totalDespesas =
          resumo?.totalDespesas ??
          ((row.data['total'] as num?)?.toDouble() ?? 0.0);
      final lucroEstimado =
          resumo?.lucro ?? (totalDespesas == 0 ? 0.0 : -totalDespesas);

      return DespesasHojeMetrics(
        totalDespesas: totalDespesas,
        despesasFixas: (row.data['fixas'] as num?)?.toDouble() ?? 0.0,
        despesasVariaveis: (row.data['variaveis'] as num?)?.toDouble() ?? 0.0,
        lucroEstimado: lucroEstimado,
      );
    } catch (e) {
      throw DatabaseFailure(
        'Erro ao calcular despesas e lucro do dashboard',
        exception: e,
      );
    }
  }

  @override
  Future<void> fecharDia({double? dinheiroContado}) async {
    final agora = DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now());
    final caixa = await _caixaRepository.getCaixaAberto();
    if (caixa == null) {
      throw ValidationFailure(
        'Nenhum caixa aberto. Abra um caixa antes de encerrar o dia.',
      );
    }

    final receita = await getReceitaHoje();
    final pedidos = await getPedidosHoje();
    final saldoFinal = caixa.saldoInicial + receita.receitaDinheiro;

    await _caixaRepository.fecharCaixa(
      caixa.id,
      agora,
      saldoFinal,
      receita.receitaEc,
      receita.receitaM,
      receita.receitaTotal,
      pedidos.finalizados,
      pedidos.cancelados,
      'Fechamento do dia via Dashboard',
      dinheiroContado: dinheiroContado,
    );
  }

  String _dataStr(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  Future<List<KpiDiario>> _carregarKpis(DateTime inicio, DateTime fim) async {
    final inicioStr = _dataStr(inicio);
    final fimStr = _dataStr(fim);
    final rows =
        await _db.db
            .customSelect(
              '''
      SELECT data_referencia,
        COALESCE(SUM(receita_total), 0) AS receita,
        COALESCE(SUM(custo_produtos), 0) AS custo,
        COALESCE(SUM(total_despesas), 0) AS despesas,
        COALESCE(SUM(lucro_estimado), 0) AS lucro,
        COALESCE(SUM(total_pedidos), 0) AS pedidos
      FROM k_p_is
      WHERE tipo = ? AND data_referencia >= ? AND data_referencia <= ?
      GROUP BY data_referencia
      ''',
              variables: [
                Variable.withString(RelatorioTipo.diario.value),
                Variable.withString(inicioStr),
                Variable.withString(fimStr),
              ],
            )
            .get();
    final porDia = <String, KpiDiario>{
      for (final row in rows)
        row.read<String>('data_referencia'): KpiDiario(
          data: row.read<String>('data_referencia'),
          receita: (row.data['receita'] as num?)?.toDouble() ?? 0,
          custo: (row.data['custo'] as num?)?.toDouble() ?? 0,
          despesas: (row.data['despesas'] as num?)?.toDouble() ?? 0,
          lucro: (row.data['lucro'] as num?)?.toDouble() ?? 0,
          pedidos: (row.data['pedidos'] as num?)?.toInt() ?? 0,
          ticketMedio:
              ((row.data['pedidos'] as num?)?.toInt() ?? 0) > 0
                  ? ((row.data['receita'] as num?)?.toDouble() ?? 0) /
                      ((row.data['pedidos'] as num?)?.toInt() ?? 1)
                  : 0,
        ),
    };

    final aberto = await _caixaRepository.getCaixaAberto();
    if (aberto != null) {
      final data = aberto.dataAbertura.substring(0, 10);
      if (data.compareTo(inicioStr) >= 0 && data.compareTo(fimStr) <= 0) {
        final resumo = await _caixaRepository.getResumoAtual(aberto.id);
        porDia[data] = KpiDiario(
          data: data,
          receita: resumo.receitaTotal,
          custo: resumo.custoProdutos,
          despesas: resumo.totalDespesas,
          lucro: resumo.lucro,
          pedidos: resumo.pedidosFinalizados,
          ticketMedio:
              resumo.pedidosFinalizados > 0
                  ? resumo.receitaTotal / resumo.pedidosFinalizados
                  : 0,
        );
      }
    }

    return List.generate(fim.difference(inicio).inDays + 1, (index) {
      final data = _dataStr(inicio.add(Duration(days: index)));
      return porDia[data] ??
          KpiDiario(
            data: data,
            receita: 0,
            custo: 0,
            despesas: 0,
            lucro: 0,
            pedidos: 0,
            ticketMedio: 0,
          );
    });
  }

  @override
  Future<HistoricoSemanal> getHistoricoSemanal() async {
    try {
      final now = DateTime.now();
      final startDate = now.subtract(const Duration(days: 6));
      final dias = await _carregarKpis(startDate, now);

      final receitaTotal = dias.fold(0.0, (s, d) => s + d.receita);
      final custoTotal = dias.fold(0.0, (s, d) => s + d.custo);
      final despesasTotal = dias.fold(0.0, (s, d) => s + d.despesas);
      final lucroTotal = dias.fold(0.0, (s, d) => s + d.lucro);
      final totalPedidos = dias.fold(0, (s, d) => s + d.pedidos);
      final ticketMedio = totalPedidos > 0 ? receitaTotal / totalPedidos : 0.0;

      return HistoricoSemanal(
        dias: dias,
        receitaTotal: receitaTotal,
        custoTotal: custoTotal,
        despesasTotal: despesasTotal,
        lucroTotal: lucroTotal,
        totalPedidos: totalPedidos,
        ticketMedio: ticketMedio,
      );
    } catch (e) {
      throw DatabaseFailure('Erro ao buscar histÃ³rico semanal', exception: e);
    }
  }

  @override
  Future<HistoricoMensal> getHistoricoMensal(int ano, int mes) async {
    try {
      final lastDay = DateTime(ano, mes + 1, 0);
      final dias = await _carregarKpis(DateTime(ano, mes, 1), lastDay);

      final receitaTotal = dias.fold(0.0, (s, d) => s + d.receita);
      final custoTotal = dias.fold(0.0, (s, d) => s + d.custo);
      final despesasTotal = dias.fold(0.0, (s, d) => s + d.despesas);
      final lucroTotal = dias.fold(0.0, (s, d) => s + d.lucro);
      final totalPedidos = dias.fold(0, (s, d) => s + d.pedidos);
      final ticketMedio = totalPedidos > 0 ? receitaTotal / totalPedidos : 0.0;

      final receitaPorSemana = <String, double>{};
      for (final dia in dias) {
        final dateParts = dia.data.split('-');
        final day = DateTime(
          int.parse(dateParts[0]),
          int.parse(dateParts[1]),
          int.parse(dateParts[2]),
        );
        final weekNum = ((day.day - 1) ~/ 7) + 1;
        final weekKey = 'Semana $weekNum';
        receitaPorSemana[weekKey] =
            (receitaPorSemana[weekKey] ?? 0) + dia.receita;
      }

      return HistoricoMensal(
        dias: dias,
        receitaTotal: receitaTotal,
        custoTotal: custoTotal,
        despesasTotal: despesasTotal,
        lucroTotal: lucroTotal,
        totalPedidos: totalPedidos,
        ticketMedio: ticketMedio,
        receitaPorSemana: receitaPorSemana,
      );
    } catch (e) {
      throw DatabaseFailure('Erro ao buscar histÃ³rico mensal', exception: e);
    }
  }
}

