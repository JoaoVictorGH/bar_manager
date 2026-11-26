import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bar_manager/core/constants/enums.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/core/utils/date_utils.dart';
import 'package:bar_manager/features/caixa/data/repositories/caixa_repository_impl.dart';
import 'package:bar_manager/features/cardapio/data/repositories/cardapio_repository_impl.dart';
import 'package:bar_manager/features/dashboard/data/repositories/dashboard_repository_impl.dart';
import 'package:bar_manager/features/despesas/data/repositories/despesa_repository_impl.dart';
import 'package:bar_manager/features/estoque/data/repositories/estoque_repository_impl.dart';
import 'package:bar_manager/features/insumos/data/repositories/compra_insumo_repository_impl.dart';
import 'package:bar_manager/features/insumos/data/repositories/insumo_repository_impl.dart';
import 'package:bar_manager/features/insumos/data/repositories/produto_insumo_repository_impl.dart';
import 'package:bar_manager/features/pedidos/data/repositories/pedido_repository_impl.dart';
import 'package:bar_manager/features/produtos/data/repositories/categoria_repository_impl.dart';
import 'package:bar_manager/features/produtos/data/repositories/produto_repository_impl.dart';
import 'package:bar_manager/features/relatorios/domain/services/previsao_demanda_service.dart';
import 'package:bar_manager/shared/services/database_service.dart';

