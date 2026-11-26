import 'package:drift/drift.dart';
import 'package:bar_manager/shared/services/database_service.dart';

class PrevisaoProduto {
  const PrevisaoProduto({
    required this.produtoId,
    required this.produto,
    required this.categoria,
    required this.quantidadeSugerida,
    required this.amostras,
    required this.estoqueAtual,
  });

  final int produtoId;
  final String produto;
  final String categoria;
  final double quantidadeSugerida;
  final int amostras;
  final double estoqueAtual;

  int get quantidadePlanejada => quantidadeSugerida.ceil();
  int get necessidadeReposicao =>
      (quantidadePlanejada - estoqueAtual.floor()).clamp(0, 1 << 31).toInt();
}

class PrevisaoDemandaService {
  PrevisaoDemandaService(this._database);

  final DatabaseService _database;

  /// MÃ©dia das quatro Ãºltimas ocorrÃªncias do mesmo dia da semana.
  /// Produtos com menos de quatro amostras nÃ£o recebem previsÃ£o.
  Future<List<PrevisaoProduto>> preverPara(DateTime data) async {
    final weekdaySql = ((data.weekday % 7)).toString();
    final rows =
        await _database.db
            .customSelect(
              '''
      WITH dias_base AS (
        SELECT DISTINCT SUBSTR(data_abertura, 1, 10) AS dia
        FROM caixa
        WHERE STRFTIME('%w', data_abertura) = ?
          AND data_abertura < ?
          AND status = 'fechado'
      )
      , dias_ordenados AS (
        SELECT dia, ROW_NUMBER() OVER (ORDER BY dia DESC) AS posicao
        FROM dias_base
      )
      , dias AS (
        SELECT dia FROM dias_ordenados WHERE posicao <= 4
      )
      , ofertas AS (
        SELECT DISTINCT ic.produto_id, d.dia
        FROM dias d
        JOIN cardapios car ON car.data = d.dia
        JOIN itens_cardapio ic ON ic.cardapio_id = car.id
      )
      , vendas AS (
        SELECT ip.produto_id, SUBSTR(cx.data_abertura, 1, 10) AS dia,
               SUM(ip.quantidade) AS quantidade
        FROM itens_pedido ip
        JOIN pedidos p ON p.id = ip.pedido_id
        JOIN caixa cx ON cx.id = p.caixa_id
        JOIN dias d ON d.dia = SUBSTR(cx.data_abertura, 1, 10)
        WHERE p.status = 'finalizado'
        GROUP BY ip.produto_id, dia
      )
      SELECT ofe.produto_id, pr.nome AS produto, cat.nome AS categoria,
             AVG(COALESCE(v.quantidade, 0)) AS media,
             COUNT(DISTINCT ofe.dia) AS amostras,
             COALESCE(est.quantidade_atual, 0) AS estoque_atual
      FROM ofertas ofe
      JOIN produtos pr ON pr.id = ofe.produto_id
      JOIN categorias cat ON cat.id = pr.categoria_id
      LEFT JOIN vendas v
        ON v.produto_id = ofe.produto_id AND v.dia = ofe.dia
      LEFT JOIN estoque est ON est.produto_id = ofe.produto_id
      WHERE pr.ativo = 1
      GROUP BY ofe.produto_id, pr.nome, cat.nome, est.quantidade_atual
      HAVING COUNT(DISTINCT ofe.dia) >= 4
      ORDER BY media DESC, pr.nome ASC
      ''',
              variables: [
                Variable.withString(weekdaySql),
                Variable.withString(data.toIso8601String()),
              ],
            )
            .get();
    return rows
        .map(
          (row) => PrevisaoProduto(
            produtoId: row.read<int>('produto_id'),
            produto: row.read<String>('produto'),
            categoria: row.read<String>('categoria'),
            quantidadeSugerida: (row.data['media'] as num).toDouble(),
            amostras: row.read<int>('amostras'),
            estoqueAtual: (row.data['estoque_atual'] as num?)?.toDouble() ?? 0,
          ),
        )
        .toList();
  }
}

