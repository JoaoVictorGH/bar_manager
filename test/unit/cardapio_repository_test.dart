import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/shared/services/database_service.dart';
import 'package:bar_manager/features/produtos/data/repositories/categoria_repository_impl.dart';
import 'package:bar_manager/features/produtos/data/repositories/produto_repository_impl.dart';
import 'package:bar_manager/features/cardapio/data/repositories/cardapio_repository_impl.dart';
import 'package:bar_manager/features/estoque/data/repositories/estoque_repository_impl.dart';
import 'package:bar_manager/core/constants/enums.dart';
import 'package:bar_manager/shared/services/failure.dart';

void main() {
  late AppDatabase database;
  late DatabaseService databaseService;
  late CardapioRepositoryImpl cardapioRepo;
  late int produtoId;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    databaseService = DatabaseService(database);
    cardapioRepo = CardapioRepositoryImpl(databaseService);

    final catRepo = CategoriaRepositoryImpl(databaseService);
    final prodRepo = ProdutoRepositoryImpl(databaseService);
    final cat = await catRepo.createCategoria('Bebidas');
    final prod = await prodRepo.createProduto(
      nome: 'Suco',
      categoriaId: cat.id,
      preco: 5.0,
      tipo: 'EC',
      controlaEstoque: true,
    );
    produtoId = prod.id;
    await EstoqueRepositoryImpl(databaseService).ajustarEstoque(
      produtoId,
      MovimentacaoTipo.entrada.value,
      20,
      'ProduÃ§Ã£o inicial',
    );
  });

  tearDown(() {
    database.close();
  });

  test('create and list cardapios', () async {
    await cardapioRepo.createCardapio('CardÃ¡pio do Dia', '2026-07-14');
    final list = await cardapioRepo.getCardapios();
    expect(list.length, 1);
    expect(list[0].nome, 'CardÃ¡pio do Dia');
  });

  test('nÃ£o reutiliza silenciosamente cardÃ¡pio ativo da mesma data', () async {
    final original = await cardapioRepo.createCardapio(
      'Original',
      '2026-07-14',
    );

    await expectLater(
      cardapioRepo.createCardapio('Duplicado', '2026-07-14'),
      throwsA(isA<ValidationFailure>()),
    );

    final cardapios = await cardapioRepo.getCardapios();
    expect(cardapios, hasLength(1));
    expect(cardapios.single.id, original.id);
    expect(cardapios.single.nome, 'Original');
  });

  test('get cardapio by id', () async {
    final c = await cardapioRepo.createCardapio('Teste', '2026-07-14');
    final found = await cardapioRepo.getCardapioById(c.id);
    expect(found, isNotNull);
    expect(found!.nome, 'Teste');
  });

  test('get cardapio ativo', () async {
    final now = DateTime.now();
    final hoje =
        '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    await cardapioRepo.createCardapio('CardÃ¡pio de hoje', hoje);
    final ativo = await cardapioRepo.getCardapioAtivo();
    expect(ativo, isNotNull);
    expect(ativo!.ativo, true);
  });

  test('nÃ£o usa cardÃ¡pio antigo quando hoje nÃ£o possui cardÃ¡pio', () async {
    await cardapioRepo.createCardapio('CardÃ¡pio antigo', '2020-01-01');
    expect(await cardapioRepo.getCardapioAtivo(), isNull);
  });

  test(
    'caixa aberto mantÃ©m o cardÃ¡pio do inÃ­cio do turno apÃ³s a virada',
    () async {
      final ontem = DateTime.now().subtract(const Duration(days: 1));
      final data =
          '${ontem.year}-${ontem.month.toString().padLeft(2, '0')}-${ontem.day.toString().padLeft(2, '0')}';
      await databaseService.caixa.create(
        (c) => c(dataAbertura: '$data 18:00', status: CaixaStatus.aberto.value),
      );
      final criado = await cardapioRepo.createCardapio('Turno noturno', data);

      expect((await cardapioRepo.getCardapioAtivo())?.id, criado.id);
    },
  );

  test('add item to cardapio', () async {
    final c = await cardapioRepo.createCardapio('Teste', '2026-07-14');
    final item = await cardapioRepo.addItemToCardapio(c.id, produtoId, 10, 5.0);
    expect(item.quantidadeDisponivel, 10);
    expect(item.preco, 5.0);

    final itens = await cardapioRepo.getCardapioItens(c.id);
    expect(itens.length, 1);
  });

  test('bloqueia inclusÃ£o de produto sem saldo no estoque', () async {
    final catRepo = CategoriaRepositoryImpl(databaseService);
    final prodRepo = ProdutoRepositoryImpl(databaseService);
    final cat = await catRepo.createCategoria('Espetos');
    final semSaldo = await prodRepo.createProduto(
      nome: 'Carne',
      categoriaId: cat.id,
      preco: 10,
      tipo: 'EC',
      controlaEstoque: true,
    );
    final cardapio = await cardapioRepo.createCardapio('Hoje', '2026-07-15');

    expect(
      () => cardapioRepo.addItemToCardapio(cardapio.id, semSaldo.id, 99, 10),
      throwsA(isA<ValidationFailure>()),
    );
  });

  test('quantidade do cardÃ¡pio nÃ£o pode superar o estoque', () async {
    final cardapio = await cardapioRepo.createCardapio('Hoje', '2026-07-15');
    expect(
      () => cardapioRepo.addItemToCardapio(cardapio.id, produtoId, 21, 5),
      throwsA(isA<ValidationFailure>()),
    );
  });

  test(
    'salvar vÃ¡rios itens faz rollback integral quando um Ã© invÃ¡lido',
    () async {
      final categoria =
          (await CategoriaRepositoryImpl(databaseService).getCategorias())
              .first;
      final semEstoque = await ProdutoRepositoryImpl(
        databaseService,
      ).createProduto(
        nome: 'Sem estoque',
        categoriaId: categoria.id,
        preco: 8,
        tipo: 'M',
      );
      final cardapio = await cardapioRepo.createCardapio(
        'SeleÃ§Ã£o atÃ´mica',
        '2026-07-16',
      );

      await expectLater(
        cardapioRepo.salvarItensCardapio(cardapio.id, {
          produtoId: 10,
          semEstoque.id: 1,
        }),
        throwsA(isA<ValidationFailure>()),
      );
      expect(await cardapioRepo.getCardapioItens(cardapio.id), isEmpty);
    },
  );

  test('copiar cardÃ¡pio sugere o estoque atual e usa o preÃ§o atual', () async {
    final anterior = await cardapioRepo.createCardapio(
      'Anterior',
      '2026-07-14',
    );
    await cardapioRepo.addItemToCardapio(anterior.id, produtoId, 7, 5);
    await ProdutoRepositoryImpl(
      databaseService,
    ).updateProduto(produtoId, preco: 6);

    final copiado = await cardapioRepo.copiarUltimoCardapio(
      nome: 'Novo',
      data: '2026-07-15',
    );
    final itens = await cardapioRepo.getCardapioItens(copiado.id);
    expect(itens.single.quantidadeDisponivel, 20);
    expect(itens.single.preco, 6);
    final anteriorAtualizado = await cardapioRepo.getCardapioById(anterior.id);
    expect(anteriorAtualizado!.ativo, isFalse);
    expect(anteriorAtualizado.arquivado, isTrue);
  });

  test('copiar sem cardÃ¡pio anterior nÃ£o cria registro vazio', () async {
    await expectLater(
      cardapioRepo.copiarUltimoCardapio(nome: 'Novo', data: '2026-07-15'),
      throwsA(isA<ValidationFailure>()),
    );

    expect(await cardapioRepo.getCardapios(), isEmpty);
  });

  test('copiar sem produtos elegÃ­veis nÃ£o ocupa a data', () async {
    final anterior = await cardapioRepo.createCardapio(
      'Anterior',
      '2026-07-14',
    );
    await cardapioRepo.addItemToCardapio(anterior.id, produtoId, 20, 5);
    await EstoqueRepositoryImpl(databaseService).ajustarEstoque(
      produtoId,
      MovimentacaoTipo.saida.value,
      20,
      'Esgotamento para teste',
    );

    await expectLater(
      cardapioRepo.copiarUltimoCardapio(nome: 'Novo', data: '2026-07-15'),
      throwsA(isA<ValidationFailure>()),
    );

    final cardapios = await cardapioRepo.getCardapios();
    expect(cardapios, hasLength(1));
    expect(cardapios.single.id, anterior.id);
    expect(cardapios.single.ativo, isTrue);
  });

  test('copiar nÃ£o reutiliza silenciosamente cardÃ¡pio da mesma data', () async {
    final existente = await cardapioRepo.createCardapio(
      'JÃ¡ criado',
      '2026-07-15',
    );

    await expectLater(
      cardapioRepo.copiarUltimoCardapio(nome: 'CÃ³pia', data: '2026-07-15'),
      throwsA(isA<ValidationFailure>()),
    );

    final cardapios = await cardapioRepo.getCardapios();
    expect(cardapios, hasLength(1));
    expect(cardapios.single.id, existente.id);
    expect(cardapios.single.nome, 'JÃ¡ criado');
  });

  test('cÃ³pia nÃ£o arquiva cardÃ¡pio de um caixa ainda aberto', () async {
    final anterior = await cardapioRepo.createCardapio(
      'Turno em andamento',
      '2026-07-14',
    );
    await cardapioRepo.addItemToCardapio(anterior.id, produtoId, 10, 5);
    await databaseService.caixa.create(
      (caixa) => caixa(
        dataAbertura: '2026-07-14 18:00',
        status: CaixaStatus.aberto.value,
      ),
    );

    await cardapioRepo.copiarUltimoCardapio(
      nome: 'Planejamento de amanhÃ£',
      data: '2026-07-15',
    );

    final anteriorAtualizado = await cardapioRepo.getCardapioById(anterior.id);
    expect(anteriorAtualizado!.ativo, isTrue);
    expect(anteriorAtualizado.arquivado, isFalse);
  });

  test('copiar cardÃ¡pio recupera item esgotado com o estoque atual', () async {
    final anterior = await cardapioRepo.createCardapio(
      'Anterior',
      '2026-07-14',
    );
    await cardapioRepo.addItemToCardapio(anterior.id, produtoId, 7, 5);
    await cardapioRepo.salvarItensCardapio(anterior.id, {produtoId: 0});

    final copiado = await cardapioRepo.copiarUltimoCardapio(
      nome: 'Novo',
      data: '2026-07-15',
    );
    final itens = await cardapioRepo.getCardapioItens(copiado.id);

    expect(itens.single.produtoId, produtoId);
    expect(itens.single.quantidadeDisponivel, 20);
  });

  test('addItemToCardapio upserts when same produto exists', () async {
    final c = await cardapioRepo.createCardapio('Teste', '2026-07-14');
    await cardapioRepo.addItemToCardapio(c.id, produtoId, 10, 5.0);
    final item2 = await cardapioRepo.addItemToCardapio(c.id, produtoId, 5, 5.0);
    expect(item2.quantidadeDisponivel, 5);

    final itens = await cardapioRepo.getCardapioItens(c.id);
    expect(itens.length, 1);
  });

  test('update item in cardapio', () async {
    final c = await cardapioRepo.createCardapio('Teste', '2026-07-14');
    final item = await cardapioRepo.addItemToCardapio(c.id, produtoId, 10, 5.0);
    final updated = await cardapioRepo.updateItemInCardapio(
      item.id,
      quantidadeDisponivel: 20,
      preco: 6.0,
    );
    expect(updated.quantidadeDisponivel, 20);
    expect(updated.preco, 5.0);
  });

  test('remove item from cardapio', () async {
    final c = await cardapioRepo.createCardapio('Teste', '2026-07-14');
    final item = await cardapioRepo.addItemToCardapio(c.id, produtoId, 10, 5.0);
    await cardapioRepo.removeItemFromCardapio(item.id);
    final itens = await cardapioRepo.getCardapioItens(c.id);
    expect(itens.length, 0);
  });

  test('arquivar cardapio', () async {
    final c = await cardapioRepo.createCardapio('Teste', '2026-07-14');
    final arquivado = await cardapioRepo.arquivarCardapio(c.id);
    expect(arquivado.ativo, false);
    expect(arquivado.arquivado, true);
  });

  test('nÃ£o arquiva o cardÃ¡pio de um caixa aberto', () async {
    final cardapio = await cardapioRepo.createCardapio(
      'Operacional',
      '2026-07-14',
    );
    await databaseService.caixa.create(
      (caixa) => caixa(
        dataAbertura: '2026-07-14 18:00',
        status: CaixaStatus.aberto.value,
      ),
    );

    await expectLater(
      cardapioRepo.arquivarCardapio(cardapio.id),
      throwsA(isA<ValidationFailure>()),
    );
    expect((await cardapioRepo.getCardapioById(cardapio.id))!.ativo, isTrue);
  });

  test('cardÃ¡pio arquivado antes da operaÃ§Ã£o pode ser reativado', () async {
    final criado = await cardapioRepo.createCardapio(
      'Planejamento',
      '2026-07-14',
    );
    await cardapioRepo.arquivarCardapio(criado.id);

    final reativado = await cardapioRepo.createCardapio(
      'Planejamento revisado',
      '2026-07-14',
    );

    expect(reativado.id, criado.id);
    expect(reativado.ativo, isTrue);
    expect(reativado.arquivado, isFalse);
    expect(reativado.nome, 'Planejamento revisado');
  });

  test('cardÃ¡pio ligado a um dia operacional nÃ£o pode ser excluÃ­do', () async {
    final criado = await cardapioRepo.createCardapio(
      'CardÃ¡pio do turno',
      '2026-07-14',
    );
    await databaseService.caixa.create(
      (c) =>
          c(dataAbertura: '2026-07-14 18:00', status: CaixaStatus.aberto.value),
    );

    await expectLater(
      cardapioRepo.deleteCardapio(criado.id),
      throwsA(isA<ValidationFailure>()),
    );
  });

  test('delete cardapio removes itens', () async {
    final c = await cardapioRepo.createCardapio('Teste', '2026-07-14');
    await cardapioRepo.addItemToCardapio(c.id, produtoId, 10, 5.0);
    await cardapioRepo.deleteCardapio(c.id);
    final list = await cardapioRepo.getCardapios();
    expect(list.length, 0);
  });

  test('getCardapioById returns null for nonexistent', () async {
    final found = await cardapioRepo.getCardapioById(999);
    expect(found, isNull);
  });

  test(
    'produto inativo nao pode voltar a ficar disponivel no cardapio',
    () async {
      final cardapio = await cardapioRepo.createCardapio(
        'Operacao',
        '2026-07-14',
      );
      final item = await cardapioRepo.addItemToCardapio(
        cardapio.id,
        produtoId,
        10,
        5,
      );
      await ProdutoRepositoryImpl(
        databaseService,
      ).updateProduto(produtoId, ativo: false);

      await expectLater(
        cardapioRepo.updateItemInCardapio(item.id, quantidadeDisponivel: 5),
        throwsA(isA<ValidationFailure>()),
      );
      await expectLater(
        cardapioRepo.salvarItensCardapio(cardapio.id, {produtoId: 5}),
        throwsA(isA<ValidationFailure>()),
      );

      await cardapioRepo.salvarItensCardapio(cardapio.id, {produtoId: 0});
      expect(
        (await cardapioRepo.getCardapioItens(
          cardapio.id,
        )).single.quantidadeDisponivel,
        0,
      );
    },
  );
}

