import 'package:bar_manager/shared/services/failure.dart';

/// Converte uma quantidade comprada para a unidade-base cadastrada no insumo.
/// Massa e volume sÃ£o compatÃ­veis dentro de seus prÃ³prios grupos.
class UnidadeConversor {
  const UnidadeConversor._();

  static double paraUnidadeBase({
    required double quantidade,
    required String unidadeCompra,
    required String unidadeBase,
  }) {
    if (!quantidade.isFinite || quantidade <= 0) {
      throw ValidationFailure('A quantidade comprada deve ser maior que zero.');
    }

    final origem = unidadeCompra.trim().toLowerCase();
    final destino = unidadeBase.trim().toLowerCase();
    if (origem == destino) return quantidade;

    const fatores = <String, double>{
      'kg': 1000,
      'g': 1,
      'l': 1000,
      'ml': 1,
      'un': 1,
      'unidade': 1,
      'pacote': 1,
    };
    const grupos = <String, String>{
      'kg': 'massa',
      'g': 'massa',
      'l': 'volume',
      'ml': 'volume',
      'un': 'unidade',
      'unidade': 'unidade',
      'pacote': 'pacote',
    };

    if (!fatores.containsKey(origem) ||
        !fatores.containsKey(destino) ||
        grupos[origem] != grupos[destino]) {
      throw ValidationFailure(
        'NÃ£o Ã© possÃ­vel converter $unidadeCompra para $unidadeBase.',
      );
    }
    return quantidade * fatores[origem]! / fatores[destino]!;
  }
}

