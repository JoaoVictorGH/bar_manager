import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:logger/logger.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Categorias,
    Produtos,
    Cardapios,
    ItensCardapio,
    Pedidos,
    ItensPedido,
    Estoque,
    MovimentacoesEstoque,
    LotesEstoque,
    AlocacoesLotePedido,
    Caixa,
    FechamentosCaixa,
    Relatorios,
    Configuracoes,
    Historico,
    Usuarios,
    KPIs,
    Insumos,
    ComprasInsumos,
    ProdutoInsumos,
    Despesas,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  static const databaseFileName = 'bar_manager_v1.db';

  Logger? _logger;

  set logger(Logger l) => _logger = l;

  @override
  int get schemaVersion => 16;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
        await _insertInitialData();
      },
      onUpgrade: (Migrator m, int from, int to) async {
        if (from < 2) {
          await m.addColumn(categorias, categorias.precoPadrao);
        }
        if (from < 3) {
          await m.addColumn(produtos, produtos.precoCusto);
        }
        if (from < 4) {
          await m.addColumn(pedidos, pedidos.tipoPagamento);
          await m.addColumn(pedidos, pedidos.receitaPix);
          await m.addColumn(pedidos, pedidos.receitaCartao);
          await m.addColumn(pedidos, pedidos.receitaDinheiro);
        }
        if (from < 5) {
          await m.addColumn(pedidos, pedidos.arquivado);
        }
        if (from < 6) {
          await m.createIndex(idxItensPedidoPedidoId);
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_itens_cardapio_cardapio_id '
            'ON itens_cardapio(cardapio_id)',
          );
          await m.createIndex(idxMovimentacoesEstoqueProdutoId);
        }
        if (from < 7) {
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_pedidos_status_abertura ON pedidos(status, data_abertura)',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_pedidos_status_fechamento ON pedidos(status, data_fechamento)',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_pedidos_arquivado ON pedidos(arquivado)',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_produtos_tipo ON produtos(tipo)',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_produtos_ativo ON produtos(ativo)',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_categorias_ativo ON categorias(ativo)',
          );
        }
        if (from < 8) {
          await m.createTable(insumos);
          await m.createTable(produtoInsumos);
          await m.createTable(despesas);
        }
        if (from < 9) {
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_produto_insumos_produto_id ON produto_insumos(produto_id)',
          );
        }
        if (from < 10) {
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_pedidos_data_abertura ON pedidos(data_abertura)',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_despesas_data ON despesas(data)',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_itens_pedido_produto_id ON itens_pedido(produto_id)',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_produtos_categoria_id ON produtos(categoria_id)',
          );
        }
        if (from < 11) {
          await m.addColumn(produtos, produtos.markupPercentual);
          await m.addColumn(produtos, produtos.rendimentoLote);
          await m.addColumn(pedidos, pedidos.troco);
          await m.addColumn(pedidos, pedidos.caixaId);
          await m.addColumn(pedidos, pedidos.pedidoOrigemId);
          await m.addColumn(itensPedido, itensPedido.produtoNomeSnapshot);
          await m.addColumn(itensPedido, itensPedido.categoriaNomeSnapshot);
          await m.addColumn(itensPedido, itensPedido.produtoTipoSnapshot);
          await m.addColumn(itensPedido, itensPedido.custoUnitarioSnapshot);
          await m.addColumn(itensPedido, itensPedido.markupSnapshot);
          await m.addColumn(caixa, caixa.dinheiroEsperado);
          await m.addColumn(caixa, caixa.dinheiroContado);
          await m.addColumn(caixa, caixa.diferencaCaixa);
          await m.createTable(comprasInsumos);
          await customStatement(
            'CREATE UNIQUE INDEX IF NOT EXISTS idx_cardapios_data_unique ON cardapios(data)',
          );
          await customStatement(
            'CREATE UNIQUE INDEX IF NOT EXISTS idx_produto_insumo_unique ON produto_insumos(produto_id, insumo_id)',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_compras_insumo_data ON compras_insumos(insumo_id, data_compra)',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_pedidos_caixa ON pedidos(caixa_id, status)',
          );
        }
        if (from < 12) {
          await m.addColumn(pedidos, pedidos.desconto);
        }
        if (from < 13) {
          await m.addColumn(kPIs, kPIs.custoProdutos);
          await m.addColumn(kPIs, kPIs.totalDespesas);
          await m.addColumn(kPIs, kPIs.totalDescontos);
        }
        if (from < 14) {
          await m.addColumn(despesas, despesas.diaOperacional);
          await customStatement('''
            UPDATE despesas
            SET dia_operacional = COALESCE(
              (
                SELECT SUBSTR(cx.data_abertura, 1, 10)
                FROM caixa cx
                WHERE cx.data_abertura <= despesas.data
                  AND (
                    cx.data_fechamento IS NULL
                    OR cx.data_fechamento >= despesas.data
                  )
                ORDER BY cx.data_abertura DESC
                LIMIT 1
              ),
              SUBSTR(data, 1, 10)
            )
            WHERE dia_operacional = ''
            ''');
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_despesas_dia_operacional '
            'ON despesas(dia_operacional)',
          );
          await customStatement(
            'CREATE UNIQUE INDEX IF NOT EXISTS '
            'idx_itens_cardapio_cardapio_produto_unique '
            'ON itens_cardapio(cardapio_id, produto_id)',
          );
        }
        if (from < 15) {
          await m.createTable(lotesEstoque);
          await m.createTable(alocacoesLotePedido);
          await customStatement('''
            INSERT INTO lotes_estoque (
              produto_id, origem, quantidade_inicial, quantidade_disponivel,
              custo_unitario, valor_total, observacao, data_entrada, created_at
            )
            SELECT e.produto_id, 'legado', e.quantidade_atual,
              e.quantidade_atual, COALESCE(p.preco_custo, 0),
              e.quantidade_atual * COALESCE(p.preco_custo, 0),
              'Saldo anterior Ã  gestÃ£o por lotes',
              COALESCE(
                e.updated_at,
                e.created_at,
                CAST(strftime('%s', 'now') AS INTEGER)
              ),
              CAST(strftime('%s', 'now') AS INTEGER)
            FROM estoque e
            JOIN produtos p ON p.id = e.produto_id
            WHERE e.quantidade_atual > 0
            ''');
        }
        if (from < 16) {
          await m.addColumn(insumos, insumos.responsavel);
        }
      },
      beforeOpen: (details) async {
        await customStatement('PRAGMA foreign_keys = ON');
        if (details.wasCreated) {
          _logger?.i('Database created');
        } else {
          _logger?.i('Database opened');
        }
      },
    );
  }

