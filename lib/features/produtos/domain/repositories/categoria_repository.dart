import 'package:bar_manager/core/database/app_database.dart';

abstract class CategoriaRepository {
  Future<List<Categoria>> getCategorias();
  Future<Categoria> getCategoriaById(int id);
  Future<Categoria> createCategoria(
    String nome, {
    String? descricao,
    double? precoPadrao,
  });
  Future<Categoria> updateCategoria(
    int id, {
    String? nome,
    String? descricao,
    bool? ativo,
    double? precoPadrao,
  });
  Future<void> deleteCategoria(int id);
}

