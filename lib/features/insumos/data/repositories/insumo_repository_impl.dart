import 'package:drift/drift.dart';
import 'package:bar_manager/core/constants/enums.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/shared/services/database_service.dart';
import 'package:bar_manager/shared/services/failure.dart';
import 'package:bar_manager/shared/services/historico_service.dart';
import 'package:bar_manager/features/insumos/domain/repositories/insumo_repository.dart';

class InsumoRepositoryImpl implements InsumoRepository {
  final DatabaseService _db;
  final HistoricoService? _historico;

  InsumoRepositoryImpl(this._db, [this._historico]);

  @override
  Future<List<Insumo>> getInsumos() async {
    try {
      return await _db.insumos.get();
    } catch (e) {
      throw DatabaseFailure('Erro ao buscar insumos', exception: e);
    }
  }

  @override
  Future<List<Insumo>> getInsumosAtivos() async {
    try {
      return await _db.insumos.filter((f) => f.ativo.equals(true)).get();
    } catch (e) {
      throw DatabaseFailure('Erro ao buscar insumos ativos', exception: e);
    }
  }

  @override
  Future<Insumo?> getInsumoById(int id) async {
    try {
      final result = await _db.insumos.filter((f) => f.id.equals(id)).get();
      return result.isNotEmpty ? result.first : null;
    } catch (e) {
      throw DatabaseFailure('Erro ao buscar insumo', exception: e);
    }
  }

  @override
  Future<Insumo> createInsumo({
    required String nome,
    required String unidade,
    double precoAtual = 0,
    String? descricao,
    String responsavel = 'EC',
  }) async {
    try {
      final nomeNormalizado = nome.trim();
      final unidadeNormalizada = unidade.trim().toLowerCase();
      final unidadesValidas = InsumoUnidade.values.map((u) => u.value).toSet();
      if (nomeNormalizado.isEmpty) {
        throw const ValidationFailure('Informe o nome do insumo.');
      }
      if (!unidadesValidas.contains(unidadeNormalizada)) {
        throw const ValidationFailure('Selecione uma unidade-base vÃ¡lida.');
      }
      if (!precoAtual.isFinite || precoAtual < 0) {
        throw const ValidationFailure('O custo atual nÃ£o pode ser negativo.');
      }
      if (!const {'EC', 'M'}.contains(responsavel)) {
        throw const ValidationFailure('Selecione EC ou M para o insumo.');
      }
      final duplicado =
          (await getInsumos())
              .where(
                (insumo) =>
                    insumo.nome.trim().toLowerCase() ==
                    nomeNormalizado.toLowerCase(),
              )
              .firstOrNull;
      if (duplicado != null) {
        throw ValidationFailure(
          duplicado.ativo
              ? 'JÃ¡ existe um insumo com este nome.'
              : 'Este insumo estÃ¡ inativo. Reative e edite o cadastro existente.',
        );
      }
      final id = await _db.insumos.create(
        (c) => c(
          nome: nomeNormalizado,
          unidade: unidadeNormalizada,
          precoAtual: Value(precoAtual),
          descricao: Value(descricao),
          responsavel: Value(responsavel),
        ),
      );

      await _historico?.registrar(
        entidade: 'Insumo',
        entidadeId: id,
        acao: HistoricoAcao.criar,
        dadosNovos: {
          'nome': nomeNormalizado,
          'unidade': unidade,
          'precoAtual': precoAtual,
        },
      );

      final result = await _db.insumos.filter((f) => f.id.equals(id)).get();
      return result.first;
    } on Failure {
      rethrow;
    } catch (e) {
      throw DatabaseFailure('Erro ao criar insumo', exception: e);
    }
  }

