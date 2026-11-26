import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bar_manager/core/database/app_database.dart';
import 'package:bar_manager/core/database/app_database_service_provider.dart';
import 'package:bar_manager/features/configuracoes/data/repositories/configuracao_repository_impl.dart';
import 'package:bar_manager/features/configuracoes/domain/repositories/configuracao_repository.dart';
import 'package:bar_manager/features/configuracoes/domain/usecases/get_configuracao.dart';
import 'package:bar_manager/features/configuracoes/domain/usecases/set_configuracao.dart';
import 'package:bar_manager/shared/services/failure.dart';

final configuracaoRepositoryProvider = Provider<ConfiguracaoRepository>((ref) {
  return ConfiguracaoRepositoryImpl(ref.watch(databaseServiceProvider));
});

final getConfiguracaoProvider = Provider<GetConfiguracao>((ref) {
  return GetConfiguracao(ref.watch(configuracaoRepositoryProvider));
});

final setConfiguracaoProvider = Provider<SetConfiguracao>((ref) {
  return SetConfiguracao(ref.watch(configuracaoRepositoryProvider));
});

final configuracaoControllerProvider =
    StateNotifierProvider<ConfiguracaoController, ConfiguracaoState>((ref) {
      return ConfiguracaoController(
        ref.watch(getConfiguracaoProvider),
        ref.watch(setConfiguracaoProvider),
        ref.watch(configuracaoRepositoryProvider),
      );
    });

class ConfiguracaoState {
  final List<Configuracoe> configuracoes;
  final bool isLoading;
  final String? error;

  const ConfiguracaoState({
    this.configuracoes = const [],
    this.isLoading = false,
    this.error,
  });

  ConfiguracaoState copyWith({
    List<Configuracoe>? configuracoes,
    bool? isLoading,
    String? error,
  }) {
    return ConfiguracaoState(
      configuracoes: configuracoes ?? this.configuracoes,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class ConfiguracaoController extends StateNotifier<ConfiguracaoState> {
  final GetConfiguracao _getConfiguracao;
  final SetConfiguracao _setConfiguracao;
  final ConfiguracaoRepository _repository;

  ConfiguracaoController(
    this._getConfiguracao,
    this._setConfiguracao,
    this._repository,
  ) : super(const ConfiguracaoState());

  Future<void> carregarConfiguracoes() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final configuracoes = await _repository.getAllConfiguracoes();
      state = ConfiguracaoState(configuracoes: configuracoes);
    } on Failure catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
    }
  }

  Future<void> salvarConfiguracao(String chave, String valor) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final params = SetConfiguracaoParams(chave: chave, valor: valor);
      await _setConfiguracao(params);
      await carregarConfiguracoes();
    } on Failure catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
    }
  }

  Future<String?> getValor(String chave) async {
    try {
      final params = GetConfiguracaoParams(chave);
      final config = await _getConfiguracao(params);
      return config?.valor;
    } on Failure catch (e) {
      state = state.copyWith(error: e.message);
      return null;
    }
  }
}

