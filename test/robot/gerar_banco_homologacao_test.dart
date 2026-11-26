import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bar_manager/core/database/app_database.dart';

import '../../tool/gerar_banco_homologacao.dart' as seed;

void main() {
  test('gera banco volumoso e determinÃ­stico para o LDPlayer', () async {
    await seed.main(const [
      'build/homologacao_dados/bar_manager_v1.db',
    ]);
    final database = AppDatabase(
      NativeDatabase(File('build/homologacao_dados/bar_manager_v1.db')),
    );
    addTearDown(database.close);
    final pendentes = await (database.select(database.pedidos)
          ..where((pedido) => pedido.status.equals('em_andamento')))
        .get();
    expect(pendentes, hasLength(2));
    final premium = await (database.select(database.produtos)
          ..where((produto) => produto.nome.equals('Espeto pronto premium')))
        .getSingle();
    final saldo = await (database.select(database.estoque)
          ..where((estoque) => estoque.produtoId.equals(premium.id)))
        .getSingle();
    expect(saldo.quantidadeAtual, 14);
  }, timeout: const Timeout(Duration(minutes: 2)));
}

