import 'package:drift/drift.dart';
import 'package:bar_manager/core/constants/enums.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/shared/services/database_service.dart';
import 'package:bar_manager/shared/services/failure.dart';
import 'package:bar_manager/shared/services/historico_service.dart';
import 'package:bar_manager/features/caixa/domain/repositories/caixa_repository.dart';
import 'package:bar_manager/core/utils/money.dart';
import 'package:bar_manager/features/caixa/domain/entities/caixa_resumo.dart';
import 'package:bar_manager/core/utils/date_utils.dart';
import 'dart:convert';

class CaixaRepositoryImpl implements CaixaRepository {
  final DatabaseService _databaseService;
  final HistoricoService? _historico;

  CaixaRepositoryImpl(this._databaseService, [this._historico]);

  @override
  Future<List<CaixaData>> getCaixas() async {
    try {
      return (_databaseService.db.select(_databaseService.db.caixa)..orderBy([
        (caixa) => OrderingTerm.desc(caixa.dataAbertura),
        (caixa) => OrderingTerm.desc(caixa.id),
      ])).get();
    } catch (e) {
      throw DatabaseFailure('Erro ao buscar caixas', exception: e);
    }
  }

  @override
  Future<CaixaData?> getCaixaAberto() async {
    try {
      final result =
          await _databaseService.caixa
              .filter((f) => f.status.equals(CaixaStatus.aberto.value))
              .get();
      return result.isNotEmpty ? result.first : null;
    } catch (e) {
      throw DatabaseFailure('Erro ao buscar caixa aberto', exception: e);
    }
  }

  @override
  Future<CaixaData> abrirCaixa(String dataAbertura, double saldoInicial) async {
    try {
      return await _databaseService.db.transaction(() async {
        if (!saldoInicial.isFinite || saldoInicial < 0) {
          throw ValidationFailure('O saldo inicial nÃ£o pode ser negativo.');
        }
        saldoInicial = Money.normalize(saldoInicial);
        final aberto = await getCaixaAberto();
        if (aberto != null) {
          throw ValidationFailure(
            'JÃ¡ existe um caixa aberto. Feche o caixa atual antes de abrir um novo.',
          );
        }
        final instanteAbertura = DateTime.tryParse(dataAbertura);
        if (dataAbertura.length < 10 || instanteAbertura == null) {
          throw ValidationFailure('A data de abertura do dia Ã© invÃ¡lida.');
        }
        final diaOperacional = dataAbertura.substring(0, 10);
        final caixasDoDia = (await _databaseService.caixa.get()).where(
          (caixa) => caixa.dataAbertura.startsWith(diaOperacional),
        );
        if (caixasDoDia.isNotEmpty) {
          throw ValidationFailure(
            'O dia $diaOperacional jÃ¡ foi iniciado e nÃ£o pode ser aberto novamente.',
          );
        }

        final id = await _databaseService.caixa.create(
          (c) => c(
            dataAbertura: dataAbertura,
            saldoInicial: Value(saldoInicial),
            status: CaixaStatus.aberto.value,
          ),
        );
        final result =
            await _databaseService.caixa.filter((f) => f.id.equals(id)).get();

        await _historico?.registrar(
          entidade: 'Caixa',
          entidadeId: id,
          acao: HistoricoAcao.criar,
          dadosNovos: {
            'dataAbertura': dataAbertura,
            'saldoInicial': saldoInicial,
          },
        );

        return result.first;
      });
    } on Failure {
      rethrow;
    } catch (e) {
      throw DatabaseFailure('Erro ao abrir caixa', exception: e);
    }
  }

