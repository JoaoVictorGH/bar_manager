import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/core/database/app_database_service_provider.dart';
import 'package:bar_manager/features/produtos/data/repositories/categoria_repository_impl.dart';
import 'package:bar_manager/features/produtos/domain/repositories/categoria_repository.dart';

final categoriaRepositoryProvider = Provider<CategoriaRepository>((ref) {
  return CategoriaRepositoryImpl(ref.watch(databaseServiceProvider));
});

final categoriasListProvider = FutureProvider<List<Categoria>>((ref) {
  return ref.watch(categoriaRepositoryProvider).getCategorias();
});

