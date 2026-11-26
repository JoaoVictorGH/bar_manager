import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/core/utils/date_utils.dart';
import 'package:bar_manager/features/relatorios/domain/services/previsao_demanda_service.dart';
import 'package:bar_manager/shared/services/database_service.dart';

void main() {
  late AppDatabase database;
  late DatabaseService service;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    service = DatabaseService(database);
  });

  tearDown(() => database.close());

  test(
    'previsÃ£o usa os quatro Ãºltimos dias operacionais do mesmo dia da semana',
    () async {
      final categoriaId = await database
          .into(database.categorias)
          .insert(CategoriasCompanion.insert(nome: 'Espetos'));
      final produtoId = await database
          .into(database.produtos)
          .insert(
            ProdutosCompanion.insert(
              nome: 'Frango com bacon',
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
              quantidadeAtual: const Value(2),
            ),
          );

      final alvo = DateTime.now().add(const Duration(days: 1));
      final quantidades = [4.0, 8.0, 0.0, 12.0];
      for (var i = 0; i < quantidades.length; i++) {
        final dia = AppDateUtils.formatStorage(
          alvo.subtract(Duration(days: 7 * (i + 1))),
        );
        final caixaId = await database
            .into(database.caixa)
            .insert(
              CaixaCompanion.insert(
                dataAbertura: '$dia 18:00',
                status: 'fechado',
              ),
            );
        final cardapioId = await database
            .into(database.cardapios)
            .insert(
              CardapiosCompanion.insert(nome: 'CardÃ¡pio $dia', data: dia),
            );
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
        if (quantidades[i] == 0) continue;
        final pedidoId = await database
            .into(database.pedidos)
            .insert(
              PedidosCompanion.insert(
                status: 'finalizado',
                dataAbertura: '$dia 19:00',
                dataFechamento: Value('$dia 19:30'),
                caixaId: Value(caixaId),
                valorTotal: Value(quantidades[i] * 12),
              ),
            );
        await database
            .into(database.itensPedido)
            .insert(
              ItensPedidoCompanion.insert(
                pedidoId: pedidoId,
                produtoId: produtoId,
                quantidade: quantidades[i],
                precoUnitario: 12,
                subtotal: quantidades[i] * 12,
                produtoNomeSnapshot: const Value('Frango com bacon'),
                categoriaNomeSnapshot: const Value('Espetos'),
                produtoTipoSnapshot: const Value('EC'),
              ),
            );
      }

      final previsoes = await PrevisaoDemandaService(service).preverPara(alvo);

      expect(previsoes, hasLength(1));
      expect(previsoes.single.produto, 'Frango com bacon');
      expect(previsoes.single.categoria, 'Espetos');
      expect(previsoes.single.amostras, 4);
      expect(previsoes.single.quantidadeSugerida, 6);
      expect(previsoes.single.estoqueAtual, 2);
      expect(previsoes.single.necessidadeReposicao, 4);
    },
  );

  test('nÃ£o mostra previsÃ£o com menos de quatro dias comparÃ¡veis', () async {
    final previsoes = await PrevisaoDemandaService(
      service,
    ).preverPara(DateTime.now().add(const Duration(days: 1)));
    expect(previsoes, isEmpty);
  });
}

