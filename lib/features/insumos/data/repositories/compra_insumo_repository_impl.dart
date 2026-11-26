import 'package:drift/drift.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/features/insumos/domain/repositories/compra_insumo_repository.dart';
import 'package:bar_manager/features/insumos/domain/services/unidade_conversor.dart';
import 'package:bar_manager/shared/services/database_service.dart';
import 'package:bar_manager/shared/services/failure.dart';
import 'package:bar_manager/core/utils/money.dart';

class CompraInsumoRepositoryImpl implements CompraInsumoRepository {
  CompraInsumoRepositoryImpl(this._db);

  final DatabaseService _db;

  @override
  Future<List<ComprasInsumo>> getCompras({int? insumoId}) async {
    final query = _db.db.select(_db.db.comprasInsumos)
      ..orderBy([(t) => OrderingTerm.desc(t.dataCompra)]);
    if (insumoId != null) {
      query.where((t) => t.insumoId.equals(insumoId));
    }
    return query.get();
  }

  @override
  Future<ComprasInsumo> registrarCompra({
    required int insumoId,
    required double quantidade,
    required String unidadeCompra,
    required double valorTotal,
    required DateTime dataCompra,
    double? conteudoPorEmbalagem,
    String? observacoes,
  }) async {
    if (!quantidade.isFinite || quantidade <= 0) {
      throw const ValidationFailure(
        'A quantidade comprada deve ser maior que zero.',
      );
    }
    if (!valorTotal.isFinite || valorTotal <= 0) {
      throw ValidationFailure('O valor total deve ser maior que zero.');
    }
    final hoje = DateTime.now();
    final diaAtual = DateTime(hoje.year, hoje.month, hoje.day);
    final diaCompra = DateTime(
      dataCompra.year,
      dataCompra.month,
      dataCompra.day,
    );
    if (diaCompra.isAfter(diaAtual)) {
      throw const ValidationFailure('A data da compra nÃ£o pode ser futura.');
    }

    return _db.db.transaction(() async {
      final insumos =
          await (_db.db.select(_db.db.insumos)
            ..where((t) => t.id.equals(insumoId))).get();
      if (insumos.isEmpty) {
        throw NotFoundFailure('Insumo nÃ£o encontrado.');
      }
      final insumo = insumos.first;
      if (!insumo.ativo) {
        throw const ValidationFailure(
          'Reative o insumo antes de registrar uma nova compra.',
        );
      }
      final compraEmPacote = unidadeCompra.trim().toLowerCase() == 'pacote';
      final baseTambemPacote = insumo.unidade == 'pacote';
      late final double quantidadeBase;
      if (compraEmPacote && !baseTambemPacote) {
        if (conteudoPorEmbalagem == null ||
            !conteudoPorEmbalagem.isFinite ||
            conteudoPorEmbalagem <= 0) {
          throw ValidationFailure(
            'Informe quanto cada pacote contÃ©m em ${insumo.unidade}.',
          );
        }
        quantidadeBase = quantidade * conteudoPorEmbalagem;
      } else {
        quantidadeBase = UnidadeConversor.paraUnidadeBase(
          quantidade: quantidade,
          unidadeCompra: unidadeCompra,
          unidadeBase: insumo.unidade,
        );
      }
      final valorNormalizado = Money.normalize(valorTotal);
      // O custo de g/ml pode ser menor que um centavo. Arredondar aqui faria
      // pequenas quantidades desaparecerem da ficha tÃ©cnica; dinheiro sÃ³ Ã©
      // normalizado para centavos no custo final do produto.
      final custoUnitario = double.parse(
        (valorNormalizado / quantidadeBase).toStringAsFixed(6),
      );

      final id = await _db.db
          .into(_db.db.comprasInsumos)
          .insert(
            ComprasInsumosCompanion.insert(
              insumoId: insumoId,
              quantidadeCompra: quantidade,
              unidadeCompra: unidadeCompra,
              valorTotal: valorNormalizado,
              quantidadeBase: quantidadeBase,
              custoUnitarioBase: custoUnitario,
              dataCompra: dataCompra,
              observacoes: Value(observacoes),
            ),
          );

      final compraMaisRecente =
          await (_db.db.select(_db.db.comprasInsumos)
                ..where((compra) => compra.insumoId.equals(insumoId))
                ..orderBy([
                  (compra) => OrderingTerm.desc(compra.dataCompra),
                  (compra) => OrderingTerm.desc(compra.id),
                ])
                ..limit(1))
              .getSingle();

      await (_db.db.update(_db.db.insumos)
        ..where((t) => t.id.equals(insumoId))).write(
        InsumosCompanion(
          precoAtual: Value(compraMaisRecente.custoUnitarioBase),
          updatedAt: Value(DateTime.now()),
        ),
      );

      await _recalcularCustosImpactadosSemTransacao(insumoId);

      return (_db.db.select(_db.db.comprasInsumos)
        ..where((t) => t.id.equals(id))).getSingle();
    });
  }

  @override
  Future<List<Produto>> getProdutosImpactados(int insumoId) async {
    final ids =
        await _db.db
            .customSelect(
              'SELECT DISTINCT produto_id FROM produto_insumos WHERE insumo_id = ?',
              variables: [Variable.withInt(insumoId)],
            )
            .get();
    if (ids.isEmpty) return const [];
    final produtoIds = ids.map((row) => row.read<int>('produto_id')).toList();
    return (_db.db.select(_db.db.produtos)
          ..where((produto) => produto.id.isIn(produtoIds))
          ..orderBy([(produto) => OrderingTerm.asc(produto.nome)]))
        .get();
  }

  @override
  Future<void> recalcularCustosImpactados(int insumoId) async {
    await _db.db.transaction(
      () => _recalcularCustosImpactadosSemTransacao(insumoId),
    );
  }

  Future<void> _recalcularCustosImpactadosSemTransacao(int insumoId) async {
    final produtos =
        await _db.db
            .customSelect(
              'SELECT DISTINCT produto_id FROM produto_insumos WHERE insumo_id = ?',
              variables: [Variable.withInt(insumoId)],
            )
            .get();
    for (final row in produtos) {
      final produtoId = row.read<int>('produto_id');
      final custoRow =
          await _db.db
              .customSelect(
                '''
                SELECT COALESCE(SUM(pi.quantidade * i.preco_atual), 0) /
                  CASE WHEN p.rendimento_lote > 0
                    THEN p.rendimento_lote ELSE 1 END AS custo
                FROM produtos p
                LEFT JOIN produto_insumos pi ON pi.produto_id = p.id
                LEFT JOIN insumos i ON i.id = pi.insumo_id
                WHERE p.id = ?
                ''',
                variables: [Variable.withInt(produtoId)],
              )
              .getSingle();
      await (_db.db.update(_db.db.produtos)
        ..where((t) => t.id.equals(produtoId))).write(
        ProdutosCompanion(
          precoCusto: Value(
            Money.normalize((custoRow.data['custo'] as num).toDouble()),
          ),
          updatedAt: Value(DateTime.now()),
        ),
      );
    }
  }
}

