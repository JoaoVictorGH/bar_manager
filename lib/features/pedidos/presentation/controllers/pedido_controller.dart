import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bar_manager/core/constants/enums.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/core/database/app_database_service_provider.dart';
import 'package:bar_manager/features/estoque/presentation/controllers/estoque_controller.dart';
import 'package:bar_manager/features/pedidos/data/repositories/pedido_repository_impl.dart';
import 'package:bar_manager/features/pedidos/domain/repositories/pedido_repository.dart';
import 'package:bar_manager/shared/services/historico_service_provider.dart';

final pedidoRepositoryProvider = Provider<PedidoRepository>((ref) {
  final databaseService = ref.watch(databaseServiceProvider);
  final estoqueRepository = ref.watch(estoqueRepositoryProvider);
  final historico = ref.watch(historicoServiceProvider);
  return PedidoRepositoryImpl(databaseService, estoqueRepository, historico);
});

final getPedidosProvider = FutureProvider.family<List<Pedido>, String?>((
  ref,
  status,
) {
  final repository = ref.watch(pedidoRepositoryProvider);
  return repository.getPedidos(status: status);
});

final getPedidoByIdProvider = FutureProvider.family<Pedido, int>((ref, id) {
  final repository = ref.watch(pedidoRepositoryProvider);
  return repository.getPedidoById(id);
});

final getPedidosByDateProvider = FutureProvider.family<List<Pedido>, String>((
  ref,
  data,
) {
  final repository = ref.watch(pedidoRepositoryProvider);
  return repository.getPedidosByDate(data);
});

final getPedidosByDateAndStatusProvider =
    FutureProvider.family<List<Pedido>, String>((ref, key) async {
      final repository = ref.watch(pedidoRepositoryProvider);
      final parts = key.split('|');
      final data = parts[0];
      final status = parts.length > 1 ? parts[1] : null;
      return repository.getPedidosByDate(data, status: status);
    });

final getItensByPedidoIdProvider =
    FutureProvider.family<List<ItensPedidoData>, int>((ref, pedidoId) {
      final repository = ref.watch(pedidoRepositoryProvider);
      return repository.getItensByPedidoId(pedidoId);
    });

class PedidosSummary {
  final int ativos;
  final int finalizados;
  final String tempoMedio;
  final double receita;

  const PedidosSummary({
    required this.ativos,
    required this.finalizados,
    required this.tempoMedio,
    required this.receita,
  });
}

final pedidosSummaryByDateProvider =
    FutureProvider.family<PedidosSummary, String>((ref, data) async {
      final repository = ref.watch(pedidoRepositoryProvider);
      final pedidos = await repository.getPedidosByDate(data);

      int ativos = 0;
      int finalizados = 0;
      double receita = 0;
      int totalMinutos = 0;
      int countComTempo = 0;

      for (final p in pedidos) {
        switch (PedidoStatus.fromString(p.status)) {
          case PedidoStatus.emAndamento:
            ativos++;
          case PedidoStatus.finalizado:
            finalizados++;
            receita += p.valorTotal;
            if (p.dataFechamento != null) {
              final abertura = DateTime.tryParse(p.dataAbertura);
              final fechamento = DateTime.tryParse(p.dataFechamento!);
              if (abertura != null && fechamento != null) {
                totalMinutos += fechamento.difference(abertura).inMinutes;
                countComTempo++;
              }
            }
          case PedidoStatus.cancelado:
          case PedidoStatus.estornado:
            break;
        }
      }

      final tempoMedio =
          countComTempo > 0
              ? '${(totalMinutos / countComTempo).round()} min'
              : '-';

      return PedidosSummary(
        ativos: ativos,
        finalizados: finalizados,
        tempoMedio: tempoMedio,
        receita: receita,
      );
    });