  Future<Map<String, dynamic>> _calcularPedidosDoDia(
    int caixaId,
    String dataFechamento,
  ) async {
    final caixas =
        await _databaseService.caixa.filter((f) => f.id.equals(caixaId)).get();
    final dataDia =
        caixas.isEmpty
            ? dataFechamento.substring(0, 10)
            : caixas.first.dataAbertura.substring(0, 10);

    final pedidosRow =
        await _databaseService.db
            .customSelect(
              '''
      SELECT
        COUNT(CASE WHEN status = 'finalizado' THEN 1 END) AS finalizados,
        COUNT(CASE WHEN status = 'cancelado' THEN 1 END) AS cancelados,
        COUNT(CASE WHEN status = 'estornado' THEN 1 END) AS estornados,
        COUNT(CASE WHEN status = 'em_andamento' THEN 1 END) AS em_andamento,
        COALESCE(SUM(CASE WHEN status = 'finalizado' THEN valor_total ELSE 0 END), 0) AS receita_total,
        COALESCE(SUM(CASE WHEN status = 'finalizado' THEN desconto ELSE 0 END), 0) AS total_descontos
      FROM pedidos
      WHERE caixa_id = ?
      ''',
              variables: [Variable.withInt(caixaId)],
              readsFrom: {_databaseService.db.pedidos},
            )
            .getSingle();

    final itensRow =
        await _databaseService.db
            .customSelect(
              '''
      WITH totais AS (
        SELECT pedido_id, COALESCE(SUM(subtotal), 0) AS bruto
        FROM itens_pedido
        GROUP BY pedido_id
      )
      SELECT
        COALESCE(SUM(
          CASE WHEN ped.status = 'finalizado'
            AND COALESCE(NULLIF(ip.produto_tipo_snapshot, ''), p.tipo) = 'EC'
          THEN ip.subtotal * ped.valor_total / NULLIF(t.bruto, 0)
          ELSE 0 END
        ), 0) AS receita_ec,
        COALESCE(SUM(
          CASE WHEN ped.status = 'finalizado'
            AND COALESCE(NULLIF(ip.produto_tipo_snapshot, ''), p.tipo) != 'EC'
          THEN ip.subtotal * ped.valor_total / NULLIF(t.bruto, 0)
          ELSE 0 END
        ), 0) AS receita_m,
        COALESCE(SUM(
          CASE WHEN ped.status = 'finalizado'
          THEN ip.quantidade * ip.custo_unitario_snapshot ELSE 0 END
        ), 0) AS custo_produtos,
        COALESCE(SUM(
          CASE WHEN ped.status = 'finalizado' THEN ip.quantidade ELSE 0 END
        ), 0) AS produtos_vendidos
      FROM pedidos ped
      LEFT JOIN itens_pedido ip ON ip.pedido_id = ped.id
      LEFT JOIN produtos p ON p.id = ip.produto_id
      LEFT JOIN totais t ON t.pedido_id = ped.id
      WHERE ped.caixa_id = ?
      ''',
              variables: [Variable.withInt(caixaId)],
              readsFrom: {
                _databaseService.db.pedidos,
                _databaseService.db.itensPedido,
                _databaseService.db.produtos,
              },
            )
            .getSingle();

    final row = itensRow;
    final receitaEc = (row.data['receita_ec'] as num?)?.toDouble() ?? 0.0;
    final receitaM = (row.data['receita_m'] as num?)?.toDouble() ?? 0.0;
    final receitaTotal =
        (pedidosRow.data['receita_total'] as num?)?.toDouble() ?? 0.0;
    final pedidosFinalizados = pedidosRow.data['finalizados'] as int? ?? 0;
    final ticketMedio =
        pedidosFinalizados > 0 ? receitaTotal / pedidosFinalizados : 0.0;

    final pagamentoRow =
        await _databaseService.db
            .customSelect(
              'SELECT '
              'COALESCE(SUM(receita_pix), 0) AS pix, '
              'COALESCE(SUM(receita_cartao), 0) AS cartao, '
              'COALESCE(SUM(receita_dinheiro - troco), 0) AS dinheiro '
              "FROM pedidos WHERE caixa_id = ? AND status = 'finalizado'",
              variables: [Variable.withInt(caixaId)],
            )
            .getSingle();

    return {
      'receitaEc': receitaEc,
      'receitaM': receitaM,
      'receitaTotal': receitaTotal,
      'pedidosFinalizados': pedidosFinalizados,
      'pedidosCancelados': pedidosRow.data['cancelados'] as int? ?? 0,
      'pedidosEstornados': pedidosRow.data['estornados'] as int? ?? 0,
      'pedidosEmAndamento': pedidosRow.data['em_andamento'] as int? ?? 0,
      'produtosVendidos': (row.data['produtos_vendidos'] as num?)?.toInt() ?? 0,
      'ticketMedio': ticketMedio,
      'custoProdutos': (row.data['custo_produtos'] as num?)?.toDouble() ?? 0.0,
      'totalDescontos':
          (pedidosRow.data['total_descontos'] as num?)?.toDouble() ?? 0.0,
      'receitaPix': (pagamentoRow.data['pix'] as num?)?.toDouble() ?? 0.0,
      'receitaCartao': (pagamentoRow.data['cartao'] as num?)?.toDouble() ?? 0.0,
      'receitaDinheiro':
          (pagamentoRow.data['dinheiro'] as num?)?.toDouble() ?? 0.0,
      'totalDespesas': await _calcularDespesasDoDia(dataDia),
    };
  }

