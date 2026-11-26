import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/core/database/app_database_provider.dart';
import 'package:bar_manager/features/relatorios/presentation/controllers/relatorio_controller.dart';

void main() {
  test('destaca insumo mais caro e informa produtos impactados', () async {
    final database = AppDatabase(NativeDatabase.memory());
    final container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(database)],
    );
    addTearDown(() async {
      container.dispose();
      await database.close();
    });

    final categoriaId = await database
        .into(database.categorias)
        .insert(CategoriasCompanion.insert(nome: 'Espetos'));
    final produtoId = await database
        .into(database.produtos)
        .insert(
          ProdutosCompanion.insert(
            nome: 'Frango',
            categoriaId: categoriaId,
            preco: 12,
            tipo: 'EC',
          ),
        );
    final insumoId = await database
        .into(database.insumos)
        .insert(InsumosCompanion.insert(nome: 'Bacon', unidade: 'g'));
    await database
        .into(database.produtoInsumos)
        .insert(
          ProdutoInsumosCompanion.insert(
            produtoId: produtoId,
            insumoId: insumoId,
            quantidade: 100,
          ),
        );
    for (final compra in [
      (data: DateTime.now().subtract(const Duration(days: 2)), custo: .04),
      (data: DateTime.now().subtract(const Duration(days: 1)), custo: .05),
    ]) {
      await database
          .into(database.comprasInsumos)
          .insert(
            ComprasInsumosCompanion.insert(
              insumoId: insumoId,
              quantidadeCompra: 1000,
              unidadeCompra: 'g',
              valorTotal: compra.custo * 1000,
              quantidadeBase: 1000,
              custoUnitarioBase: compra.custo,
              dataCompra: compra.data,
              observacoes: const Value('Teste'),
            ),
          );
    }

    final alertas = await container.read(pressaoCustosProvider(7).future);

    expect(alertas, hasLength(1));
    expect(alertas.single.insumo, 'Bacon');
    expect(alertas.single.variacaoPercentual, closeTo(25, .001));
    expect(alertas.single.produtosImpactados, 1);
  });
}

