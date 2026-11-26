import 'package:bar_manager/core/database/app_database.dart';

abstract class CardapioRepository {
  Future<List<Cardapio>> getCardapios();
  Future<Cardapio?> getCardapioById(int id);
  Future<Cardapio?> getCardapioAtivo();
  Future<Cardapio> createCardapio(String nome, String data);
  Future<Cardapio> updateCardapio(int id, {required String nome});
  Future<Cardapio> copiarUltimoCardapio({
    required String nome,
    required String data,
  });
  Future<ItensCardapioData> addItemToCardapio(
    int cardapioId,
    int produtoId,
    double quantidadeDisponivel,
    double preco,
  );
  Future<ItensCardapioData> updateItemInCardapio(
    int itemId, {
    double? quantidadeDisponivel,
    double? preco,
  });
  Future<void> salvarItensCardapio(
    int cardapioId,
    Map<int, double> quantidadesPorProduto,
  );
  Future<List<ItensCardapioData>> getCardapioItens(int cardapioId);
  Future<void> removeItemFromCardapio(int itemId);
  Future<Cardapio> arquivarCardapio(int id);
  Future<void> deleteCardapio(int id);
}

