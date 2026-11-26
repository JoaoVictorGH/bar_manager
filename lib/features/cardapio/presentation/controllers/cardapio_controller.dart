import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/features/cardapio/data/repositories/cardapio_repository_impl.dart';
import 'package:bar_manager/features/cardapio/domain/repositories/cardapio_repository.dart';
import 'package:bar_manager/core/database/app_database_service_provider.dart';

final cardapioRepositoryProvider = Provider<CardapioRepository>((ref) {
  final dbService = ref.watch(databaseServiceProvider);
  return CardapioRepositoryImpl(dbService);
});

final cardapiosProvider = FutureProvider<List<Cardapio>>((ref) async {
  final repository = ref.watch(cardapioRepositoryProvider);
  return repository.getCardapios();
});

final cardapioAtivoProvider = FutureProvider<Cardapio?>((ref) async {
  final repository = ref.watch(cardapioRepositoryProvider);
  return repository.getCardapioAtivo();
});

final cardapioByIdProvider = FutureProvider.family<Cardapio?, int>((
  ref,
  id,
) async {
  final repository = ref.watch(cardapioRepositoryProvider);
  return repository.getCardapioById(id);
});

final cardapioItensProvider =
    FutureProvider.family<List<ItensCardapioData>, int>((
      ref,
      cardapioId,
    ) async {
      final repository = ref.watch(cardapioRepositoryProvider);
      return repository.getCardapioItens(cardapioId);
    });