  @override
  Future<CaixaResumo> getResumoAtual(int caixaId) async {
    try {
      final caixas =
          await _databaseService.caixa
              .filter((f) => f.id.equals(caixaId))
              .get();
      if (caixas.isEmpty) throw NotFoundFailure('Caixa nÃ£o encontrado.');
      final dados = await _calcularPedidosDoDia(
        caixaId,
        caixas.first.dataFechamento ?? AppDateUtils.nowStorage(),
      );
      return CaixaResumo(
        receitaEc: (dados['receitaEc'] as num).toDouble(),
        receitaM: (dados['receitaM'] as num).toDouble(),
        receitaTotal: (dados['receitaTotal'] as num).toDouble(),
        receitaPix: (dados['receitaPix'] as num).toDouble(),
        receitaCartao: (dados['receitaCartao'] as num).toDouble(),
        receitaDinheiro: (dados['receitaDinheiro'] as num).toDouble(),
        custoProdutos: (dados['custoProdutos'] as num).toDouble(),
        totalDespesas: (dados['totalDespesas'] as num).toDouble(),
        totalDescontos: (dados['totalDescontos'] as num).toDouble(),
        pedidosFinalizados: dados['pedidosFinalizados'] as int,
        pedidosCancelados: dados['pedidosCancelados'] as int,
        pedidosEstornados: dados['pedidosEstornados'] as int,
        pedidosEmAndamento: dados['pedidosEmAndamento'] as int,
        produtosVendidos: dados['produtosVendidos'] as int,
      );
    } on Failure {
      rethrow;
    } catch (e) {
      throw DatabaseFailure(
        'Erro ao calcular o resumo atual do caixa',
        exception: e,
      );
    }
  }

  Future<double> _calcularDespesasDoDia(String dataDia) async {
    try {
      final result =
          await _databaseService.db
              .customSelect(
                'SELECT COALESCE(SUM(valor), 0) as total '
                'FROM despesas WHERE dia_operacional = ?',
                variables: [Variable.withString(dataDia)],
              )
              .get();
      return (result.first.data['total'] as num?)?.toDouble() ?? 0.0;
    } catch (e) {
      throw DatabaseFailure(
        'Erro ao calcular as despesas do dia operacional',
        exception: e,
      );
    }
  }

