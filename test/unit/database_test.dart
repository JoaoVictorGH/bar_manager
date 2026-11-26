import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';

import 'package:bar_manager/core/database/app_database.dart';

void main() {
  late AppDatabase database;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() {
    database.close();
  });

  test('insert and retrieve categoria', () async {
    await database
        .into(database.categorias)
        .insert(CategoriasCompanion.insert(nome: 'Bebidas'));
    final categorias = await database.select(database.categorias).get();
    expect(categorias.length, 1);
    expect(categorias[0].nome, 'Bebidas');
  });

  test('insert and retrieve produto with categoria', () async {
    final catId = await database
        .into(database.categorias)
        .insert(CategoriasCompanion.insert(nome: 'Alimentos'));
    await database
        .into(database.produtos)
        .insert(
          ProdutosCompanion.insert(
            nome: 'Pastel de Carne',
            categoriaId: catId,
            preco: 8.0,
            tipo: 'EC',
          ),
        );
    final produtos = await database.select(database.produtos).get();
    expect(produtos.length, 1);
    expect(produtos[0].nome, 'Pastel de Carne');
    expect(produtos[0].preco, 8.0);
    expect(produtos[0].tipo, 'EC');
  });

  test('insert and query pedido with itens', () async {
    final catId = await database
        .into(database.categorias)
        .insert(CategoriasCompanion.insert(nome: 'Teste'));
    final prodId = await database
        .into(database.produtos)
        .insert(
          ProdutosCompanion.insert(
            nome: 'Produto Teste',
            categoriaId: catId,
            preco: 10.0,
            tipo: 'M',
          ),
        );
    final pedidoId = await database
        .into(database.pedidos)
        .insert(
          PedidosCompanion.insert(
            mesa: const Value('01'),
            status: 'em_andamento',
            dataAbertura: '2026-06-29',
          ),
        );
    await database
        .into(database.itensPedido)
        .insert(
          ItensPedidoCompanion.insert(
            pedidoId: pedidoId,
            produtoId: prodId,
            quantidade: 2,
            precoUnitario: 10.0,
            subtotal: 20.0,
          ),
        );
    final itens =
        await (database.select(database.itensPedido)
          ..where((t) => t.pedidoId.equals(pedidoId))).get();
    expect(itens.length, 1);
    expect(itens[0].quantidade, 2);
    expect(itens[0].subtotal, 20.0);
  });

  test('insert movimentacao estoque', () async {
    final catId = await database
        .into(database.categorias)
        .insert(CategoriasCompanion.insert(nome: 'Teste'));
    final prodId = await database
        .into(database.produtos)
        .insert(
          ProdutosCompanion.insert(
            nome: 'Produto Estoque',
            categoriaId: catId,
            preco: 5.0,
            tipo: 'EC',
          ),
        );
    await database
        .into(database.estoque)
        .insert(
          EstoqueCompanion.insert(
            produtoId: prodId,
            quantidadeAtual: const Value(50.0),
            quantidadeMinima: const Value(10.0),
          ),
        );
    await database
        .into(database.movimentacoesEstoque)
        .insert(
          MovimentacoesEstoqueCompanion.insert(
            produtoId: prodId,
            tipo: 'entrada',
            quantidade: 50.0,
            saldoAnterior: 0.0,
            saldoPosterior: 50.0,
          ),
        );
    final estoque = await database.select(database.estoque).get();
    expect(estoque.length, 1);
    expect(estoque[0].quantidadeAtual, 50.0);

    final movs = await database.select(database.movimentacoesEstoque).get();
    expect(movs.length, 1);
    expect(movs[0].tipo, 'entrada');
  });

  test('insert configuracoes', () async {
    await database
        .into(database.configuracoes)
        .insert(
          ConfiguracoesCompanion.insert(
            chave: 'teste_chave',
            valor: 'teste_valor',
          ),
        );
    final configs = await database.select(database.configuracoes).get();
    expect(configs.length, 4);
    final inserted = configs.firstWhere((c) => c.chave == 'teste_chave');
    expect(inserted.valor, 'teste_valor');
  });

  test('migraÃ§Ã£o 14 para 15 transforma saldo existente em lote legado', () async {
    await database.close();
    final upgraded = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          raw.execute('''
            CREATE TABLE produtos (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              preco_custo REAL NOT NULL DEFAULT 0
            )
          ''');
          raw.execute('''
            CREATE TABLE estoque (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              produto_id INTEGER NOT NULL UNIQUE,
              quantidade_atual REAL NOT NULL DEFAULT 0,
              quantidade_minima REAL NOT NULL DEFAULT 0,
              created_at INTEGER NOT NULL,
              updated_at INTEGER
            )
          ''');
          raw.execute('''
            CREATE TABLE insumos (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              nome TEXT NOT NULL,
              unidade TEXT NOT NULL,
              preco_atual REAL NOT NULL DEFAULT 0,
              descricao TEXT,
              ativo INTEGER NOT NULL DEFAULT 1,
              created_at INTEGER NOT NULL,
              updated_at INTEGER
            )
          ''');
          raw.execute(
            "INSERT INTO produtos (id, preco_custo) VALUES (1, 7.5)",
          );
          raw.execute('''
            INSERT INTO estoque (
              produto_id, quantidade_atual, quantidade_minima, created_at
            ) VALUES (1, 8, 2, 1786309200)
          ''');
          raw.execute('PRAGMA user_version = 14');
        },
      ),
    );
    addTearDown(upgraded.close);

    final lotes = await upgraded.select(upgraded.lotesEstoque).get();
    expect(lotes, hasLength(1));
    expect(lotes.single.origem, 'legado');
    expect(lotes.single.quantidadeInicial, 8);
    expect(lotes.single.quantidadeDisponivel, 8);
    expect(lotes.single.custoUnitario, 7.5);
    expect(lotes.single.valorTotal, 60);
  });

  test('migraÃ§Ã£o 15 para 16 preserva insumos e adiciona responsÃ¡vel padrÃ£o EC',
      () async {
    final upgraded = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          raw.execute('''
            CREATE TABLE insumos (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              nome TEXT NOT NULL,
              unidade TEXT NOT NULL,
              preco_atual REAL NOT NULL DEFAULT 0,
              descricao TEXT,
              ativo INTEGER NOT NULL DEFAULT 1,
              created_at INTEGER NOT NULL,
              updated_at INTEGER
            )
          ''');
          raw.execute("INSERT INTO insumos (id, nome, unidade, preco_atual, "
              "descricao, ativo, created_at, updated_at) VALUES "
              "(1, 'AÃ§Ãºcar', 'kg', 5.5, NULL, 1, 1786309200, NULL)");
          raw.execute('PRAGMA user_version = 15');
        },
      ),
    );
    addTearDown(upgraded.close);

    final insumos = await upgraded.select(upgraded.insumos).get();
    expect(insumos, hasLength(1));
    expect(insumos.single.nome, 'AÃ§Ãºcar');
    expect(insumos.single.precoAtual, 5.5);
    expect(insumos.single.responsavel, 'EC');
  });
}