/// RobÃ´ de homologaÃ§Ã£o da operaÃ§Ã£o completa.
///
/// Ele sempre usa SQLite em memÃ³ria. Portanto, pode criar, alterar e excluir
/// dados livremente sem tocar no banco instalado no celular ou no Windows.
void main() {
  late AppDatabase database;
  late DatabaseService service;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    service = DatabaseService(database);
  });

  tearDown(() => database.close());

  test('cadastro â†’ custo â†’ estoque â†’ cardÃ¡pio â†’ pedidos â†’ fechamento', () async {
    final categorias = CategoriaRepositoryImpl(service);
    final produtos = ProdutoRepositoryImpl(service);
    final insumos = InsumoRepositoryImpl(service);
    final compras = CompraInsumoRepositoryImpl(service);
    final fichas = ProdutoInsumoRepositoryImpl(service);
    final estoque = EstoqueRepositoryImpl(service);
    final cardapios = CardapioRepositoryImpl(service);
    final caixa = CaixaRepositoryImpl(service);
    final pedidos = PedidoRepositoryImpl(service, estoque);
    final despesas = DespesaRepositoryImpl(service);
    final dashboard = DashboardRepositoryImpl(service, caixa);

    final agora = DateTime.now();
    // O turno comeÃ§a Ã s 18h e pode atravessar a meia-noite. Antes das 18h,
    // a operaÃ§Ã£o em andamento pertence Ã  data civil anterior; usar a data
    // atual criaria artificialmente uma abertura futura no teste.
    final inicioDiaOperacional =
        agora.hour < 18 ? agora.subtract(const Duration(days: 1)) : agora;
    final data = AppDateUtils.formatStorage(inicioDiaOperacional);
    String horario(int hora, int minuto) =>
        '$data ${hora.toString().padLeft(2, '0')}:${minuto.toString().padLeft(2, '0')}';

    final categoria = await categorias.createCategoria(
      'Espetos',
      precoPadrao: 12,
    );
    final produto = await produtos.createProduto(
      nome: 'Frango com bacon',
      categoriaId: categoria.id,
      preco: 12,
      markupPercentual: 200,
      rendimentoLote: 10,
      tipo: ProdutoTipo.ec.value,
    );

    final frango = await insumos.createInsumo(nome: 'Frango', unidade: 'g');
    final bacon = await insumos.createInsumo(nome: 'Bacon', unidade: 'g');
    await fichas.addInsumoToProduto(produto.id, frango.id, 1000);
    await fichas.addInsumoToProduto(produto.id, bacon.id, 500);
    await compras.registrarCompra(
      insumoId: frango.id,
      quantidade: 1,
      unidadeCompra: 'kg',
      valorTotal: 30,
      dataCompra: agora,
    );
    await compras.registrarCompra(
      insumoId: bacon.id,
      quantidade: 1,
      unidadeCompra: 'kg',
      valorTotal: 20,
      dataCompra: agora,
    );

    final produtoComCusto = await produtos.getProdutoById(produto.id);
    expect(produtoComCusto.precoCusto, 4);
    expect(await fichas.calcularCustoProduto(produto.id), 4);

    await estoque.ajustarEstoque(
      produto.id,
      MovimentacaoTipo.entrada.value,
      20,
      'ProduÃ§Ã£o do robÃ´',
    );
    await estoque.updateQuantidadeMinima(produto.id, 5);
    final cardapio = await cardapios.createCardapio('CardÃ¡pio $data', data);
    await cardapios.addItemToCardapio(cardapio.id, produto.id, 15, 12);

    await caixa.abrirCaixa(horario(18, 0), 50);
    final vendaPix = await pedidos.createPedido(
      mesa: 'RobÃ´ 1',
      dataAbertura: horario(18, 10),
    );
    await pedidos.addItemToPedido(vendaPix.id, produto.id, 2, 12);
    await pedidos.finalizarPedido(
      vendaPix.id,
      horario(18, 20),
      24,
      tipoPagamento: 'Pix',
      receitaPix: 22,
      desconto: 2,
    );

    final cancelado = await pedidos.createPedido(
      mesa: 'RobÃ´ 2',
      dataAbertura: horario(18, 30),
    );
    await pedidos.addItemToPedido(cancelado.id, produto.id, 3, 12);
    await pedidos.cancelarPedido(cancelado.id, horario(18, 35));

    final estornado = await pedidos.createPedido(
      mesa: 'RobÃ´ 3',
      dataAbertura: horario(18, 40),
    );
    await pedidos.addItemToPedido(estornado.id, produto.id, 1, 12);
    await pedidos.finalizarPedido(
      estornado.id,
      horario(18, 45),
      12,
      tipoPagamento: 'Dinheiro',
      receitaDinheiro: 20,
      troco: 8,
    );
    await pedidos.estornarPedido(estornado.id, horario(18, 50));

    await despesas.createDespesa(
      data: horario(18, 55),
      tipo: 'variavel',
      descricao: 'CarvÃ£o rateado',
      valor: 5,
    );

    final saldo = await estoque.getEstoqueByProdutoId(produto.id);
    expect(saldo!.quantidadeAtual, 18);

    final painel = await dashboard.getDashboardData();
    expect(painel.pedidosHoje.finalizados, 1);
    expect(painel.receitaHoje.receitaTotal, 22);
    expect(painel.receitaHoje.receitaPix, 22);
    expect(painel.produtosMaisVendidos.single.nome, 'Frango com bacon');
    expect(painel.produtosMaisVendidos.single.quantidade, 2);

    await dashboard.fecharDia(dinheiroContado: 50);
    expect(await caixa.getCaixaAberto(), isNull);
    final kpis = await service.kPIs.get();
    final relatorios = await service.relatorios.get();
    expect(kpis, hasLength(1));
    expect(relatorios, hasLength(1));
    expect(kpis.single.receitaTotal, 22);
    expect(kpis.single.custoProdutos, 8);
    expect(kpis.single.totalDespesas, 5);
    expect(kpis.single.lucroEstimado, 9);
  });

  test('gera previsÃ£o apenas com quatro dias iguais da semana', () async {
    final categoriaId = await database
        .into(database.categorias)
        .insert(CategoriasCompanion.insert(nome: 'Espetos'));
    final produtoId = await database
        .into(database.produtos)
        .insert(
          ProdutosCompanion.insert(
            nome: 'Carne',
            categoriaId: categoriaId,
            preco: 12,
            tipo: 'EC',
          ),
        );
    await database
        .into(database.estoque)
        .insert(
          EstoqueCompanion.insert(
            produtoId: produtoId,
            quantidadeAtual: const Value(3),
          ),
        );

    final alvo = DateTime.now().add(const Duration(days: 1));
    for (var i = 0; i < 4; i++) {
      final dia = AppDateUtils.formatStorage(
        alvo.subtract(Duration(days: 7 * (i + 1))),
      );
      final caixaId = await database
          .into(database.caixa)
          .insert(
            CaixaCompanion.insert(
              dataAbertura: '$dia 18:00',
              status: CaixaStatus.fechado.value,
            ),
          );
      final cardapioId = await database
          .into(database.cardapios)
          .insert(CardapiosCompanion.insert(nome: 'CardÃ¡pio $dia', data: dia));
      await database
          .into(database.itensCardapio)
          .insert(
            ItensCardapioCompanion.insert(
              cardapioId: cardapioId,
              produtoId: produtoId,
              quantidadeDisponivel: 20,
              preco: 12,
            ),
          );
      final quantidade = 4.0 + (i * 2);
      final pedidoId = await database
          .into(database.pedidos)
          .insert(
            PedidosCompanion.insert(
              status: PedidoStatus.finalizado.value,
              dataAbertura: '$dia 19:00',
              dataFechamento: Value('$dia 19:30'),
              caixaId: Value(caixaId),
              valorTotal: Value(quantidade * 12),
            ),
          );
      await database
          .into(database.itensPedido)
          .insert(
            ItensPedidoCompanion.insert(
              pedidoId: pedidoId,
              produtoId: produtoId,
              quantidade: quantidade,
              precoUnitario: 12,
              subtotal: quantidade * 12,
              produtoNomeSnapshot: const Value('Carne'),
              categoriaNomeSnapshot: const Value('Espetos'),
              produtoTipoSnapshot: const Value('EC'),
            ),
          );
    }

    final previsoes = await PrevisaoDemandaService(service).preverPara(alvo);
    expect(previsoes, hasLength(1));
    expect(previsoes.single.amostras, 4);
    expect(previsoes.single.quantidadeSugerida, 7);
    expect(previsoes.single.necessidadeReposicao, 4);
  });
}