  Future<void> _gerarKpi(
    String dataFechamento,
    Map<String, dynamic> dados,
  ) async {
    final dataDia = dataFechamento.substring(0, 10);
    final receitaTotal = (dados['receitaTotal'] as num).toDouble();
    final totalDespesas = (dados['totalDespesas'] as num?)?.toDouble() ?? 0.0;
    final custoProdutos = (dados['custoProdutos'] as num?)?.toDouble() ?? 0.0;
    final lucroEstimado = receitaTotal - custoProdutos - totalDespesas;

    await _databaseService.kPIs.create(
      (c) => c(
        dataReferencia: dataDia,
        tipo: RelatorioTipo.diario.value,
        receitaEc: Value((dados['receitaEc'] as num).toDouble()),
        receitaM: Value((dados['receitaM'] as num).toDouble()),
        receitaTotal: Value(receitaTotal),
        totalPedidos: Value(dados['pedidosFinalizados'] as int),
        ticketMedio: Value((dados['ticketMedio'] as num).toDouble()),
        produtosVendidos: Value(dados['produtosVendidos'] as int),
        custoProdutos: Value(custoProdutos),
        totalDespesas: Value(totalDespesas),
        totalDescontos: Value(
          (dados['totalDescontos'] as num?)?.toDouble() ?? 0,
        ),
        lucroEstimado: Value(lucroEstimado),
      ),
    );
  }

  Future<void> _gerarRelatorio(
    String dataFechamento,
    Map<String, dynamic> dados,
  ) async {
    final dataDia = dataFechamento.substring(0, 10);
    final receitaTotal = (dados['receitaTotal'] as num).toDouble();
    final totalDespesas = (dados['totalDespesas'] as num?)?.toDouble() ?? 0.0;
    final custoProdutos = (dados['custoProdutos'] as num?)?.toDouble() ?? 0.0;
    final lucroEstimado = receitaTotal - custoProdutos - totalDespesas;

    final dadosComDespesas = Map<String, dynamic>.from(dados)
      ..['lucroEstimado'] = lucroEstimado;
    final dadosJson = jsonEncode(dadosComDespesas);

    await _databaseService.relatorios.create(
      (c) => c(
        tipo: RelatorioTipo.fechamentoCaixa.value,
        dataInicio: dataDia,
        dataFim: dataDia,
        receitaTotal: Value(receitaTotal),
        totalPedidos: Value(dados['pedidosFinalizados'] as int),
        produtosVendidos: Value(dados['produtosVendidos'] as int),
        ticketMedio: Value((dados['ticketMedio'] as num).toDouble()),
        lucroEstimado: Value(lucroEstimado),
        dadosJson: Value(dadosJson),
      ),
    );
  }

  Future<void> _arquivarPedidosDoDia(int caixaId) async {
    await _databaseService.pedidos
        .filter(
          (f) => Expression.or([
            f.status.equals(PedidoStatus.finalizado.value),
            f.status.equals(PedidoStatus.cancelado.value),
            f.status.equals(PedidoStatus.estornado.value),
          ]),
        )
        .filter((f) => f.caixaId.id.equals(caixaId))
        .update(
          (c) => c(arquivado: Value(true), updatedAt: Value(DateTime.now())),
        );
  }

  Future<void> _arquivarCardapioDoDia(String dataAbertura) async {
    final diaOperacional = dataAbertura.substring(0, 10);
    await _databaseService.cardapios
        .filter((cardapio) => cardapio.data.equals(diaOperacional))
        .update(
          (cardapio) => cardapio(
            ativo: const Value(false),
            arquivado: const Value(true),
            updatedAt: Value(DateTime.now()),
          ),
        );
  }

