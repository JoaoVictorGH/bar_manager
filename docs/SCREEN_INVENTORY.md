# Inventário Completo de Telas, Modais e Estados

> **Total identificado:** **19 classes `Page` principais/secundárias** distribuídas em **13 módulos**, além de **36+ modais, bottom sheets e diálogos** mapeados diretamente no código.

---

## 1. Módulo: Dashboard (`lib/features/dashboard/`)

### 1.1 `DashboardPage`
- **Arquivo:** `lib/features/dashboard/presentation/pages/dashboard_page.dart` (922 linhas)
- **Rota:** `/` (Tab 0 — `Início` no `AppBottomDock`)
- **Finalidade:** Visão operacional imediata: status do caixa, métricas financeiras/operacionais do dia, atalho para continuar operação, acesso rápido, pedidos em andamento, alertas de estoque, produtos mais vendidos e lembrete de backup.
- **Widgets utilizados:** `AppShell` (`showAppBar: false`), `_BrandHeader`, `_CashStatusBadge`, `_AnalyticsGrid`, `_DashboardMetricCard` (com `SparklineWidget`), `FilledButton.icon`, `_QuickActions` (`_SmallAction`), `_OpenOrders`, `_StockAlert`, `_TopProducts`, `_BackupReminder`, `EmptyState`, `_DashboardLoading` (`SkeletonCard`), `RefreshIndicator`.
- **Dados consumidos:** `dashboardControllerProvider` (`DashboardState`), `historicoSemanalProvider` (`KpiDiario`), `backupPendenteProvider`, `caixaAbertoProvider`.
- **Ações disponíveis:** Pull-to-refresh; "Continuar operação" (novo pedido ou ir para `/caixa`); atalhos para `/cardapio`, `/estoque`, `/pedidos`, `/relatorios`, `/backup`; tocar no grid financeiro abre bottom sheet; tocar em produto mais vendido abre bottom sheet.
- **Dependências funcionais:** `DashboardRepository`, `CaixaRepository`, `PedidoFormPage`.
- **Componentes compartilhados:** `AppShell`, `EmptyState`, `SkeletonCard`, `SparklineWidget`, `ErrorDialog`.
- **Modais / Bottom Sheets:**
  - `_showFinancialDetails`: `showModalBottomSheet` com receita total, Pix, cartão, dinheiro líquido, custo vendido, lucro e despesas.
  - `_showProduct`: `showModalBottomSheet` com resumo do produto mais vendido (7/30 dias, unidades, receita, custo, margem, EC/M).
- **Estados:** Loading (`_DashboardLoading`), Erro (`EmptyState` com retry), Vazio (listas vazias de pedidos/produtos), Populado.
- **Necessidade de reconstrução visual:** Alta (tela principal / cartão de visitas da nova identidade grafite/preto/laranja).
- **Complexidade estimada:** **Alta** (muitos blocos analíticos e modais locais).

---

## 2. Módulo: Pedidos (`lib/features/pedidos/`)

### 2.1 `PedidosPage`
- **Arquivo:** `lib/features/pedidos/presentation/pages/pedidos_page.dart` (601 linhas)
- **Rota:** `/pedidos` (Tab 1 — `Pedidos`)
- **Finalidade:** Lista operacional de pedidos do dia/histórico com filtros por status (`em_andamento`, `finalizado`, `cancelado`, `estornado`), busca e criação de novo pedido.
- **Widgets utilizados:** `AppShell`, `PremiumSearchField`, `PremiumChip`, `PremiumCard`, `StatusBadge`, `EmptyState`, `LoadingView`, `FloatingActionButton` / `PremiumFAB`.
- **Dados consumidos:** `getPedidosProvider`, `caixaAbertoProvider`.
- **Ações disponíveis:** Filtrar por status, buscar pedido, abrir detalhe (`/pedidos/:pedidoId`), criar pedido (`PedidoFormPage` via `Navigator.push`).
- **Dependências funcionais:** `PedidoRepository`, `CaixaRepository`.
- **Componentes compartilhados:** `AppShell`, `PremiumSearchField`, `PremiumChip`, `PremiumCard`, `StatusBadge`, `EmptyState`, `LoadingView`, `ErrorDialog`.
- **Estados:** Loading, Erro, Caixa fechado / Lista vazia (`EmptyState`), Populado.
- **Necessidade de reconstrução visual:** Alta.
- **Complexidade estimada:** **Média**.

