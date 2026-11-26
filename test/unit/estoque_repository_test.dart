import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/shared/services/database_service.dart';
import 'package:bar_manager/features/produtos/data/repositories/categoria_repository_impl.dart';
import 'package:bar_manager/features/produtos/data/repositories/produto_repository_impl.dart';
import 'package:bar_manager/features/estoque/data/repositories/estoque_repository_impl.dart';
import 'package:bar_manager/features/estoque/domain/repositories/estoque_repository.dart';
import 'package:bar_manager/shared/services/failure.dart';

void main() {
  late AppDatabase database;
  late DatabaseService databaseService;
  late EstoqueRepositoryImpl estoqueRepo;
  late int produtoId;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    databaseService = DatabaseService(database);
    estoqueRepo = EstoqueRepositoryImpl(databaseService);

    final catRepo = CategoriaRepositoryImpl(databaseService);
    final prodRepo = ProdutoRepositoryImpl(databaseService);
    final cat = await catRepo.createCategoria('Teste');
    final prod = await prodRepo.createProduto(
      nome: 'Produto Estoque',
      categoriaId: cat.id,
      preco: 10.0,
      tipo: 'EC',
      controlaEstoque: true,
    );
    produtoId = prod.id;
  });

  tearDown(() {
    database.close();
  });

  test('ajustarEstoque entrada cria registro', () async {
    final result = await estoqueRepo.ajustarEstoque(
      produtoId,
      'entrada',
      50,
      'Entrada inicial',
    );
    expect(result.quantidadeAtual, 50);
  });

  test('ajustarEstoque entrada acumula valores', () async {
    await estoqueRepo.ajustarEstoque(produtoId, 'entrada', 30, null);
    await estoqueRepo.ajustarEstoque(produtoId, 'entrada', 20, null);
    final result = await estoqueRepo.getEstoqueByProdutoId(produtoId);
    expect(result!.quantidadeAtual, 50);
    final movimentos = await estoqueRepo.getMovimentacoes(produtoId);
    expect(movimentos.length, 2);
    expect(movimentos.first.saldoPosterior, 50);
  });

  test('estoque final rejeita quantidade fracionada', () async {
    await expectLater(
      estoqueRepo.ajustarEstoque(produtoId, 'entrada', 1.5, null),
      throwsA(isA<ValidationFailure>()),
    );
    expect(await estoqueRepo.getEstoqueByProdutoId(produtoId), isNull);
    expect(await estoqueRepo.getMovimentacoes(produtoId), isEmpty);
  });

  test('ajustarEstoque saida deduz valores', () async {
    await estoqueRepo.ajustarEstoque(produtoId, 'entrada', 50, null);
    await estoqueRepo.ajustarEstoque(produtoId, 'saida', 20, null);
    final result = await estoqueRepo.getEstoqueByProdutoId(produtoId);
    expect(result!.quantidadeAtual, 30);
  });

  test(
    'ajustarEstoque saida com saldo insuficiente lanÃ§a ValidationFailure',
    () async {
      await estoqueRepo.ajustarEstoque(produtoId, 'entrada', 10, null);
      expect(
        () => estoqueRepo.ajustarEstoque(produtoId, 'saida', 20, null),
        throwsA(isA<ValidationFailure>()),
      );
    },
  );

  test('ajustarEstoque saida sem estoque lanÃ§a ValidationFailure', () async {
    expect(
      () => estoqueRepo.ajustarEstoque(produtoId, 'saida', 5, null),
      throwsA(isA<ValidationFailure>()),
    );
  });

  test('getEstoqueByProdutoId retorna null se nÃ£o existe', () async {
    final result = await estoqueRepo.getEstoqueByProdutoId(999);
    expect(result, isNull);
  });

  test('deleteEstoque preserva estoque que possui movimentaÃ§Ãµes', () async {
    await estoqueRepo.ajustarEstoque(produtoId, 'entrada', 100, null);
    await expectLater(
      estoqueRepo.deleteEstoque(produtoId),
      throwsA(isA<ValidationFailure>()),
    );

    final estoque = await estoqueRepo.getEstoqueByProdutoId(produtoId);
    expect(estoque?.quantidadeAtual, 100);

    final movs =
        await databaseService.movimentacoesEstoque
            .filter((f) => f.produtoId.id.equals(produtoId))
            .get();
    expect(movs.length, 1);
  });

  test('updateQuantidadeMinima atualiza valor', () async {
    await estoqueRepo.ajustarEstoque(produtoId, 'entrada', 50, null);
    final updated = await estoqueRepo.updateQuantidadeMinima(produtoId, 10);
    expect(updated.quantidadeMinima, 10);
  });

  test('getEstoques lista todos', () async {
    await estoqueRepo.ajustarEstoque(produtoId, 'entrada', 30, null);
    final list = await estoqueRepo.getEstoques();
    expect(list.length, 1);
    expect(list[0].quantidadeAtual, 30);
  });

  test('movimentacao manual exige produto ativo', () async {
    await ProdutoRepositoryImpl(
      databaseService,
    ).updateProduto(produtoId, ativo: false);

    await expectLater(
      estoqueRepo.ajustarEstoque(produtoId, 'entrada', 10, null),
      throwsA(isA<ValidationFailure>()),
    );
    expect(await estoqueRepo.getEstoqueByProdutoId(produtoId), isNull);
  });

  test('entradas compradas criam lotes e saÃ­da consome por FIFO', () async {
    await estoqueRepo.ajustarEstoque(
      produtoId,
      'entrada',
      5,
      'Compra 1',
      origem: OrigemEntradaEstoque.compraPronta,
      valorTotalEntrada: 50,
    );
    await estoqueRepo.ajustarEstoque(
      produtoId,
      'entrada',
      5,
      'Compra 2',
      origem: OrigemEntradaEstoque.compraPronta,
      valorTotalEntrada: 100,
    );

    final pedidoId = await database.into(database.pedidos).insert(
      PedidosCompanion.insert(
        status: 'em_andamento',
        dataAbertura: '2026-08-09 18:00:00',
      ),
    );
    final consumo = await estoqueRepo.consumirFifoParaPedido(
      produtoId,
      7,
      pedidoId,
    );

    expect(consumo.alocacoes, hasLength(2));
    expect(consumo.alocacoes[0].quantidade, 5);
    expect(consumo.alocacoes[0].custoUnitario, 10);
    expect(consumo.alocacoes[1].quantidade, 2);
    expect(consumo.alocacoes[1].custoUnitario, 20);
    expect(consumo.custoUnitarioMedio, closeTo(90 / 7, 0.000001));

    final lotes = (await estoqueRepo.getLotes(produtoId)).reversed.toList();
    expect(lotes[0].quantidadeDisponivel, 0);
    expect(lotes[1].quantidadeDisponivel, 3);
    expect((await estoqueRepo.getEstoqueByProdutoId(produtoId))!.quantidadeAtual, 3);
  });

  test('compra pronta exige valor total vÃ¡lido', () async {
    await expectLater(
      estoqueRepo.ajustarEstoque(
        produtoId,
        'entrada',
        5,
        null,
        origem: OrigemEntradaEstoque.compraPronta,
        valorTotalEntrada: -1,
      ),
      throwsA(isA<ValidationFailure>()),
    );
  });
}

