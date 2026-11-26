import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/core/constants/enums.dart';
import 'package:bar_manager/shared/services/database_service.dart';
import 'package:bar_manager/features/produtos/data/repositories/categoria_repository_impl.dart';
import 'package:bar_manager/features/produtos/data/repositories/produto_repository_impl.dart';
import 'package:bar_manager/features/estoque/data/repositories/estoque_repository_impl.dart';
import 'package:bar_manager/features/pedidos/data/repositories/pedido_repository_impl.dart';
import 'package:bar_manager/features/pedidos/domain/usecases/create_pedido.dart';
import 'package:bar_manager/features/pedidos/domain/usecases/finalizar_pedido.dart';
import 'package:bar_manager/features/caixa/data/repositories/caixa_repository_impl.dart';
import 'package:bar_manager/features/caixa/domain/usecases/abrir_caixa.dart';
import 'package:bar_manager/features/caixa/domain/usecases/fechar_caixa.dart';
import 'package:bar_manager/features/cardapio/data/repositories/cardapio_repository_impl.dart';

void main() {
  late AppDatabase database;
  late DatabaseService databaseService;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    databaseService = DatabaseService(database);
  });

  tearDown(() {
    database.close();
  });

  group('CreatePedidoUseCase', () {
    test('cria pedido com sucesso', () async {
      await CaixaRepositoryImpl(
        databaseService,
      ).abrirCaixa('2026-07-25 18:00', 0);
      final repo = PedidoRepositoryImpl(
        databaseService,
        EstoqueRepositoryImpl(databaseService),
      );
      final useCase = CreatePedidoUseCase(repo);

      final pedido = await useCase(
        CreatePedidoParams(mesa: '10', dataAbertura: '2026-07-25 19:00'),
      );

      expect(pedido.status, PedidoStatus.emAndamento.value);
      expect(pedido.mesa, '10');
      expect(pedido.valorTotal, 0);
    });

    test('cria pedido sem mesa', () async {
      await CaixaRepositoryImpl(
        databaseService,
      ).abrirCaixa('2026-07-25 18:00', 0);
      final repo = PedidoRepositoryImpl(
        databaseService,
        EstoqueRepositoryImpl(databaseService),
      );
      final useCase = CreatePedidoUseCase(repo);

      final pedido = await useCase(
        CreatePedidoParams(dataAbertura: '2026-07-25 19:00'),
      );

      expect(pedido.mesa, isNull);
    });
  });

  group('FinalizarPedidoUseCase', () {
    test('finaliza pedido com sucesso', () async {
      await CaixaRepositoryImpl(
        databaseService,
      ).abrirCaixa('2026-07-25 18:00', 0);
      final catRepo = CategoriaRepositoryImpl(databaseService);
      final prodRepo = ProdutoRepositoryImpl(databaseService);
      final cat = await catRepo.createCategoria('Teste');
      final prod = await prodRepo.createProduto(
        nome: 'Item',
        categoriaId: cat.id,
        preco: 10.0,
        tipo: ProdutoTipo.ec.value,
      );
      await EstoqueRepositoryImpl(databaseService).ajustarEstoque(
        prod.id,
        MovimentacaoTipo.entrada.value,
        50,
        'Estoque de teste',
      );
      final cardapio = await CardapioRepositoryImpl(
        databaseService,
      ).createCardapio('CardÃ¡pio do teste', '2026-07-25');
      await CardapioRepositoryImpl(
        databaseService,
      ).addItemToCardapio(cardapio.id, prod.id, 50, prod.preco);

      final pedidoRepo = PedidoRepositoryImpl(
        databaseService,
        EstoqueRepositoryImpl(databaseService),
      );
      final useCase = FinalizarPedidoUseCase(pedidoRepo);

      final pedido = await pedidoRepo.createPedido(dataAbertura: '2026-07-25');
      await pedidoRepo.addItemToPedido(pedido.id, prod.id, 3, 10.0);

      final finalizado = await useCase(
        FinalizarPedidoParams(
          pedidoId: pedido.id,
          dataFechamento: '2026-07-25 20:00',
          valorTotal: 30.0,
          tipoPagamento: 'dinheiro',
          receitaDinheiro: 30.0,
        ),
      );

      expect(finalizado.status, PedidoStatus.finalizado.value);
      expect(finalizado.valorTotal, 30.0);
    });

    test('rejeita valor negativo', () async {
      await CaixaRepositoryImpl(
        databaseService,
      ).abrirCaixa('2026-07-25 18:00', 0);
      final pedidoRepo = PedidoRepositoryImpl(
        databaseService,
        EstoqueRepositoryImpl(databaseService),
      );
      final useCase = FinalizarPedidoUseCase(pedidoRepo);

      final pedido = await pedidoRepo.createPedido(dataAbertura: '2026-07-25');

      expect(
        () => useCase(
          FinalizarPedidoParams(
            pedidoId: pedido.id,
            dataFechamento: '2026-07-25 20:00',
            valorTotal: -10.0,
          ),
        ),
        throwsA(isA<ArgumentError>()),
      );
    });
  });

  group('AbrirCaixaUseCase', () {
    test('abri caixa com sucesso', () async {
      final repo = CaixaRepositoryImpl(databaseService);
      final useCase = AbrirCaixaUseCase(repo);

      final caixa = await useCase(
        AbrirCaixaParams(dataAbertura: '2026-07-25 10:00', saldoInicial: 150.0),
      );

      expect(caixa.status, CaixaStatus.aberto.value);
      expect(caixa.saldoInicial, 150.0);
    });

    test('rejeita abrir caixa se jÃ¡ existe aberto', () async {
      final repo = CaixaRepositoryImpl(databaseService);
      final useCase = AbrirCaixaUseCase(repo);

      await useCase(
        AbrirCaixaParams(dataAbertura: '2026-07-25 10:00', saldoInicial: 100.0),
      );

      expect(
        () => useCase(
          AbrirCaixaParams(
            dataAbertura: '2026-07-25 11:00',
            saldoInicial: 50.0,
          ),
        ),
        throwsA(isA<StateError>()),
      );
    });
  });

  group('FecharCaixaUseCase', () {
    test('fecha caixa com sucesso', () async {
      final catRepo = CategoriaRepositoryImpl(databaseService);
      final prodRepo = ProdutoRepositoryImpl(databaseService);
      final cat = await catRepo.createCategoria('Teste');
      final prod = await prodRepo.createProduto(
        nome: 'Item',
        categoriaId: cat.id,
        preco: 20.0,
        tipo: ProdutoTipo.m.value,
      );
      await EstoqueRepositoryImpl(databaseService).ajustarEstoque(
        prod.id,
        MovimentacaoTipo.entrada.value,
        50,
        'Estoque de teste',
      );
      final pedidoRepo = PedidoRepositoryImpl(
        databaseService,
        EstoqueRepositoryImpl(databaseService),
      );
      final caixaRepo = CaixaRepositoryImpl(databaseService);
      final useCase = FecharCaixaUseCase(caixaRepo);

      await caixaRepo.abrirCaixa('2026-07-25 10:00', 100.0);
      final cardapio = await CardapioRepositoryImpl(
        databaseService,
      ).createCardapio('CardÃ¡pio do teste', '2026-07-25');
      await CardapioRepositoryImpl(
        databaseService,
      ).addItemToCardapio(cardapio.id, prod.id, 40, prod.preco);
      final caixa = await caixaRepo.getCaixaAberto();

      final pedido = await pedidoRepo.createPedido(
        dataAbertura: '2026-07-25 10:30',
      );
      await pedidoRepo.addItemToPedido(pedido.id, prod.id, 3, 20.0);
      await pedidoRepo.finalizarPedido(
        pedido.id,
        '2026-07-25 11:00',
        60.0,
        tipoPagamento: 'Pix',
        receitaPix: 60,
      );

      final fechado = await useCase(
        FecharCaixaParams(
          caixaId: caixa!.id,
          dataFechamento: '2026-07-25 18:00',
          saldoFinal: 160.0,
          receitaEc: 0,
          receitaM: 60.0,
          receitaTotal: 60.0,
          pedidosFinalizados: 1,
          pedidosCancelados: 0,
        ),
      );

      expect(fechado.status, CaixaStatus.fechado.value);
      expect(fechado.receitaTotal, 60.0);
    });
  });
}