### 2.2 `PedidoDetailPage`
- **Arquivo:** `lib/features/pedidos/presentation/pages/pedido_detail_page.dart` (1906 linhas)
- **Rota:** `/pedidos/:pedidoId` (rota filha GoRouter)
- **Finalidade:** Detalhe completo do pedido em andamento ou histórico: visualização/edição de itens, cálculo de desconto, seleção de pagamento (Pix, Cartão, Dinheiro, Misto), troco, QR Code Pix, finalização, cancelamento e estorno.
- **Widgets utilizados:** `AppShell` (com `bottomPanel` fixo para resumo/finalização), cabeçalho côncavo, controles circulares de quantidade, lista de itens, seletores horizontais de pagamento, `QrImageView` (`qr_flutter`).
- **Dados consumidos:** `getPedidoByIdProvider`, itens do pedido, cardápio ativo, `databaseServiceProvider.configuracoes` (**acoplamento direto a ser removido**).
- **Ações disponíveis:** Adicionar/editar/remover item (atualiza estoque/cardápio atomicamente), aplicar desconto, escolher forma de pagamento, gerar QR Pix, finalizar pedido, cancelar pedido, estornar pedido.
- **Dependências funcionais:** `PedidoRepository`, `FinalizarPedidoUseCase`, `CardapioRepository`, `ConfiguracaoRepository` (via `databaseServiceProvider` hoje).
- **Componentes compartilhados:** `AppShell`, `PremiumDialog`, `AnimatedSnackBar`, `StatusBadge`, `QuantityStepperField`.
- **Modais / Bottom Sheets / Diálogos:**
  - `showModalBottomSheet` (linha 822): seletor de itens do cardápio para adicionar ao pedido.
  - `showDialog<_PagamentoPedido>` (linha 1303): diálogo de pagamento detalhado / misto / troco / Pix QR.
  - `PremiumDialog.show` (linha 1854): confirmação de cancelamento/estorno com impacto em estoque.
- **Estados:** Loading, Erro, Pedido bloqueado (finalizado/cancelado/estornado), Em andamento editável.
- **Necessidade de reconstrução visual:** Muito Alta (fluxo de maior frequência operacional).
- **Complexidade estimada:** **Muito Alta** (1906 linhas; precisa ser decomposta em subwidgets).

### 2.3 `PedidoFormPage`
- **Arquivo:** `lib/features/pedidos/presentation/pages/pedido_form_page.dart` (656 linhas)
- **Rota:** Imperativa via `Navigator.push` (`MaterialPageRoute`)
- **Finalidade:** Criação de novo pedido vinculado ao caixa aberto, com seleção múltipla de itens do cardápio ativo, quantidades e observações.
- **Widgets utilizados:** `AppShell`, `PremiumSearchField`, `PremiumCard`, `QuantityStepperField`, `PremiumTextField`, `FilledButton`.
- **Dados consumidos:** `caixaAbertoProvider`, `cardapioAtivoProvider`, `pedidoRepositoryProvider`.
- **Ações disponíveis:** Selecionar produtos/quantidades do cardápio, informar cliente/observação, criar pedido e retornar `pedido.id`.
- **Componentes compartilhados:** `AppShell`, `PremiumSearchField`, `QuantityStepperField`, `AnimatedSnackBar`, `EmptyState`.
- **Estados:** Loading, Cardápio indisponível/esgotado (`EmptyState`), Formulário ativo.
- **Necessidade de reconstrução visual:** Alta.
- **Complexidade estimada:** **Média-Alta**.

---

## 3. Módulo: Cardápio (`lib/features/cardapio/`)

