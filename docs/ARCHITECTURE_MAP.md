# Mapa de Arquitetura Técnica — Gestor Cezinha V1

---

## 1. Visão em Camadas

```text
┌─────────────────────────────────────────────────────────────────┐
│ PRESENTATION (lib/features/*/presentation/ + lib/shared/widgets)│
│  • Pages & Subwidgets (ConsumerStatefulWidget / StatelessWidget)│
│  • Riverpod Controllers & Providers                             │
│  • AppShell + AppBottomDock + GoRouter                          │
└───────────────────────────────┬─────────────────────────────────┘
                                │ (Contratos de Repositório / UseCases)
┌───────────────────────────────▼─────────────────────────────────┐
│ DOMAIN (lib/features/*/domain/ + lib/shared/usecases/)          │
│  • Interfaces de Repositório (abstract class)                   │
│  • UseCases (AbrirCaixa, FecharCaixa, CreatePedido,             │
│    FinalizarPedido, GetDashboardData, Get/SetConfiguracao)      │
│  • Serviços puros (UnidadeConversor, PrevisaoDemandaService)    │
│  • Entidades específicas (DashboardData, CaixaResumo)           │
└───────────────────────────────┬─────────────────────────────────┘
                                │
┌───────────────────────────────▼─────────────────────────────────┐
│ DATA & CORE INFRA (lib/features/*/data/ + lib/core/database/)   │
│  • RepositoryImpl (transações atômicas, snapshots, FIFO)        │
│  • BackupService (.gcz / SHA-256), RelatorioExportService       │
│  • DatabaseService -> AppDatabase (Drift 2 / SQLite schema 16)  │
└─────────────────────────────────────────────────────────────────┘
```

---

## 2. Mapa de Providers Riverpod e Invalidação Coordenada

| Domínio | Providers de Infra | Providers de Leitura / Estado |
|---|---|---|
| Global / Config | `appDatabaseProvider`, `databaseServiceProvider`, `loggerProvider`, `historicoServiceProvider` | `appConfigProvider` (`StateNotifierProvider`) |
| Caixa | `caixaRepositoryProvider`, `abrirCaixaUseCaseProvider`, `fecharCaixaUseCaseProvider` | `caixasProvider`, `caixaAbertoProvider`, `caixaResumoAtualProvider(id)`, `diaOperacionalProvider` |
| Dashboard | `dashboardRepositoryProvider`, `getDashboardDataUseCaseProvider` | `dashboardControllerProvider`, `backupPendenteProvider`, `historicoSemanalProvider`, `historicoMensalProvider` |
| Pedidos | `pedidoRepositoryProvider` | `getPedidosProvider(status?)`, `getPedidoByIdProvider(id)`, `getPedidosByDateProvider(data)` |
| Cardápio | `cardapioRepositoryProvider` | `cardapiosProvider`, `cardapioAtivoProvider`, `cardapioByIdProvider(id)` |
| Produtos / Categorias | `produtoRepositoryProvider`, `categoriaRepositoryProvider` | `produtosListProvider`, `produtosByCategoriaProvider(id)`, `categoriasListProvider` |
| Estoque | `estoqueRepositoryProvider` | `estoquesProvider`, `estoqueByProdutoProvider(id)` |
| Insumos | `insumoRepositoryProvider`, `compraInsumoRepositoryProvider`, `produtoInsumoRepositoryProvider` | `insumosListProvider`, `insumosAtivosProvider`, `comprasInsumoProvider(id?)`, `custoProdutoProvider(id)` |
| Despesas | `despesaRepositoryProvider` | `despesasHojeProvider`, `totalDespesasHojeProvider` |
| Relatórios | `relatorioRepositoryProvider` | `relatoriosListProvider`, `previsaoDemandaProvider`, `pressaoCustosProvider(dias)` |
| Configurações | `configuracaoRepositoryProvider`, `getConfiguracaoProvider`, `setConfiguracaoProvider` | Lidos sob demanda / `appConfigProvider` |

### Grafo de Invalidação Obrigatório (Preservar na Reconstrução)
- **Criar/Alterar/Cancelar/Estornar/Finalizar Pedido** → invalida `getPedidosProvider`, `getPedidoByIdProvider`, `cardapioAtivoProvider`, `estoquesProvider`, `caixaResumoAtualProvider`, `dashboardControllerProvider`.
- **Entrada/Saída/Ajuste de Estoque** → invalida `estoquesProvider`, `estoqueByProdutoProvider`, `dashboardControllerProvider`.
- **Abrir/Fechar Caixa** → invalida `caixaAbertoProvider`, `caixasProvider`, `diaOperacionalProvider`, `dashboardControllerProvider`, `relatoriosListProvider`, `cardapioAtivoProvider`.
- **Nova Compra de Insumo / Edição de Ficha** → invalida `comprasInsumoProvider`, `custoProdutoProvider`, `produtosListProvider`, `pressaoCustosProvider`.
- **Restaurar Backup** → `AppDatabaseReloadScope.of(context).reloadDatabase()` recria `AppDatabase` e incrementa `_generation` do `ProviderScope`.

