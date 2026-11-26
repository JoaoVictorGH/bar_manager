import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/features/relatorios/data/repositories/relatorio_repository_impl.dart';
import 'package:bar_manager/features/estoque/data/repositories/estoque_repository_impl.dart';
import 'package:bar_manager/features/pedidos/data/repositories/pedido_repository_impl.dart';
import 'package:bar_manager/shared/services/database_service.dart';

/// Gera um banco descartÃ¡vel e volumoso para inspeÃ§Ã£o visual no LDPlayer.
///
/// NÃ£o Ã© chamado pela aplicaÃ§Ã£o e nunca insere dados demo na APK de produÃ§Ã£o.
Future<void> main(List<String> args) async {
  final output = File(
    args.isEmpty ? 'build/homologacao_dados/bar_manager_v1.db' : args.first,
  );
  await output.parent.create(recursive: true);
  if (await output.exists()) await output.delete();

  final db = AppDatabase(NativeDatabase(output));
  await db.customSelect('SELECT 1').get();
  final databaseService = DatabaseService(db);
  final random = Random(20260810);
  final now = DateTime.now();
  // Antes das 18h, uma operaÃ§Ã£o ainda aberta pertence ao turno iniciado no
  // dia anterior. Isso tambÃ©m garante que a abertura nunca fique no futuro.
  final today =
      now.hour < 18
          ? DateTime(now.year, now.month, now.day).subtract(
            const Duration(days: 1),
          )
          : DateTime(now.year, now.month, now.day);
  String day(DateTime value) =>
      '${value.year.toString().padLeft(4, '0')}-'
      '${value.month.toString().padLeft(2, '0')}-'
      '${value.day.toString().padLeft(2, '0')}';

  final categoryIds = <String, int>{};
  for (final entry in const [
    ('Espetos', 'Espetos produzidos e comprados prontos', 12.0),
    ('PastÃ©is', 'PastÃ©is preparados na hora', 10.0),
    ('PorÃ§Ãµes', 'Acompanhamentos e porÃ§Ãµes', 18.0),
  ]) {
    categoryIds[entry.$1] = await db
        .into(db.categorias)
        .insert(
          CategoriasCompanion.insert(
            nome: entry.$1,
            descricao: Value(entry.$2),
            precoPadrao: Value(entry.$3),
          ),
        );
  }

  final specs = <
    ({
      String nome,
      String categoria,
      double preco,
      double custo,
      String tipo,
      double markup,
    })
  >[
    (
      nome: 'Frango com bacon',
      categoria: 'Espetos',
      preco: 12,
      custo: 4.35,
      tipo: 'EC',
      markup: 175.86,
    ),
    (
      nome: 'Carne',
      categoria: 'Espetos',
      preco: 14,
      custo: 5.10,
      tipo: 'EC',
      markup: 174.51,
    ),
    (
      nome: 'LinguiÃ§a',
      categoria: 'Espetos',
      preco: 11,
      custo: 4.20,
      tipo: 'M',
      markup: 161.90,
    ),
    (
      nome: 'Queijo coalho',
      categoria: 'Espetos',
      preco: 13,
      custo: 5.80,
      tipo: 'M',
      markup: 124.14,
    ),
    (
      nome: 'Carne',
      categoria: 'PastÃ©is',
      preco: 10,
      custo: 3.25,
      tipo: 'EC',
      markup: 207.69,
    ),
    (
      nome: 'Queijo',
      categoria: 'PastÃ©is',
      preco: 10,
      custo: 2.90,
      tipo: 'M',
      markup: 244.83,
    ),
    (
      nome: 'Batata frita',
      categoria: 'PorÃ§Ãµes',
      preco: 22,
      custo: 8.40,
      tipo: 'EC',
      markup: 161.90,
    ),
    (
      nome: 'Espeto pronto premium',
      categoria: 'Espetos',
      preco: 16,
      custo: 8.50,
      tipo: 'M',
      markup: 88.24,
    ),
  ];
  final productIds = <int>[];
  for (final spec in specs) {
    productIds.add(
      await db
          .into(db.produtos)
          .insert(
            ProdutosCompanion.insert(
              nome: spec.nome,
              categoriaId: categoryIds[spec.categoria]!,
              preco: spec.preco,
              precoCusto: Value(spec.custo),
              markupPercentual: Value(spec.markup),
              rendimentoLote: const Value(20),
              tipo: spec.tipo,
              controlaEstoque: const Value(true),
              observacoes: Value(
                spec.nome == 'Espeto pronto premium'
                    ? 'Comprado pronto para revenda'
                    : 'Cadastro gerado para homologaÃ§Ã£o',
              ),
            ),
          ),
    );
  }

  final ingredientSpecs = const [
    ('Frango', 'g', 0.031),
    ('Bacon', 'g', 0.045),
    ('Carne bovina', 'g', 0.052),
    ('LinguiÃ§a', 'g', 0.029),
    ('Queijo', 'g', 0.041),
    ('Massa de pastel', 'un', 0.72),
    ('Batata', 'g', 0.009),
    ('Ã“leo', 'ml', 0.008),
    ('CarvÃ£o rateado', 'kg', 6.80),
  ];
  final ingredientIds = <int>[];
  for (final spec in ingredientSpecs) {
    final id = await db
        .into(db.insumos)
        .insert(
          InsumosCompanion.insert(
            nome: spec.$1,
            unidade: spec.$2,
            precoAtual: Value(spec.$3),
            descricao: const Value('Usado no custo e na ficha tÃ©cnica'),
          ),
        );
    ingredientIds.add(id);
    for (var purchase = 2; purchase >= 0; purchase--) {
      final date = today.subtract(Duration(days: 28 * purchase + id));
      final multiplier = 0.88 + (0.06 * (2 - purchase));
      final baseQuantity = spec.$2 == 'un' ? 50.0 : 1000.0;
      await db
          .into(db.comprasInsumos)
          .insert(
            ComprasInsumosCompanion.insert(
              insumoId: id,
              quantidadeCompra: 1,
              unidadeCompra:
                  spec.$2 == 'g'
                      ? 'kg'
                      : spec.$2 == 'ml'
                      ? 'l'
                      : spec.$2,
              valorTotal: spec.$3 * baseQuantity * multiplier,
              quantidadeBase: baseQuantity,
              custoUnitarioBase: spec.$3 * multiplier,
              dataCompra: date,
              observacoes: Value('Compra histÃ³rica ${purchase + 1}'),
            ),
          );
    }
  }
  final recipes = <int, List<(int, double)>>{
    0: [(0, 110), (1, 35), (8, .03)],
    1: [(2, 140), (8, .03)],
    2: [(3, 150), (8, .03)],
    3: [(4, 120), (8, .03)],
    4: [(2, 65), (5, 1), (7, 8)],
    5: [(4, 70), (5, 1), (7, 8)],
    6: [(6, 500), (7, 80), (8, .08)],
  };
  for (final recipe in recipes.entries) {
    for (final item in recipe.value) {
      await db
          .into(db.produtoInsumos)
          .insert(
            ProdutoInsumosCompanion.insert(
              produtoId: productIds[recipe.key],
              insumoId: ingredientIds[item.$1],
              quantidade: item.$2,
            ),
          );
    }
  }

  var totalOrders = 0;
  var totalRevenue = 0.0;
  for (var offset = 42; offset >= 1; offset--) {
    final date = today.subtract(Duration(days: offset));
    final dateText = day(date);
    final opening = '$dateText 18:00';
    final closingDate = date.add(const Duration(days: 1));
    final closing = '${day(closingDate)} 01:15';
    final cashId = await db
        .into(db.caixa)
        .insert(
          CaixaCompanion.insert(
            dataAbertura: opening,
            dataFechamento: Value(closing),
            saldoInicial: const Value(80),
            status: 'fechado',
          ),
        );
    final menuId = await db
        .into(db.cardapios)
        .insert(
          CardapiosCompanion.insert(
            nome: 'CardÃ¡pio $dateText',
            data: dateText,
            ativo: const Value(false),
            arquivado: const Value(true),
          ),
        );
    for (var p = 0; p < specs.length; p++) {
      if ((p + offset) % 7 == 0) continue;
      await db
          .into(db.itensCardapio)
          .insert(
            ItensCardapioCompanion.insert(
              cardapioId: menuId,
              produtoId: productIds[p],
              quantidadeDisponivel: 18 + random.nextInt(23).toDouble(),
              preco: specs[p].preco,
            ),
          );
    }

    final orderCount = 5 + random.nextInt(7) + (date.weekday >= 5 ? 4 : 0);
    var revenue = 0.0;
    var revenueEc = 0.0;
    var revenueM = 0.0;
    var discounts = 0.0;
    var costs = 0.0;
    var soldUnits = 0;
    var pix = 0.0;
    var card = 0.0;
    var cash = 0.0;
    for (var order = 0; order < orderCount; order++) {
      final openedHour = 18 + ((order * 35) ~/ 60);
      final openedMinute = (order * 35) % 60;
      final openTime =
          '$dateText ${openedHour.toString().padLeft(2, '0')}:${openedMinute.toString().padLeft(2, '0')}';
      final isCancelled = order == orderCount - 1 && offset % 6 == 0;
      final selected = <int>{random.nextInt(specs.length)};
      if (order % 3 == 0) selected.add(random.nextInt(specs.length));
      var subtotal = 0.0;
      for (final index in selected) {
        final quantity = 1 + random.nextInt(3);
        subtotal += specs[index].preco * quantity;
      }
      final discount =
          !isCancelled && order % 5 == 0 ? min(3.0, subtotal * .1) : 0.0;
      final paid = isCancelled ? 0.0 : subtotal - discount;
      final method = switch (order % 4) {
        0 => 'Pix',
        1 => 'CartÃ£o',
        2 => 'Dinheiro',
        _ => 'Misto',
      };
      final orderId = await db
          .into(db.pedidos)
          .insert(
            PedidosCompanion.insert(
              mesa: Value('Mesa ${(order % 12) + 1}'),
              status: isCancelled ? 'cancelado' : 'finalizado',
              valorTotal: Value(paid),
              desconto: Value(discount),
              dataAbertura: openTime,
              dataFechamento: Value(
                '$dateText ${openedHour.toString().padLeft(2, '0')}:${(openedMinute + 18) % 60 ~/ 1}'
                    .padRight(16, '0'),
              ),
              tipoPagamento: isCancelled ? const Value.absent() : Value(method),
              receitaPix: Value(
                method == 'Pix'
                    ? paid
                    : method == 'Misto'
                    ? paid * .45
                    : 0,
              ),
              receitaCartao: Value(
                method == 'CartÃ£o'
                    ? paid
                    : method == 'Misto'
                    ? paid * .35
                    : 0,
              ),
              receitaDinheiro: Value(
                method == 'Dinheiro'
                    ? paid
                    : method == 'Misto'
                    ? paid * .20
                    : 0,
              ),
              caixaId: Value(cashId),
            ),
          );
      for (final index in selected) {
        final quantity = 1 + ((order + index) % 3);
        final line = specs[index].preco * quantity;
        await db
            .into(db.itensPedido)
            .insert(
              ItensPedidoCompanion.insert(
                pedidoId: orderId,
                produtoId: productIds[index],
                quantidade: quantity.toDouble(),
                precoUnitario: specs[index].preco,
                subtotal: line,
                produtoNomeSnapshot: Value(specs[index].nome),
                categoriaNomeSnapshot: Value(specs[index].categoria),
                produtoTipoSnapshot: Value(specs[index].tipo),
                custoUnitarioSnapshot: Value(specs[index].custo),
                markupSnapshot: Value(specs[index].markup),
              ),
            );
        if (!isCancelled) {
          soldUnits += quantity;
          costs += specs[index].custo * quantity;
          if (specs[index].tipo == 'EC') revenueEc += line;
          if (specs[index].tipo == 'M') revenueM += line;
        }
      }
      if (!isCancelled) {
        revenue += paid;
        discounts += discount;
        if (method == 'Pix') pix += paid;
        if (method == 'CartÃ£o') card += paid;
        if (method == 'Dinheiro') cash += paid;
        if (method == 'Misto') {
          pix += paid * .45;
          card += paid * .35;
          cash += paid * .20;
        }
        totalOrders++;
        totalRevenue += paid;
      }
    }
    final expense = 18 + random.nextInt(28).toDouble();
    await db
        .into(db.despesas)
        .insert(
          DespesasCompanion.insert(
            data: '$dateText 18:30',
            diaOperacional: Value(dateText),
            tipo: offset % 7 == 0 ? 'fixa' : 'variavel',
            descricao:
                offset % 7 == 0 ? 'GÃ¡s e estrutura' : 'CarvÃ£o e embalagens',
            valor: expense,
          ),
        );
    final expectedCash = 80 + cash;
    final counted =
        expectedCash +
        (offset % 9 == 0
            ? -2
            : offset % 11 == 0
            ? 1
            : 0);
    await (db.update(db.caixa)..where((row) => row.id.equals(cashId))).write(
      CaixaCompanion(
        saldoFinal: Value(expectedCash),
        dinheiroEsperado: Value(expectedCash),
        dinheiroContado: Value(counted),
        diferencaCaixa: Value(counted - expectedCash),
        receitaEc: Value(revenueEc),
        receitaM: Value(revenueM),
        receitaTotal: Value(revenue),
        pedidosFinalizados: Value(orderCount - (offset % 6 == 0 ? 1 : 0)),
        pedidosCancelados: Value(offset % 6 == 0 ? 1 : 0),
      ),
    );
    await db
        .into(db.fechamentosCaixa)
        .insert(
          FechamentosCaixaCompanion.insert(
            caixaId: cashId,
            dataFechamento: closing,
            saldoInicial: 80,
            saldoFinal: expectedCash,
            receitaEc: revenueEc,
            receitaM: revenueM,
            receitaTotal: revenue,
            totalPedidos: orderCount,
            resumo: Value(
              'Pix R\$ ${pix.toStringAsFixed(2)} | CartÃ£o R\$ ${card.toStringAsFixed(2)} | Dinheiro R\$ ${cash.toStringAsFixed(2)}',
            ),
          ),
        );
    await db
        .into(db.kPIs)
        .insert(
          KPIsCompanion.insert(
            dataReferencia: dateText,
            tipo: 'diario',
            receitaEc: Value(revenueEc),
            receitaM: Value(revenueM),
            receitaTotal: Value(revenue),
            totalPedidos: Value(orderCount),
            ticketMedio: Value(revenue / max(1, orderCount)),
            produtosVendidos: Value(soldUnits),
            custoProdutos: Value(costs),
            totalDespesas: Value(expense),
            totalDescontos: Value(discounts),
            lucroEstimado: Value(revenue - costs - expense),
          ),
        );
    await db
        .into(db.relatorios)
        .insert(
          RelatoriosCompanion.insert(
            tipo: 'diario',
            dataInicio: dateText,
            dataFim: dateText,
            filtroEcM: const Value('Todos'),
            receitaTotal: Value(revenue),
            totalPedidos: Value(orderCount - (offset % 6 == 0 ? 1 : 0)),
            produtosVendidos: Value(soldUnits),
            ticketMedio: Value(revenue / max(1, orderCount)),
            lucroEstimado: Value(revenue - costs - expense),
            dadosJson: Value(
              '{"custo":${costs.toStringAsFixed(2)},'
              '"despesas":${expense.toStringAsFixed(2)},'
              '"descontos":${discounts.toStringAsFixed(2)}}',
            ),
          ),
        );
  }

  // Recria os relatÃ³rios pelo mesmo serviÃ§o usado pela interface. Assim o
  // JSON detalhado (custos, descontos, pagamentos e ranking) tambÃ©m Ã© real.
  await db.delete(db.relatorios).go();
  final reports = RelatorioRepositoryImpl(databaseService);
  for (var offset = 42; offset >= 1; offset--) {
    final reference = day(today.subtract(Duration(days: offset)));
    await reports.gerarRelatorio('diario', reference, reference);
  }

  final stockLevels = [38.0, 7.0, 4.0, 0.0, 24.0, 11.0, 3.0, 16.0];
  final minimums = [10.0, 8.0, 6.0, 5.0, 8.0, 6.0, 5.0, 4.0];
  for (var i = 0; i < productIds.length; i++) {
    await db
        .into(db.estoque)
        .insert(
          EstoqueCompanion.insert(
            produtoId: productIds[i],
            quantidadeAtual: Value(stockLevels[i]),
            quantidadeMinima: Value(minimums[i]),
          ),
        );
    if (stockLevels[i] > 0) {
      await db
          .into(db.lotesEstoque)
          .insert(
            LotesEstoqueCompanion.insert(
              produtoId: productIds[i],
              origem: i == 7 ? 'compra_pronta' : 'producao',
              quantidadeInicial: stockLevels[i],
              quantidadeDisponivel: stockLevels[i],
              custoUnitario: Value(specs[i].custo),
              valorTotal: Value(stockLevels[i] * specs[i].custo),
              dataEntrada: today.subtract(Duration(hours: i + 2)),
            ),
          );
    }
  }

  final todayText = day(today);
  final currentCashId = await db
      .into(db.caixa)
      .insert(
        CaixaCompanion.insert(
          dataAbertura: '$todayText 18:00',
          saldoInicial: const Value(100),
          status: 'aberto',
        ),
      );
  final currentMenuId = await db
      .into(db.cardapios)
      .insert(
        CardapiosCompanion.insert(nome: 'CardÃ¡pio de hoje', data: todayText),
      );
  for (var i = 0; i < productIds.length; i++) {
    if (stockLevels[i] <= 0) continue;
    await db
        .into(db.itensCardapio)
        .insert(
          ItensCardapioCompanion.insert(
            cardapioId: currentMenuId,
            produtoId: productIds[i],
            quantidadeDisponivel: min(stockLevels[i], 20),
            preco: specs[i].preco,
          ),
        );
  }
  for (var order = 0; order < 5; order++) {
    final index = order % specs.length;
    final quantity = order == 0 ? 2.0 : 1.0;
    final total = specs[index].preco * quantity;
    final pending = order == 4;
    final id = await db
        .into(db.pedidos)
        .insert(
          PedidosCompanion.insert(
            mesa: Value('Atual ${order + 1}'),
            status: pending ? 'em_andamento' : 'finalizado',
            valorTotal: Value(total),
            dataAbertura: '$todayText ${18 + order}:10',
            dataFechamento:
                pending
                    ? const Value.absent()
                    : Value('$todayText ${18 + order}:25'),
            tipoPagamento:
                pending
                    ? const Value.absent()
                    : Value(order.isEven ? 'Pix' : 'Dinheiro'),
            receitaPix: Value(!pending && order.isEven ? total : 0),
            receitaDinheiro: Value(!pending && order.isOdd ? total : 0),
            caixaId: Value(currentCashId),
          ),
        );
    await db
        .into(db.itensPedido)
        .insert(
          ItensPedidoCompanion.insert(
            pedidoId: id,
            produtoId: productIds[index],
            quantidade: quantity,
            precoUnitario: specs[index].preco,
            subtotal: total,
            produtoNomeSnapshot: Value(specs[index].nome),
            categoriaNomeSnapshot: Value(specs[index].categoria),
            produtoTipoSnapshot: Value(specs[index].tipo),
            custoUnitarioSnapshot: Value(specs[index].custo),
            markupSnapshot: Value(specs[index].markup),
          ),
      );
  }

  // Este segundo pedido pendente percorre os mesmos repositÃ³rios da interface.
  // Assim hÃ¡ reserva real no estoque e no cardÃ¡pio, permitindo ao robÃ´ Android
  // comprovar que o cancelamento devolve exatamente as duas unidades.
  final estoqueRepository = EstoqueRepositoryImpl(databaseService);
  final pedidoRepository = PedidoRepositoryImpl(
    databaseService,
    estoqueRepository,
  );
  final pedidoParaCancelar = await pedidoRepository.createPedido(
    mesa: 'Cancelar robÃ´',
    dataAbertura: '$todayText 23:10',
  );
  await pedidoRepository.addItemToPedido(
    pedidoParaCancelar.id,
    productIds[7],
    2,
    specs[7].preco,
  );

  await db.close();
  stdout.writeln('Banco de homologaÃ§Ã£o criado: ${output.absolute.path}');
  stdout.writeln(
    '42 dias fechados, $totalOrders pedidos e R\$ ${totalRevenue.toStringAsFixed(2)} em vendas histÃ³ricas.',
  );
  stdout.writeln(
    'Dia atual aberto com cardÃ¡pio, quatro vendas e dois pedidos pendentes.',
  );
}