### 3.1 `CardapioPage`
- **Arquivo:** `lib/features/cardapio/presentation/pages/cardapio_page.dart` (1975 linhas — contém 3 páginas)
- **Rota:** `/cardapio` (Tab 2 — `Cardápio`)
- **Finalidade:** Gerenciamento do cardápio operacional do dia: busca, carrossel curvo de categorias (`TodayMenuProductCarousel` / `CurvedCategorySelector`), lista de itens oferecidos com limite diário, histórico recolhido e cópia do último cardápio.
- **Widgets utilizados:** `AppShell`, `TodayMenuProductCarousel`, `CurvedCategorySelector`, `PremiumSearchField`, `PremiumCard`, `StatusBadge`, `EmptyState`.
- **Dados consumidos:** `cardapioAtivoProvider`, `cardapiosProvider`, `categoriasListProvider`, `produtosListProvider`, `estoquesProvider`.
- **Ações disponíveis:** Buscar/filtrar por categoria, abrir/editar cardápio (`CardapioFormPage`), ver detalhes (`CardapioDetailPage`), copiar último cardápio (prévia editável), arquivar/excluir.
- **Modais / Bottom Sheets / Diálogos:**
  - `showModalBottomSheet<bool>` (linha 377): prévia editável de "Copiar último cardápio".
  - `PremiumDialog.show` (linhas 745, 778, 1949): confirmações de arquivamento/exclusão.
  - `showDialog<bool>` (linha 1562): diálogo de edição rápida / seleção de quantidade.
- **Necessidade de reconstrução visual:** Alta (já recebeu refinamento Dark-First recente, precisa alinhar à nova paleta grafite/laranja).
- **Complexidade estimada:** **Muito Alta** (arquivo de 1975 linhas com 3 telas embutidas).

### 3.2 `CardapioFormPage` (em `cardapio_page.dart:812`)
- **Rota:** Imperativa (`Navigator.push`)
- **Finalidade:** Criar ou editar os itens e limites diários do cardápio para uma data operacional, respeitando saldo em estoque.
- **Widgets/Ações:** Seleção de produtos ativos com estoque, entrada numérica direta de quantidade, validação contra estoque, salvar cardápio.
- **Complexidade estimada:** **Alta**.

### 3.3 `CardapioDetailPage` (em `cardapio_page.dart:968`)
- **Rota:** Imperativa (`Navigator.push`)
- **Finalidade:** Visualização detalhada de um cardápio (ativo ou histórico), com atalho para iniciar pedido ou ir ao caixa.
- **Complexidade estimada:** **Média**.

---

## 4. Módulo: Caixa (`lib/features/caixa/`)

### 4.1 `CaixaPage`
- **Arquivo:** `lib/features/caixa/presentation/pages/caixa_page.dart` (539 linhas)
- **Rota:** `/caixa` (Tab 3 — `Caixa`)
- **Finalidade:** Abertura de caixa (início do dia operacional), resumo em tempo real do caixa aberto (saldo inicial, vendas por meio de pagamento, dinheiro esperado), atalho para encerramento e histórico recolhido de caixas anteriores.
- **Widgets utilizados:** `AppShell`, `HeroCard` / `MetricCard`, `PremiumCard`, `FilledButton`, `EmptyState`.
- **Modais / Diálogos:** `showDialog<double>` (linha 410) para informar saldo inicial na abertura do caixa.
- **Ações disponíveis:** Abrir caixa, consultar resumo, navegar para `EncerrarDiaPage`, expandir histórico de caixas.
- **Complexidade estimada:** **Média**.

### 4.2 `EncerrarDiaPage`
- **Arquivo:** `lib/features/caixa/presentation/pages/encerrar_dia_page.dart` (1290 linhas)
- **Rota:** `/encerrar-dia` (também aberta via `Navigator.push` a partir de `CaixaPage:528`)
- **Finalidade:** Conferência física do dinheiro contado, validação de bloqueio por pedidos em andamento, exibição de diferença de caixa, despesas do turno e fechamento transacional (caixa + snapshot + KPI + relatório + arquivamentos).
- **Modais / Diálogos:** `PremiumDialog.show` (linhas 1172, 1225) para confirmação irreversível de fechamento.
- **Complexidade estimada:** **Alta**.

---

## 5. Módulo: Mais (`lib/features/mais/`)