---

## 3. Mapa de Rotas e Navegação

- **GoRouter (`lib/core/config/app_router.dart`):**
  - `StatefulShellRoute` (5 abas com `Offstage` + `AnimatedOpacity`/`AnimatedSlide` de 180 ms):
    - `/` (`dashboard`)
    - `/pedidos` (`pedidos`) → filha `:pedidoId` (`PedidoDetailPage`)
    - `/cardapio` (`cardapio`)
    - `/caixa` (`caixa`)
    - `/mais` (`mais`)
  - Rotas top-level fora da dock (renderizam `AppShell` com `AppBottomDock` próprio quando fora do shell): `/produtos`, `/categorias`, `/estoque`, `/relatorios`, `/configuracoes`, `/backup`, `/sobre`, `/insumos`, `/despesas`, `/encerrar-dia`, `/historico`.
- **Navegação Imperativa (`Navigator.push`):** Usada para formulários modais/full-screen (`PedidoFormPage`, `ProdutoFormPage`, `_CategoriaFormPage`, `CardapioFormPage`, `CardapioDetailPage`, `HistoricoEstoquePage`, `MovimentacaoFormPage`, `ProdutoInsumosPage`, `GerarRelatorioFormPage`).

---

## 4. Schema do Banco (`AppDatabase`, `schemaVersion = 16`, 21 Tabelas)

| Grupo | Tabelas (21) | Observações Críticas |
|---|---|---|
| Catálogo | `categorias`, `produtos` | `produtos.tipo` (`EC`/`M`); `produtos.ativo` / `categorias.ativo` para soft-delete |
| Custos | `insumos`, `compras_insumos`, `produto_insumos` | Conversão de unidades; custo atualizado pela compra cronologicamente mais recente |
| Cardápio | `cardapios`, `itens_cardapio` | 1 cardápio por data operacional; limite diário vinculado ao estoque |
| Pedidos | `pedidos`, `itens_pedido` | `itens_pedido` congela snapshots (nome, categoria, EC/M, preço, custo FIFO, markup) |
| Estoque | `estoque`, `movimentacoes_estoque`, `lotes_estoque`, `alocacoes_lote_pedido` | FIFO por lote; `alocacoes_lote_pedido` garante devolução exata sem duplicidade |
| Caixa | `caixa`, `fechamentos_caixa` | Apenas 1 caixa `aberto`; data de abertura define o dia operacional (atravessa 0h) |
| Análise | `k_p_is`, `relatorios`, `despesas` | `k_p_is` e `relatorios` congelam dados no fechamento |
| Sistema | `configuracoes`, `historico`, `usuarios` | `usuarios` sem uso ativo na V1; `PRAGMA foreign_keys = ON` |

---

## 5. Pontos de Acoplamento UI ↔ Dados a Desacoplar

| Arquivo em `presentation/` | Acoplamento Identificado | Ação de Desacoplamento Recomendada |
|---|---|---|
| `relatorio_controller.dart` (L2, L44-80) | Importa `package:drift/drift.dart` e executa `db.customSelect` com SQL bruto | Mover query `pressaoCustos` para `RelatorioRepository` / `RelatorioRepositoryImpl` |
| `pedido_detail_page.dart` (L21, L1278) | Chama `ref.read(databaseServiceProvider).configuracoes.get()` direto na UI | Consumir via `getConfiguracaoProvider` / `configuracaoRepositoryProvider` |
| `relatorios_page.dart` (L5, L1082, L1110) | Passa `databaseServiceProvider` direto para serviços de exportação/previsão | Expor via providers de domínio/serviço no `relatorio_controller.dart` |
| `backup_page.dart` (L12, L38, L69, L102) | Instancia `BackupService(ref.read(databaseServiceProvider))` na UI | Criar `backupServiceProvider` no módulo `backup` |
| Páginas monolíticas (`cardapio_page.dart`, `relatorios_page.dart`, `pedido_detail_page.dart`, `produtos_page.dart`, `estoque_page.dart`) | Múltiplas telas, modais e regras de estado local no mesmo arquivo | Extrair subwidgets e sub-rotas/componentes antes ou durante a reconstrução visual |
