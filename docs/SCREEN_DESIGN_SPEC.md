# EspecificaÃ§Ã£o Visual Tela a Tela (Por MÃ³dulo)

> **Base:** Todas as 19 pÃ¡ginas de [SCREEN_INVENTORY.md](file:///c:/bar_manager/docs/SCREEN_INVENTORY.md) aplicando os tokens de [DESIGN_SYSTEM_SPEC.md](file:///c:/bar_manager/docs/DESIGN_SYSTEM_SPEC.md) e componentes de [VISUAL_COMPONENT_SPEC.md](file:///c:/bar_manager/docs/VISUAL_COMPONENT_SPEC.md).  
> **Regra de composiÃ§Ã£o:** Cada mÃ³dulo tem layout adequado Ã  sua tarefa â€” nÃ£o forÃ§ar layout idÃªntico em todas as telas, mas manter 100% da mesma famÃ­lia visual Obsidian & Ember.

---

## 1. Dashboard (`DashboardPage` â€” `/`)
- **Problemas atuais:** Paleta navy/Ã¢mbar, mistura de cards locais (`_DashboardMetricCard`) com estilos avulsos.
- **Nova composiÃ§Ã£o:**
  1. **Brand Header compacto:** Logo (`AppLogo`), nome do negÃ³cio, data operacional + `_CashStatusBadge` (verde `#22C55E` se aberto, grafite/laranja se fechado).
  2. **Grid AnalÃ­tico 2Ã—2 (`MetricCard`):** Receita do dia, Pedidos finalizados, Ticket mÃ©dio e Dinheiro esperado â€” fundo `#181B20`, borda `#2B303A`, `SparklineWidget` em laranja/verde e `tabularFigures`. Tocar abre `PremiumBottomSheet` detalhado.
  3. **CTA Principal (`PremiumButton` primary):** Largura total (`52 dp`), `#FF6B1A`, "Continuar operaÃ§Ã£o" (novo pedido ou abrir caixa).
  4. **Acesso RÃ¡pido:** 2 cards horizontais (`CardÃ¡pio`, `Estoque`) em `#181B20` com Ã­cones em container `#20242B`.
  5. **Blocos Operacionais:** Pedidos em andamento (com `StatusBadge`), Alerta de estoque baixo/esgotado (borda `#F59E0B`/`#EF4444` se ativo), Ranking "Mais vendidos" (tocar abre sheet de 7/30 dias) e Lembrete de backup (se pendente).
- **Responsividade:** Grid 2Ã—2 usa `FittedBox` nos valores para `320 dp` + fonte `150%`.

---

## 2. Pedidos (`PedidosPage`, `PedidoDetailPage`, `PedidoFormPage`)

### 2.1 `PedidosPage` (`/pedidos`)
- **Nova composiÃ§Ã£o:** `PageHeader` com contador do dia + `PremiumSearchField` + faixa horizontal de `PremiumChip` (`Todos`, `Em andamento`, `Finalizados`, `Cancelados`, `Estornados`) + lista de `PremiumCard` (nÃºmero do pedido, horÃ¡rio, quantidade de itens, total `tabularFigures` em destaque, `StatusBadge` e meio de pagamento) + `PremiumFAB` laranja.

### 2.2 `PedidoDetailPage` (`/pedidos/:pedidoId`)
- **Problemas atuais:** Arquivo monolÃ­tico de 1906 linhas; estilos locais misturados.
- **DecomposiÃ§Ã£o obrigatÃ³ria antes/durante UI:** Extrair seÃ§Ãµes (`_PedidoHeader`, `_PedidoItensList`, `_PedidoPagamentoPanel`, `_PedidoPagamentoDialog`, `_AdicionarItemSheet`).
- **Nova composiÃ§Ã£o:**
  - Topo compacto com nÃºmero, data, `StatusBadge` e botÃ£o `+ Adicionar item` (apenas `em_andamento`).
  - Lista de itens em `PremiumCard` com `ProductBadge` (`EC`/`M`), subtotal em `tabularFigures` e `QuantityStepperField` circular quando editÃ¡vel.
  - **`bottomPanel` fixo acima do dock:** Resumo financeiro (`Bruto`, `Desconto`, `Total LÃ­quido` em `currencyLarge` laranja), seletor horizontal de pagamento (`Pix`, `CartÃ£o`, `Dinheiro`, `Misto`) e botÃ£o primÃ¡rio `Finalizar Pedido` (`#FF6B1A`).
  - **Modais:** `PremiumBottomSheet` para escolher itens do cardÃ¡pio; `PremiumDialog`/dialog de pagamento com QR Code Pix (`qr_flutter` sobre container branco `12 dp` padding para leitura garantida da cÃ¢mera); `PremiumDialog` de confirmaÃ§Ã£o para cancelar/estornar.

### 2.3 `PedidoFormPage`
- **Nova composiÃ§Ã£o:** `AppShell` com `PremiumSearchField` + lista de itens do cardÃ¡pio ativo com `QuantityStepperField` inline + barra inferior fixa (`BottomActionBar`) mostrando total de itens/valor estimado e botÃ£o `Criar Pedido`.

---

## 3. CardÃ¡pio (`CardapioPage`, `CardapioFormPage`, `CardapioDetailPage`)
- **Nova composiÃ§Ã£o (`CardapioPage` â€” `/cardapio`):**
  - Manter o conceito jÃ¡ validado (busca + `CurvedCategorySelector` / `TodayMenuProductCarousel` + cards horizontais com Ã­cone da categoria quando sem foto), migrando superfÃ­cies para `#181B20`, borda `#2B303A` e seleÃ§Ã£o/CTA em `#FF6B1A`.
  - AÃ§Ãµes secundÃ¡rias ("Copiar Ãºltimo cardÃ¡pio", histÃ³rico recolhido) em `PremiumCard` expansÃ­vel ou `PremiumButton.secondary`.
- **`CardapioFormPage` e `CardapioDetailPage`:** Extrair de `cardapio_page.dart` para arquivos prÃ³prios em `lib/features/cardapio/presentation/pages/` durante a reconstruÃ§Ã£o. Usar `QuantityStepperField` com entrada numÃ©rica direta e validaÃ§Ã£o contra estoque.

---

## 4. Caixa e Encerramento (`CaixaPage`, `EncerrarDiaPage`)

### 4.1 `CaixaPage` (`/caixa`)
- **Nova composiÃ§Ã£o:**
  - `HeroCard` no topo: Status do turno (`Aberto` em `#22C55E` / `Fechado` em `#A0A7B4`), data operacional e **Dinheiro esperado** em `display` (`tabularFigures`).
  - Grid de resumo por meio de pagamento (`Pix`, `CartÃ£o`, `Dinheiro`) + total de despesas do turno.
  - CTA principal: `Abrir Caixa` (se fechado, abre diÃ¡logo com `PremiumTextField` monetÃ¡rio) ou `Encerrar Dia` (se aberto, em `#FF6B1A`).
  - HistÃ³rico recolhido em `ExpansionTile` / card expansÃ­vel com `TimelineItem`.

### 4.2 `EncerrarDiaPage` (`/encerrar-dia`)
- **Nova composiÃ§Ã£o:**
  - Card de bloqueio evidente em `#EF4444` se houver pedidos `em_andamento` (com atalho para `/pedidos`).
  - `HeroCard` de conferÃªncia: `Saldo Inicial` + `Vendas em Dinheiro` = `Dinheiro Esperado`.
  - `PremiumTextField` de **Dinheiro Contado** + indicador em tempo real da **DiferenÃ§a** (`#22C55E` se zero, `#F59E0B`/`#EF4444` se divergente).
  - Resumo de lucro lÃ­quido (jÃ¡ descontando custo congelado e despesas) + botÃ£o `Confirmar Fechamento` com `PremiumDialog` irreversÃ­vel.

---

## 5. Produtos, Categorias, Insumos e Estoque

### 5.1 `ProdutosPage` (`/produtos`), `ProdutoFormPage`, `CategoriasPage` (`/categorias`)
- **Nova composiÃ§Ã£o:** `PremiumSearchField` + `PremiumChip` (Ativos/Inativos, Categoria, `EC`/`M`) + lista de `PremiumCard` exibindo `Categoria â€¢ Nome`, `ProductBadge` (`EC`/`M`), preÃ§o de venda em destaque e custo/margem em linha secundÃ¡ria.
- **FormulÃ¡rios:** `PremiumTextField` com foco automÃ¡tico no primeiro erro; em `ProdutoFormPage`, card de **Custo & Markup** mostrando PreÃ§o Atual vs. PreÃ§o Sugerido com botÃ£o opcional "Aplicar sugerido"; `PremiumDialog` para reativaÃ§Ã£o de duplicata inativa.

### 5.2 `InsumosPage` (`/insumos`) e `ProdutoInsumosPage`
- **Nova composiÃ§Ã£o:** Lista de insumos com unidade-base, Ãºltimo custo e data da compra; `PremiumBottomSheet` para nova compra com prÃ©via de conversÃ£o (`UnidadeConversor`). Em `ProdutoInsumosPage`, abas `EC` e `M` estilizadas em `#FF6B1A` + resumo fixo do custo do lote e preÃ§o sugerido.

### 5.3 `EstoquePage` (`/estoque`), `HistoricoEstoquePage`, `MovimentacaoFormPage`
- **Nova composiÃ§Ã£o:** Chips de status (`Todos`, `Baixo`, `Esgotado`, `Normal`) + `PremiumCard` com `PremiumProgressBar` relativa ao estoque mÃ­nimo e `StatusBadge`. `PremiumBottomSheet` para inspecionar lotes FIFO.

---

## 6. Despesas, RelatÃ³rios, HistÃ³rico e Sistema

- **`DespesasPage` (`/despesas`):** `HeroCard` com total do dia operacional + lista agrupada Fixa/VariÃ¡vel + `PremiumBottomSheet` (`_DespesaFormSheet`) para lanÃ§amento rÃ¡pido.
- **`RelatoriosPage` (`/relatorios`) & `HistoricoPage` (`/historico`):** NavegaÃ§Ã£o por 5 `PremiumChip` (`Resumo`, `TendÃªncias`, `PrevisÃ£o`, `Custos`, `Arquivos`), `ChartCard` com `SparklineWidget`, tabelas/cards de ranking com `tabularFigures` e botÃµes de exportaÃ§Ã£o PDF/Excel.
- **`MaisPage` (`/mais`):** 3 grupos em `PremiumCard` com Ã­cones em containers grafite `#20242B` e chevron discreto.
- **`BackupPage` (`/backup`):** Card de status do Ãºltimo backup + 2 aÃ§Ãµes principais (`Exportar e Compartilhar` em primary laranja, `Restaurar Backup` em secondary/outline) + `PremiumDialog` de confirmaÃ§Ã£o reforÃ§ada.
- **`ConfiguracoesPage` (`/configuracoes`) & `SobrePage` (`/sobre`):** Cards agrupados para Tema (Escuro/Claro/Sistema), Visual ConfortÃ¡vel (switch `#FF6B1A`), Chave Pix (telefone) e Lembrete de Backup; `SobrePage` com `AppLogo` e cards informativos Obsidian & Ember.