  @override
  Future<Insumo> updateInsumo(
    int id, {
    String? nome,
    String? unidade,
    double? precoAtual,
    String? descricao,
    String? responsavel,
    bool? ativo,
  }) async {
    try {
      final atual = await getInsumoById(id);
      if (atual == null) throw NotFoundFailure('Insumo nÃ£o encontrado');
      final proximoNome = (nome ?? atual.nome).trim();
      final proximaUnidade = (unidade ?? atual.unidade).trim().toLowerCase();
      final unidadesValidas = InsumoUnidade.values.map((u) => u.value).toSet();
      if (proximoNome.isEmpty) {
        throw const ValidationFailure('Informe o nome do insumo.');
      }
      if (!unidadesValidas.contains(proximaUnidade)) {
        throw const ValidationFailure('Selecione uma unidade-base vÃ¡lida.');
      }
      if (precoAtual != null && (!precoAtual.isFinite || precoAtual < 0)) {
        throw const ValidationFailure('O custo atual nÃ£o pode ser negativo.');
      }
      if (responsavel != null && !const {'EC', 'M'}.contains(responsavel)) {
        throw const ValidationFailure('Selecione EC ou M para o insumo.');
      }
      final duplicado =
          (await getInsumos())
              .where(
                (insumo) =>
                    insumo.id != id &&
                    insumo.nome.trim().toLowerCase() ==
                        proximoNome.toLowerCase(),
              )
              .firstOrNull;
      if (duplicado != null) {
        throw ValidationFailure(
          duplicado.ativo
              ? 'JÃ¡ existe um insumo com este nome.'
              : 'JÃ¡ existe um insumo inativo com este nome. Reative-o em vez de duplicar.',
        );
      }
      if (unidade != null && unidade != atual.unidade) {
        final compras =
            await _db.comprasInsumos
                .filter((compra) => compra.insumoId.id.equals(id))
                .get();
        final vinculos =
            await _db.produtoInsumos
                .filter((vinculo) => vinculo.insumoId.id.equals(id))
                .get();
        if (compras.isNotEmpty || vinculos.isNotEmpty) {
          throw const ValidationFailure(
            'A unidade-base nÃ£o pode ser alterada apÃ³s o insumo ser usado. Crie outro insumo se necessÃ¡rio.',
          );
        }
      }
      await _db.insumos
          .filter((f) => f.id.equals(id))
          .update(
            (c) => c(
              nome: nome != null ? Value(proximoNome) : const Value.absent(),
              unidade:
                  unidade != null
                      ? Value(proximaUnidade)
                      : const Value.absent(),
              precoAtual:
                  precoAtual != null ? Value(precoAtual) : const Value.absent(),
              descricao:
                  descricao != null ? Value(descricao) : const Value.absent(),
              ativo: ativo != null ? Value(ativo) : const Value.absent(),
              responsavel:
                  responsavel != null ? Value(responsavel) : const Value.absent(),
              updatedAt: Value(DateTime.now()),
            ),
          );
      final result = await _db.insumos.filter((f) => f.id.equals(id)).get();
      if (result.isEmpty) throw NotFoundFailure('Insumo nÃ£o encontrado');

      await _historico?.registrar(
        entidade: 'Insumo',
        entidadeId: id,
        acao: HistoricoAcao.atualizar,
        dadosNovos: {'nome': nome, 'precoAtual': precoAtual},
      );

      return result.first;
    } on Failure {
      rethrow;
    } catch (e) {
      throw DatabaseFailure('Erro ao atualizar insumo', exception: e);
    }
  }

  @override
  Future<void> deleteInsumo(int id) async {
    try {
      final vinculos =
          await _db.db
              .customSelect(
                'SELECT COUNT(*) as cnt FROM produto_insumos WHERE insumo_id = ?',
                variables: [Variable.withInt(id)],
              )
              .get();
      final compras =
          await _db.db
              .customSelect(
                'SELECT COUNT(*) as cnt FROM compras_insumos WHERE insumo_id = ?',
                variables: [Variable.withInt(id)],
              )
              .get();
      final despesas =
          await _db.db
              .customSelect(
                'SELECT COUNT(*) as cnt FROM despesas WHERE insumo_id = ?',
                variables: [Variable.withInt(id)],
              )
              .get();
      if ((vinculos.first.data['cnt'] as int) > 0 ||
          (compras.first.data['cnt'] as int) > 0 ||
          (despesas.first.data['cnt'] as int) > 0) {
        throw ValidationFailure(
          'Este insumo jÃ¡ foi utilizado. Inative-o para preservar o histÃ³rico.',
        );
      }
      final deleted = await _db.insumos.filter((f) => f.id.equals(id)).delete();
      if (deleted == 0) throw NotFoundFailure('Insumo nÃ£o encontrado');

      await _historico?.registrar(
        entidade: 'Insumo',
        entidadeId: id,
        acao: HistoricoAcao.deletar,
      );
    } on Failure {
      rethrow;
    } catch (e) {
      throw DatabaseFailure('Erro ao deletar insumo', exception: e);
    }
  }
}

