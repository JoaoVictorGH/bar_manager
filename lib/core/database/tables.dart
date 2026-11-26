import 'package:drift/drift.dart';

class Categorias extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nome => text().unique()();
  TextColumn get descricao => text().nullable()();
  RealColumn get precoPadrao => real().withDefault(const Constant(0))();
  BoolColumn get ativo => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().nullable()();
}

class Produtos extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nome => text()();
  TextColumn get descricao => text().nullable()();
  IntColumn get categoriaId => integer().references(Categorias, #id)();
  RealColumn get preco => real()();
  RealColumn get precoCusto => real().withDefault(const Constant(0))();
  RealColumn get markupPercentual => real().withDefault(const Constant(100))();
  RealColumn get rendimentoLote => real().withDefault(const Constant(1))();
  TextColumn get tipo => text()();
  BoolColumn get ativo => boolean().withDefault(const Constant(true))();
  BoolColumn get controlaEstoque =>
      boolean().withDefault(const Constant(false))();
  TextColumn get observacoes => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().nullable()();
}

@TableIndex(name: 'idx_cardapios_data_unique', columns: {#data}, unique: true)
class Cardapios extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nome => text()();
  TextColumn get data => text()();
  BoolColumn get ativo => boolean().withDefault(const Constant(true))();
  BoolColumn get arquivado => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().nullable()();
}

@TableIndex(
  name: 'idx_itens_cardapio_cardapio_produto_unique',
  columns: {#cardapioId, #produtoId},
  unique: true,
)
class ItensCardapio extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get cardapioId => integer().references(Cardapios, #id)();
  IntColumn get produtoId => integer().references(Produtos, #id)();
  RealColumn get quantidadeDisponivel => real()();
  RealColumn get preco => real()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().nullable()();
}

class Pedidos extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get mesa => text().nullable()();
  TextColumn get status => text()();
  RealColumn get valorTotal => real().withDefault(const Constant(0))();
  RealColumn get desconto => real().withDefault(const Constant(0))();
  TextColumn get observacoes => text().nullable()();
  TextColumn get dataAbertura => text()();
  TextColumn get dataFechamento => text().nullable()();
  TextColumn get tipoPagamento => text().nullable()();
  RealColumn get receitaPix => real().withDefault(const Constant(0))();
  RealColumn get receitaCartao => real().withDefault(const Constant(0))();
  RealColumn get receitaDinheiro => real().withDefault(const Constant(0))();
  RealColumn get troco => real().withDefault(const Constant(0))();
  IntColumn get caixaId => integer().references(Caixa, #id).nullable()();
  IntColumn get pedidoOrigemId =>
      integer().references(Pedidos, #id).nullable()();
  BoolColumn get arquivado => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().nullable()();
}

@TableIndex(name: 'idx_itens_pedido_pedido_id', columns: {#pedidoId})
class ItensPedido extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get pedidoId => integer().references(Pedidos, #id)();
  IntColumn get produtoId => integer().references(Produtos, #id)();
  RealColumn get quantidade => real()();
  RealColumn get precoUnitario => real()();
  RealColumn get subtotal => real()();
  TextColumn get observacao => text().nullable()();
  TextColumn get produtoNomeSnapshot =>
      text().withDefault(const Constant(''))();
  TextColumn get categoriaNomeSnapshot =>
      text().withDefault(const Constant(''))();
  TextColumn get produtoTipoSnapshot =>
      text().withDefault(const Constant(''))();
  RealColumn get custoUnitarioSnapshot =>
      real().withDefault(const Constant(0))();
  RealColumn get markupSnapshot => real().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class Estoque extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get produtoId => integer().unique().references(Produtos, #id)();
  RealColumn get quantidadeAtual => real().withDefault(const Constant(0))();
  RealColumn get quantidadeMinima => real().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().nullable()();
}

@TableIndex(name: 'idx_movimentacoes_estoque_produto_id', columns: {#produtoId})
class MovimentacoesEstoque extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get produtoId => integer().references(Produtos, #id)();
  TextColumn get tipo => text()();
  RealColumn get quantidade => real()();
  RealColumn get saldoAnterior => real()();
  RealColumn get saldoPosterior => real()();
  TextColumn get observacao => text().nullable()();
  IntColumn get pedidoId => integer().references(Pedidos, #id).nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

@TableIndex(
  name: 'idx_lotes_estoque_produto_disponivel',
  columns: {#produtoId, #quantidadeDisponivel, #dataEntrada},
)
class LotesEstoque extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get produtoId => integer().references(Produtos, #id)();
  TextColumn get origem => text()(); // producao, compra_pronta ou legado
  RealColumn get quantidadeInicial => real()();
  RealColumn get quantidadeDisponivel => real()();
  RealColumn get custoUnitario => real().withDefault(const Constant(0))();
  RealColumn get valorTotal => real().withDefault(const Constant(0))();
  TextColumn get observacao => text().nullable()();
  DateTimeColumn get dataEntrada => dateTime()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().nullable()();
}

@TableIndex(name: 'idx_alocacoes_lote_item', columns: {#itemPedidoId})
@TableIndex(name: 'idx_alocacoes_lote_pedido', columns: {#pedidoId})
class AlocacoesLotePedido extends Table {
  IntColumn get id => integer().autoIncrement()();
  // Sem FK no item: ao remover um item do pedido, a alocacao continua como
  // trilha de auditoria da saida e da devolucao realizada.
  IntColumn get itemPedidoId => integer()();
  IntColumn get pedidoId => integer().references(Pedidos, #id)();
  IntColumn get produtoId => integer().references(Produtos, #id)();
  IntColumn get loteId => integer().references(LotesEstoque, #id)();
  RealColumn get quantidadeConsumida => real()();
  RealColumn get quantidadeDevolvida => real().withDefault(const Constant(0))();
  RealColumn get custoUnitarioSnapshot => real()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().nullable()();
}

class Caixa extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get dataAbertura => text()();
  TextColumn get dataFechamento => text().nullable()();
  RealColumn get saldoInicial => real().withDefault(const Constant(0))();
  RealColumn get saldoFinal => real().withDefault(const Constant(0))();
  RealColumn get dinheiroEsperado => real().withDefault(const Constant(0))();
  RealColumn get dinheiroContado => real().withDefault(const Constant(0))();
  RealColumn get diferencaCaixa => real().withDefault(const Constant(0))();
  RealColumn get receitaEc => real().withDefault(const Constant(0))();
  RealColumn get receitaM => real().withDefault(const Constant(0))();
  RealColumn get receitaTotal => real().withDefault(const Constant(0))();
  IntColumn get pedidosFinalizados =>
      integer().withDefault(const Constant(0))();
  IntColumn get pedidosCancelados => integer().withDefault(const Constant(0))();
  TextColumn get status => text()();
  TextColumn get observacoes => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().nullable()();
}

class FechamentosCaixa extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get caixaId => integer().references(Caixa, #id)();
  TextColumn get dataFechamento => text()();
  RealColumn get saldoInicial => real()();
  RealColumn get saldoFinal => real()();
  RealColumn get receitaEc => real()();
  RealColumn get receitaM => real()();
  RealColumn get receitaTotal => real()();
  IntColumn get totalPedidos => integer()();
  TextColumn get resumo => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class Relatorios extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get tipo => text()();
  TextColumn get dataInicio => text()();
  TextColumn get dataFim => text()();
  TextColumn get filtroEcM => text().nullable()();
  RealColumn get receitaTotal => real().withDefault(const Constant(0))();
  IntColumn get totalPedidos => integer().withDefault(const Constant(0))();
  IntColumn get produtosVendidos => integer().withDefault(const Constant(0))();
  RealColumn get ticketMedio => real().withDefault(const Constant(0))();
  RealColumn get lucroEstimado => real().withDefault(const Constant(0))();
  TextColumn get dadosJson => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class Configuracoes extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get chave => text().unique()();
  TextColumn get valor => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().nullable()();
}

class Historico extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get entidade => text()();
  IntColumn get entidadeId => integer().nullable()();
  TextColumn get acao => text()();
  TextColumn get dadosAnteriores => text().nullable()();
  TextColumn get dadosNovos => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class Usuarios extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nome => text()();
  TextColumn get email => text().unique().nullable()();
  TextColumn get senhaHash => text().nullable()();
  TextColumn get papel => text().withDefault(const Constant('operador'))();
  BoolColumn get ativo => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().nullable()();
}

class KPIs extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get dataReferencia => text()();
  TextColumn get tipo => text()();
  RealColumn get receitaEc => real().withDefault(const Constant(0))();
  RealColumn get receitaM => real().withDefault(const Constant(0))();
  RealColumn get receitaTotal => real().withDefault(const Constant(0))();
  IntColumn get totalPedidos => integer().withDefault(const Constant(0))();
  RealColumn get ticketMedio => real().withDefault(const Constant(0))();
  IntColumn get produtosVendidos => integer().withDefault(const Constant(0))();
  RealColumn get custoProdutos => real().withDefault(const Constant(0))();
  RealColumn get totalDespesas => real().withDefault(const Constant(0))();
  RealColumn get totalDescontos => real().withDefault(const Constant(0))();
  RealColumn get lucroEstimado => real().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class Insumos extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nome => text()();
  TextColumn get unidade => text()(); // kg, un, l, g, ml, pacote, etc
  RealColumn get precoAtual => real().withDefault(const Constant(0))();
  TextColumn get descricao => text().nullable()();
  /// Responsável financeiro do insumo. Mantém a mesma classificação EC/M
  /// usada nos produtos para facilitar a ficha técnica.
  TextColumn get responsavel => text().withDefault(const Constant('EC'))();
  BoolColumn get ativo => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().nullable()();
}

class ComprasInsumos extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get insumoId => integer().references(Insumos, #id)();
  RealColumn get quantidadeCompra => real()();
  TextColumn get unidadeCompra => text()();
  RealColumn get valorTotal => real()();
  RealColumn get quantidadeBase => real()();
  RealColumn get custoUnitarioBase => real()();
  DateTimeColumn get dataCompra => dateTime()();
  TextColumn get observacoes => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

@TableIndex(name: 'idx_produto_insumos_produto_id', columns: {#produtoId})
@TableIndex(
  name: 'idx_produto_insumo_unique',
  columns: {#produtoId, #insumoId},
  unique: true,
)
class ProdutoInsumos extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get produtoId => integer().references(Produtos, #id)();
  IntColumn get insumoId => integer().references(Insumos, #id)();
  RealColumn get quantidade => real()(); // quantity needed per unit of product
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().nullable()();
}

@TableIndex(name: 'idx_despesas_dia_operacional', columns: {#diaOperacional})
class Despesas extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get data => text()(); // YYYY-MM-DD HH:mm
  TextColumn get diaOperacional => text().withDefault(const Constant(''))();
  TextColumn get tipo => text()(); // 'fixa' or 'variavel'
  TextColumn get descricao => text()();
  RealColumn get valor => real()();
  IntColumn get insumoId => integer().references(Insumos, #id).nullable()();
  TextColumn get observacoes => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().nullable()();
}