### 5.1 `MaisPage`
- **Arquivo:** `lib/features/mais/presentation/pages/mais_page.dart` (198 linhas)
- **Rota:** `/mais` (Tab 4 — `Mais`)
- **Finalidade:** Hub de navegação secundária agrupado em 3 seções: *Cadastros* (Produtos, Categorias, Insumos e custos), *Operação e gestão* (Estoque, Despesas, Relatórios, Histórico) e *Aplicativo* (Backup, Configurações, Sobre).
- **Widgets utilizados:** `AppShell`, `CustomScrollView`, `SliverList`, `Card`, `ListTile`.
- **Complexidade estimada:** **Baixa**.

---

## 6. Módulo: Produtos e Categorias (`lib/features/produtos/`)

### 6.1 `ProdutosPage`
- **Arquivo:** `lib/features/produtos/presentation/pages/produtos_page.dart` (1453 linhas — inclui Categorias)
- **Rota:** `/produtos`
- **Finalidade:** Listagem, busca, filtro (ativos/inativos, categoria, responsável EC/M), visualização de custo/markup/preço sugerido e ações contextuais (editar, ficha técnica, inativar/reativar).
- **Modais / Diálogos:** `showModalBottomSheet` (linha 228) para detalhes/ações do produto; `PremiumDialog.show` (linha 786) para inativação/exclusão.
- **Complexidade estimada:** **Alta**.

### 6.2 `ProdutoFormPage`
- **Arquivo:** `lib/features/produtos/presentation/pages/produto_form_page.dart` (776 linhas)
- **Rota:** Imperativa (`Navigator.push`)
- **Finalidade:** Cadastro e edição de produto (categoria, responsável `EC`/`M`, preço, custo, markup, rendimento, observações), com criação contextual de categoria e detecção de duplicata inativa ("Reativar e editar").
- **Modais / Diálogos:** `PremiumDialog.show` (linha 685) para reativação de duplicata inativa.
- **Complexidade estimada:** **Média-Alta**.

### 6.3 `CategoriasPage` / `CategoriasPageWrapper` e `_CategoriaFormPage`
- **Arquivo:** `lib/features/produtos/presentation/pages/produtos_page.dart` (linhas 821–1453)
- **Rota:** `/categorias`
- **Finalidade:** Listagem, filtro de ativas/inativas, criação, edição e inativação/reativação de categorias (com preço padrão inicial).
- **Modais / Diálogos:** `PremiumDialog.show` (linhas 1191, 1389).
- **Complexidade estimada:** **Média**.

---

## 7. Módulo: Insumos e Ficha Técnica (`lib/features/insumos/`)

### 7.1 `InsumosPage` + `_InsumoFormSheet`
- **Arquivo:** `lib/features/insumos/presentation/pages/insumos_page.dart` (1042 linhas)
- **Rota:** `/insumos`
- **Finalidade:** Cadastro de insumos (unidade-base `kg`, `g`, `l`, `ml`, `un`, `pacote`), registro de compras com conversão automática, histórico de compras e recálculo automático de custo dos produtos vinculados.
- **Modais / Bottom Sheets / Diálogos:** `showModalBottomSheet` (linhas 26, 548) para formulário de insumo e registro de compra; `showDialog` (linha 389); `PremiumDialog.show` (linhas 506, 636, 974).
- **Complexidade estimada:** **Alta**.

### 7.2 `ProdutoInsumosPage`
- **Arquivo:** `lib/features/insumos/presentation/pages/produto_insumos_page.dart` (733 linhas)
- **Rota:** Imperativa (`Navigator.push`)
- **Finalidade:** Montagem da ficha técnica por lote do produto, separando insumos por responsável `EC`/`M` em abas, exibindo custo do lote, custo unitário, preço sugerido e aplicação opcional do novo preço.
- **Modais / Bottom Sheets:** `PremiumBottomSheet.show` (linhas 354, 580).
- **Complexidade estimada:** **Média-Alta**.

---

## 8. Módulo: Estoque (`lib/features/estoque/`)

### 8.1 `EstoquePage`
- **Arquivo:** `lib/features/estoque/presentation/pages/estoque_page.dart` (1405 linhas — contém 3 páginas)
- **Rota:** `/estoque`
- **Finalidade:** Controle de saldo de produtos finais, alertas (esgotado/baixo), ajuste de estoque mínimo e atalhos para entrada/saída/histórico.
- **Modais / Bottom Sheets / Diálogos:** `PremiumBottomSheet.show` (linha 485) para detalhes/lotes FIFO; `showDialog<double>` (linha 615) para estoque mínimo.
- **Complexidade estimada:** **Alta**.