Future<void> _insertInitialData() async {
    await into(configuracoes).insert(
      ConfiguracoesCompanion(
        chave: const Value('nome_estabelecimento'),
        valor: const Value('Meu Estabelecimento'),
      ),
    );
    await into(configuracoes).insert(
      ConfiguracoesCompanion(
        chave: const Value('backup_automatico_semanal'),
        valor: const Value('true'),
      ),
    );
    await into(configuracoes).insert(
      ConfiguracoesCompanion(
        chave: const Value('tema'),
        valor: const Value('sistema'),
      ),
    );
  }

  static Future<QueryExecutor> _createExecutor() async {
    if (Platform.isAndroid || Platform.isWindows || Platform.isLinux) {
      final dbFolder = await getApplicationDocumentsDirectory();
      final file = File(p.join(dbFolder.path, databaseFileName));
      return NativeDatabase(file);
    }
    return NativeDatabase.memory();
  }

  static Future<AppDatabase> create({Logger? logger}) async {
    final executor = await _createExecutor();
    final db = AppDatabase(executor);
    if (logger != null) db.logger = logger;
    // Abre e migra o banco antes de montar as telas. Assim, uma falha de
    // inicializaÃ§Ã£o nÃ£o aparece depois como erro independente em cada mÃ³dulo.
    await db.customSelect('SELECT 1').get();
    return db;
  }
}

