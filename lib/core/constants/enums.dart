enum PedidoStatus {
  emAndamento('em_andamento'),
  finalizado('finalizado'),
  cancelado('cancelado'),
  estornado('estornado');

  const PedidoStatus(this.value);
  final String value;

  factory PedidoStatus.fromString(String value) {
    return PedidoStatus.values.firstWhere(
      (e) => e.value == value,
      orElse: () => PedidoStatus.emAndamento,
    );
  }

  String get label {
    switch (this) {
      case PedidoStatus.emAndamento:
        return 'Em Andamento';
      case PedidoStatus.finalizado:
        return 'Finalizado';
      case PedidoStatus.cancelado:
        return 'Cancelado';
      case PedidoStatus.estornado:
        return 'Estornado';
    }
  }
}

enum ProdutoTipo {
  ec('EC'),
  m('M');

  const ProdutoTipo(this.value);
  final String value;

  factory ProdutoTipo.fromString(String value) {
    return ProdutoTipo.values.firstWhere(
      (e) => e.value == value,
      orElse: () => ProdutoTipo.ec,
    );
  }

  String get label {
    switch (this) {
      case ProdutoTipo.ec:
        return 'Edson Cesar';
      case ProdutoTipo.m:
        return 'Márcia';
    }
  }
}

enum CaixaStatus {
  aberto('aberto'),
  fechado('fechado');

  const CaixaStatus(this.value);
  final String value;

  factory CaixaStatus.fromString(String value) {
    return CaixaStatus.values.firstWhere(
      (e) => e.value == value,
      orElse: () => CaixaStatus.fechado,
    );
  }
}

enum MovimentacaoTipo {
  entrada('entrada'),
  saida('saida');

  const MovimentacaoTipo(this.value);
  final String value;

  factory MovimentacaoTipo.fromString(String value) {
    return MovimentacaoTipo.values.firstWhere(
      (e) => e.value == value,
      orElse: () => MovimentacaoTipo.entrada,
    );
  }
}

enum RelatorioTipo {
  diario('diario'),
  semanal('semanal'),
  mensal('mensal'),
  fechamentoCaixa('fechamento_caixa');

  const RelatorioTipo(this.value);
  final String value;

  factory RelatorioTipo.fromString(String value) {
    return RelatorioTipo.values.firstWhere(
      (e) => e.value == value,
      orElse: () => RelatorioTipo.diario,
    );
  }

  String get label {
    switch (this) {
      case RelatorioTipo.diario:
        return 'Diário';
      case RelatorioTipo.semanal:
        return 'Semanal';
      case RelatorioTipo.mensal:
        return 'Mensal';
      case RelatorioTipo.fechamentoCaixa:
        return 'Fechamento Caixa';
    }
  }
}

enum UsuarioPapel {
  operador('operador'),
  admin('admin');

  const UsuarioPapel(this.value);
  final String value;

  factory UsuarioPapel.fromString(String value) {
    return UsuarioPapel.values.firstWhere(
      (e) => e.value == value,
      orElse: () => UsuarioPapel.operador,
    );
  }
}

enum HistoricoAcao {
  criar('criar'),
  atualizar('atualizar'),
  deletar('deletar'),
  finalizar('finalizar'),
  cancelar('cancelar'),
  estornar('estornar');

  const HistoricoAcao(this.value);
  final String value;

  factory HistoricoAcao.fromString(String value) {
    return HistoricoAcao.values.firstWhere(
      (e) => e.value == value,
      orElse: () => HistoricoAcao.atualizar,
    );
  }
}

enum DespesaTipo {
  fixa('fixa'),
  variavel('variavel');

  const DespesaTipo(this.value);
  final String value;

  factory DespesaTipo.fromString(String value) {
    return DespesaTipo.values.firstWhere(
      (e) => e.value == value,
      orElse: () => DespesaTipo.variavel,
    );
  }

  String get label {
    switch (this) {
      case DespesaTipo.fixa:
        return 'Fixa';
      case DespesaTipo.variavel:
        return 'Variável';
    }
  }
}

enum InsumoUnidade {
  kg('kg'),
  unidade('un'),
  litro('l'),
  grama('g'),
  mililitro('ml'),
  pacote('pacote');

  const InsumoUnidade(this.value);
  final String value;

  factory InsumoUnidade.fromString(String value) {
    return InsumoUnidade.values.firstWhere(
      (e) => e.value == value,
      orElse: () => InsumoUnidade.unidade,
    );
  }
}
