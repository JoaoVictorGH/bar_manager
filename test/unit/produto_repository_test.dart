import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:drift/drift.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/shared/services/database_service.dart';
import 'package:bar_manager/features/produtos/data/repositories/categoria_repository_impl.dart';
import 'package:bar_manager/features/produtos/data/repositories/produto_repository_impl.dart';
import 'package:bar_manager/shared/services/failure.dart';

void main() {
  late AppDatabase database;
  late DatabaseService databaseService;
  late CategoriaRepositoryImpl categoriaRepo;
  late ProdutoRepositoryImpl produtoRepo;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    databaseService = DatabaseService(database);
    categoriaRepo = CategoriaRepositoryImpl(databaseService);
    produtoRepo = ProdutoRepositoryImpl(databaseService);
  });

  tearDown(() {
    database.close();
  });

  group('CategoriaRepository', () {
    test('create and list categorias', () async {
      await categoriaRepo.createCategoria('Bebidas');
      await categoriaRepo.createCategoria(
        'Alimentos',
        descricao: 'Comidas em geral',
      );
      final categorias = await categoriaRepo.getCategorias();
      expect(categorias.length, 2);
      expect(categorias[0].nome, 'Bebidas');
    });

    test('get categoria by id', () async {
      final created = await categoriaRepo.createCategoria('Teste');
      final found = await categoriaRepo.getCategoriaById(created.id);
      expect(found.nome, 'Teste');
    });

    test('delete categoria', () async {
      final created = await categoriaRepo.createCategoria('Temp');
      await categoriaRepo.deleteCategoria(created.id);
      final categorias = await categoriaRepo.getCategorias();
      expect(categorias.length, 0);
    });

    test('does not delete a categoria linked to produtos', () async {
      final categoria = await categoriaRepo.createCategoria('Com produto');
      await produtoRepo.createProduto(
        nome: 'Produto preservado',
        categoriaId: categoria.id,
        preco: 5,
        tipo: 'EC',
      );

      await expectLater(
        categoriaRepo.deleteCategoria(categoria.id),
        throwsA(isA<ValidationFailure>()),
      );

      expect((await categoriaRepo.getCategorias()).single.id, categoria.id);
      expect(
        (await produtoRepo.getProdutos()).single.nome,
        'Produto preservado',
      );
    });

    test('blocks a duplicate inactive categoria', () async {
      final categoria = await categoriaRepo.createCategoria('Espetos');
      await categoriaRepo.updateCategoria(categoria.id, ativo: false);

      await expectLater(
        categoriaRepo.createCategoria('  espetos  '),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('nÃ£o inativa categoria que ainda possui produto ativo', () async {
      final categoria = await categoriaRepo.createCategoria('Espetos');
      await produtoRepo.createProduto(
        nome: 'Carne',
        categoriaId: categoria.id,
        preco: 10,
        tipo: 'EC',
      );

      await expectLater(
        categoriaRepo.updateCategoria(categoria.id, ativo: false),
        throwsA(isA<ValidationFailure>()),
      );
      expect(
        (await categoriaRepo.getCategoriaById(categoria.id)).ativo,
        isTrue,
      );
    });
  });

  group('ProdutoRepository', () {
    late int catId;

    setUp(() async {
      final cat = await categoriaRepo.createCategoria('Teste');
      catId = cat.id;
    });

    test('create and list produtos', () async {
      await produtoRepo.createProduto(
        nome: 'Pastel',
        categoriaId: catId,
        preco: 8.0,
        tipo: 'EC',
      );
      final produtos = await produtoRepo.getProdutos();
      expect(produtos.length, 1);
      expect(produtos[0].nome, 'Pastel');
    });

    test('filter produtos by categoria', () async {
      final cat2 = await categoriaRepo.createCategoria('Outra');
      await produtoRepo.createProduto(
        nome: 'Produto 1',
        categoriaId: catId,
        preco: 5.0,
        tipo: 'EC',
      );
      await produtoRepo.createProduto(
        nome: 'Produto 2',
        categoriaId: cat2.id,
        preco: 10.0,
        tipo: 'M',
      );
      final filtered = await produtoRepo.getProdutos(categoriaId: catId);
      expect(filtered.length, 1);
      expect(filtered[0].nome, 'Produto 1');
    });

    test('update produto', () async {
      final p = await produtoRepo.createProduto(
        nome: 'Original',
        categoriaId: catId,
        preco: 5.0,
        tipo: 'EC',
      );
      await produtoRepo.updateProduto(p.id, nome: 'Atualizado', preco: 10.0);
      final updated = await produtoRepo.getProdutoById(p.id);
      expect(updated.nome, 'Atualizado');
      expect(updated.preco, 10.0);
    });

    test('delete produto', () async {
      final p = await produtoRepo.createProduto(
        nome: 'Temp',
        categoriaId: catId,
        preco: 1.0,
        tipo: 'EC',
      );
      await produtoRepo.deleteProduto(p.id);
      final produtos = await produtoRepo.getProdutos();
      expect(produtos.length, 0);
    });

    test('does not delete a produto that has stock history', () async {
      final produto = await produtoRepo.createProduto(
        nome: 'Usado',
        categoriaId: catId,
        preco: 8,
        tipo: 'EC',
      );
      await database
          .into(database.estoque)
          .insert(
            EstoqueCompanion.insert(
              produtoId: produto.id,
              quantidadeAtual: const Value(4),
            ),
          );

      await expectLater(
        produtoRepo.deleteProduto(produto.id),
        throwsA(isA<ValidationFailure>()),
      );

      expect((await produtoRepo.getProdutos()).single.id, produto.id);
      expect(
        (await database.select(database.estoque).get()).single.produtoId,
        produto.id,
      );
    });

    test('blocks a duplicate inactive product in the same category', () async {
      final produto = await produtoRepo.createProduto(
        nome: 'Carne',
        categoriaId: catId,
        preco: 8,
        tipo: 'EC',
      );
      await produtoRepo.updateProduto(produto.id, ativo: false);

      await expectLater(
        produtoRepo.createProduto(
          nome: ' carne ',
          categoriaId: catId,
          preco: 10,
          tipo: 'EC',
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('nÃ£o reativa produto dentro de categoria inativa', () async {
      final produto = await produtoRepo.createProduto(
        nome: 'Carne',
        categoriaId: catId,
        preco: 8,
        tipo: 'EC',
      );
      await produtoRepo.updateProduto(produto.id, ativo: false);
      await categoriaRepo.updateCategoria(catId, ativo: false);

      await expectLater(
        produtoRepo.updateProduto(produto.id, ativo: true),
        throwsA(isA<ValidationFailure>()),
      );
      expect((await produtoRepo.getProdutoById(produto.id)).ativo, isFalse);
    });
  });
}