  @override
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
  }) async {
    try {
      CaixaData? caixaResult;
      await _databaseService.db.transaction(() async {
        final caixas =
            await _databaseService.caixa
                .filter((f) => f.id.equals(caixaId))
                .get();
        if (caixas.isEmpty || caixas.first.status != CaixaStatus.aberto.value) {
          throw ValidationFailure('Este caixa nÃ£o estÃ¡ aberto.');
        }
        final abertura = DateTime.tryParse(caixas.first.dataAbertura);
        final fechamento = DateTime.tryParse(dataFechamento);
        if (abertura == null ||
            fechamento == null ||
            fechamento.isBefore(abertura)) {
          throw const ValidationFailure(
            'A data de fechamento deve ser vÃ¡lida e posterior Ã  abertura.',
          );
        }
        final dados = await _calcularPedidosDoDia(caixaId, dataFechamento);
        if ((dados['pedidosEmAndamento'] as int) > 0) {
          throw ValidationFailure(
            'Finalize ou cancele todos os pedidos antes de fechar o caixa.',
          );
        }
        final esperado =
            caixas.first.saldoInicial + (dados['receitaDinheiro'] as double);
        final contado = Money.normalize(dinheiroContado ?? saldoFinal);
        if (!contado.isFinite || contado < 0) {
          throw ValidationFailure(
            'O dinheiro contado deve ser um valor vÃ¡lido e nÃ£o negativo.',
          );
        }
        final diferenca = contado - esperado;

        await _databaseService.caixa
            .filter((f) => f.id.equals(caixaId))
            .update(
              (c) => c(
                dataFechamento: Value(dataFechamento),
                saldoFinal: Value(contado),
                dinheiroEsperado: Value(esperado),
                dinheiroContado: Value(contado),
                diferencaCaixa: Value(diferenca),
                receitaEc: Value(dados['receitaEc'] as double),
                receitaM: Value(dados['receitaM'] as double),
                receitaTotal: Value(dados['receitaTotal'] as double),
                pedidosFinalizados: Value(dados['pedidosFinalizados'] as int),
                pedidosCancelados: Value(dados['pedidosCancelados'] as int),
                status: Value(CaixaStatus.fechado.value),
                observacoes: Value(observacoes),
                updatedAt: Value(DateTime.now()),
              ),
            );

        final result =
            await _databaseService.caixa
                .filter((f) => f.id.equals(caixaId))
                .get();
        caixaResult = result.first;

        final lucro =
            (dados['receitaTotal'] as num) -
            ((dados['custoProdutos'] as num?) ?? 0) -
            ((dados['totalDespesas'] as num?) ?? 0);
        final resumo =
            'Receita: R\$ ${(dados['receitaTotal'] as num).toStringAsFixed(2)} | '
            'Custo vendido: R\$ ${(dados['custoProdutos'] as num?)?.toStringAsFixed(2) ?? '0.00'} | '
            'Despesas: R\$ ${(dados['totalDespesas'] as num?)?.toStringAsFixed(2) ?? '0.00'} | '
            'Descontos: R\$ ${(dados['totalDescontos'] as num?)?.toStringAsFixed(2) ?? '0.00'} | '
            'Lucro: R\$ ${lucro.toStringAsFixed(2)} | '
            'Pedidos: ${dados['pedidosFinalizados']} finalizados, ${dados['pedidosCancelados']} cancelados | '
            'Ticket mÃ©dio: R\$ ${(dados['ticketMedio'] as num).toStringAsFixed(2)}';

        await _databaseService.fechamentosCaixa.create(
          (c) => c(
            caixaId: caixaId,
            dataFechamento: dataFechamento,
            saldoInicial: caixaResult!.saldoInicial,
            saldoFinal: contado,
            receitaEc: dados['receitaEc'] as double,
            receitaM: dados['receitaM'] as double,
            receitaTotal: dados['receitaTotal'] as double,
            totalPedidos: dados['pedidosFinalizados'] as int,
            resumo: Value(resumo),
          ),
        );

        await _gerarKpi(caixas.first.dataAbertura, dados);
        await _gerarRelatorio(caixas.first.dataAbertura, dados);
        await _arquivarPedidosDoDia(caixaId);
        await _arquivarCardapioDoDia(caixas.first.dataAbertura);

        await _historico?.registrar(
          entidade: 'Caixa',
          entidadeId: caixaId,
          acao: HistoricoAcao.finalizar,
          dadosNovos: {
            'dataFechamento': dataFechamento,
            'saldoFinal': contado,
            'dinheiroEsperado': esperado,
            'dinheiroContado': contado,
            'diferencaCaixa': diferenca,
            'receitaTotal': dados['receitaTotal'],
            'pedidosFinalizados': dados['pedidosFinalizados'],
          },
        );
      });
      return caixaResult!;
    } on Failure {
      rethrow;
    } catch (e) {
      throw DatabaseFailure('Erro ao fechar caixa', exception: e);
    }
  }
}

