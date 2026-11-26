import 'package:bar_manager/core/database/app_database.dart';

class DatabaseService {
  final AppDatabase _db;

  DatabaseService(this._db);

  AppDatabase get db => _db;

  $$CategoriasTableTableManager get categorias => _db.managers.categorias;
  $$ProdutosTableTableManager get produtos => _db.managers.produtos;
  $$CardapiosTableTableManager get cardapios => _db.managers.cardapios;
  $$ItensCardapioTableTableManager get itensCardapio =>
      _db.managers.itensCardapio;
  $$PedidosTableTableManager get pedidos => _db.managers.pedidos;
  $$ItensPedidoTableTableManager get itensPedido => _db.managers.itensPedido;
  $$EstoqueTableTableManager get estoque => _db.managers.estoque;
  $$MovimentacoesEstoqueTableTableManager get movimentacoesEstoque =>
      _db.managers.movimentacoesEstoque;
  $$LotesEstoqueTableTableManager get lotesEstoque =>
      _db.managers.lotesEstoque;
  $$AlocacoesLotePedidoTableTableManager get alocacoesLotePedido =>
      _db.managers.alocacoesLotePedido;
  $$CaixaTableTableManager get caixa => _db.managers.caixa;
  $$FechamentosCaixaTableTableManager get fechamentosCaixa =>
      _db.managers.fechamentosCaixa;
  $$RelatoriosTableTableManager get relatorios => _db.managers.relatorios;
  $$ConfiguracoesTableTableManager get configuracoes =>
      _db.managers.configuracoes;
  $$HistoricoTableTableManager get historico => _db.managers.historico;
  $$UsuariosTableTableManager get usuarios => _db.managers.usuarios;
  $$KPIsTableTableManager get kPIs => _db.managers.kPIs;
  $$InsumosTableTableManager get insumos => _db.managers.insumos;
  $$ComprasInsumosTableTableManager get comprasInsumos =>
      _db.managers.comprasInsumos;
  $$ProdutoInsumosTableTableManager get produtoInsumos =>
      _db.managers.produtoInsumos;
  $$DespesasTableTableManager get despesas => _db.managers.despesas;
}