### 8.2 `HistoricoEstoquePage` (em `estoque_page.dart:710`)
- **Rota:** Imperativa (`Navigator.push`)
- **Finalidade:** Auditoria de movimentações de estoque (entradas, saídas, devoluções, correções, pedido relacionado).
- **Complexidade estimada:** **Média**.

### 8.3 `MovimentacaoFormPage` (em `estoque_page.dart:914`)
- **Rota:** Imperativa (`Navigator.push`)
- **Finalidade:** Registro de entrada (cria lote FIFO `producao`/`compra_pronta`) ou ajuste manual de estoque.
- **Complexidade estimada:** **Média**.

---

## 9. Módulo: Despesas (`lib/features/despesas/`)

### 9.1 `DespesasPage` + `_DespesaFormSheet`
- **Arquivo:** `lib/features/despesas/presentation/pages/despesas_page.dart` (982 linhas)
- **Rota:** `/despesas`
- **Finalidade:** Lançamento e gestão de despesas fixas e variáveis vinculadas ao dia operacional (inclusive após meia-noite no caixa aberto), com vínculo opcional a insumo.
- **Modais / Bottom Sheets / Diálogos:** `showModalBottomSheet<bool>` (linha 574) para `_DespesaFormSheet`; `PremiumDialog.show` (linha 588) para exclusão.
- **Complexidade estimada:** **Média**.

---

## 10. Módulo: Relatórios e Histórico (`lib/features/relatorios/`)

### 10.1 `RelatoriosPage` + `GerarRelatorioFormPage`
- **Arquivo:** `lib/features/relatorios/presentation/pages/relatorios_page.dart` (1944 linhas)
- **Rota:** `/relatorios` (`GerarRelatorioFormPage` na linha 1613 via `Navigator.push`)
- **Finalidade:** Visões analíticas (*Resumo, Tendências, Previsão, Custos, Arquivos*), rankings por produto e EC/M, pressão de custos, previsão semanal (4 ocorrências do mesmo dia da semana) e exportação em PDF/Excel.
- **Modais / Diálogos:** `showDialog` (linha 1406); `PremiumDialog.show` (linhas 1572, 1597, 1805).
- **Complexidade estimada:** **Muito Alta** (1944 linhas, múltiplas abas e gráficos/exportação).

### 10.2 `HistoricoPage`
- **Arquivo:** `lib/features/relatorios/presentation/pages/historico_page.dart` (1020 linhas)
- **Rota:** `/historico`
- **Finalidade:** Consulta de resultados históricos semanais e mensais consolidados a partir dos snapshots de fechamento.
- **Complexidade estimada:** **Média-Alta**.

---

## 11. Módulos de Sistema (`backup`, `configuracoes`, `sobre`)

### 11.1 `BackupPage`
- **Arquivo:** `lib/features/backup/presentation/pages/backup_page.dart` (342 linhas)
- **Rota:** `/backup`
- **Finalidade:** Exportar pacote `.gcz` com checksum, validar e restaurar backup com prévia e confirmação reforçada, e limpar backups locais antigos.
- **Diálogos:** `PremiumDialog.show` (linhas 84, 144).
- **Complexidade estimada:** **Baixa-Média**.

### 11.2 `ConfiguracoesPage`
- **Arquivo:** `lib/features/configuracoes/presentation/pages/configuracoes_page.dart` (655 linhas)
- **Rota:** `/configuracoes`
- **Finalidade:** Nome do negócio, tema (claro/escuro/sistema), modo de visualização confortável (`comfortableView`), chave Pix (telefone) e lembrete de backup.
- **Modais / Bottom Sheets:** `PremiumBottomSheet.show<bool>` (linhas 262, 317).
- **Complexidade estimada:** **Média**.

### 11.3 `SobrePage`
- **Arquivo:** `lib/features/sobre/presentation/pages/sobre_page.dart` (109 linhas)
- **Rota:** `/sobre`
- **Finalidade:** Identidade visual, versão (`AppInfo.versionLabel`) e orientações de uso offline/backup.
- **Complexidade estimada:** **Baixa**.
