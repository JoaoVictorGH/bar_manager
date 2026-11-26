import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/core/constants/enums.dart';
import 'package:bar_manager/shared/services/database_service.dart';
import 'package:bar_manager/features/produtos/data/repositories/categoria_repository_impl.dart';
import 'package:bar_manager/features/produtos/data/repositories/produto_repository_impl.dart';
import 'package:drift/drift.dart';

void main() {
  late AppDatabase database;
  late DatabaseService databaseService;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    databaseService = DatabaseService(database);
  });

  tearDown(() {
    database.close();
  });

  test('criar insumo e vincular a produto', () async {
    // Create an insumo
    final insumoId = await databaseService.insumos.create(
      (c) => c(
        nome: 'PÃ£o SÃ­rio',
        unidade: 'un',
        precoAtual: Value(0.5),
        ativo: Value(true),
      ),
    );

    // Create a category and product
    final catRepo = CategoriaRepositoryImpl(databaseService);
    final cat = await catRepo.createCategoria('Lanches');
    final prodRepo = ProdutoRepositoryImpl(databaseService);
    final prod = await prodRepo.createProduto(
      nome: 'Kebab',
      categoriaId: cat.id,
      preco: 18.0,
      tipo: ProdutoTipo.ec.value,
    );

    // Link insumo to product via ProdutoInsumos
    await databaseService.produtoInsumos.create(
      (c) => c(produtoId: prod.id, insumoId: insumoId, quantidade: 2),
    );

    // Verify the link
    final links =
        await databaseService.produtoInsumos
            .filter((f) => f.produtoId.id.equals(prod.id))
            .get();
    expect(links.length, 1);
    expect(links[0].quantidade, 2.0);

    // Verify insumo can be retrieved
    final insumos = await databaseService.insumos.get();
    expect(insumos.length, 1);
    expect(insumos[0].nome, 'PÃ£o SÃ­rio');
    expect(insumos[0].precoAtual, 0.5);
  });

  test('atualizar e excluir insumo', () async {
    final insumoId = await databaseService.insumos.create(
      (c) => c(
        nome: 'Carne',
        unidade: 'kg',
        precoAtual: Value(30.0),
        ativo: Value(true),
      ),
    );

    // Update
    await databaseService.insumos
        .filter((f) => f.id.equals(insumoId))
        .update((c) => c(precoAtual: Value(35.0)));

    final updated =
        await databaseService.insumos
            .filter((f) => f.id.equals(insumoId))
            .get();
    expect(updated.first.precoAtual, 35.0);

    // Delete
    await databaseService.insumos.filter((f) => f.id.equals(insumoId)).delete();

    final after = await databaseService.insumos.get();
    expect(after.length, 0);
  });

  test('mÃºltiplos insumos vinculados ao mesmo produto', () async {
    final insumo1 = await databaseService.insumos.create(
      (c) => c(
        nome: 'PÃ£o',
        unidade: 'un',
        precoAtual: Value(0.5),
        ativo: Value(true),
      ),
    );
    final insumo2 = await databaseService.insumos.create(
      (c) => c(
        nome: 'Carne',
        unidade: 'kg',
        precoAtual: Value(30.0),
        ativo: Value(true),
      ),
    );

    final catRepo = CategoriaRepositoryImpl(databaseService);
    final cat = await catRepo.createCategoria('Lanches');
    final prodRepo = ProdutoRepositoryImpl(databaseService);
    final prod = await prodRepo.createProduto(
      nome: 'Kebab',
      categoriaId: cat.id,
      preco: 18.0,
      tipo: ProdutoTipo.ec.value,
    );

    await databaseService.produtoInsumos.create(
      (c) => c(produtoId: prod.id, insumoId: insumo1, quantidade: 1),
    );
    await databaseService.produtoInsumos.create(
      (c) => c(produtoId: prod.id, insumoId: insumo2, quantidade: 0.3),
    );

    final links =
        await databaseService.produtoInsumos
            .filter((f) => f.produtoId.id.equals(prod.id))
            .get();
    expect(links.length, 2);

    // Expected cost: 1 * 0.5 + 0.3 * 30.0 = 0.5 + 9.0 = 9.5
  });
}

