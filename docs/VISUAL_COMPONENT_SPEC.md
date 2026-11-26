# Especificação de Componentes Visuais Globais

> **Objetivo:** Definir contratos exatos, propriedades, estados e regras de uso para que **Antigravity**, **KiloCode** e **Copilot** construam telas 100% consistentes sem decisões visuais arbitrárias.

---

## 1. Estrutura e Navegação

### 1.1 `AppShell` (`lib/shared/widgets/app_shell.dart`)
- **Responsabilidade:** Envolver todas as telas com `Scaffold`, `SafeArea`, `SystemUiOverlayStyle`, `AppBar` padronizada e suporte ao `AppBottomDock` + `bottomPanel`.
- **Propriedades mantidas (compatibilidade 100%):** `title`, `body`, `actions`, `floatingActionButton`, `showAppBar`, `bottomNavigationBar`, `bottomPanel`, `automaticallyImplyLeading`, `appBar`, `moduleColor`, `leading`, `titleWidget`, `enableZoom`.
- **Comportamento Visual Novo:**
  - `Scaffold.backgroundColor`: `AppColors.background` (`#0B0C0E` no dark) / `AppColors.backgroundLight` no light.
  - `AppBar`: fundo transparente sobre `#0B0C0E` (ou `#14161A` ao rolar), título `AppTypography.pageTitle` (ou `titleLarge` em subpáginas), sem elevação dura.
  - `systemNavigationBarColor`: `#14161A` (dark) / `#FFFFFF` (light).

### 1.2 `AppBottomDock` (`lib/shared/widgets/app_shell.dart`)
- **Destinos fixos (5):** `Início` (`/`), `Pedidos` (`/pedidos`), `Cardápio` (`/cardapio`), `Caixa` (`/caixa`), `Mais` (`/mais`).
- **Visual:** Cápsula flutuante (`BorderRadius.circular(32)`), `maxWidth: 396`, margem `fromLTRB(12, 0, 12, 10)`, fundo `#14161A` (`96%`), borda `1 px` `#2B303A`.
- **Item ativo:** Pill/círculo `#FF6B1A` com ícone `#0B0C0E` (alto contraste); itens inativos em `#A0A7B4`.
- **Invariante:** Nunca causar overflow em `320 dp` nem bloquear o último item de listas (listas devem ter padding inferior ≥ `96 dp`).

---

## 2. Botões (Consolidação)

> **Regra de Migração:** Novos usos devem preferir `PremiumButton` (ou `FilledButton`/`OutlinedButton` estilizados pelo `AppTheme`). Os legados `PrimaryButton`, `SecondaryButton` e `DangerButton` (`lib/shared/widgets/*.dart`) devem delegar internamente para os mesmos tokens visuais sem quebrar suas assinaturas.

### 2.1 `PremiumButton` (`lib/shared/widgets/components/premium_button.dart`)
- **Variantes:**
  - `primary`: Fundo `#FF6B1A` (ou `gradientPrimary`), texto/ícone `#0B0C0E`, altura `52 dp`, raio `14 dp`.
  - `secondary`: Fundo `#20242B`, borda `#2B303A`, texto `#F5F6F8`, altura `52 dp`.
  - `outline`: Fundo transparente, borda `#FF6B1A` (55%), texto `#FF8C42`.
  - `danger`: Fundo `#EF4444` (ou `#2E1416` com borda `#EF4444` em ações secundárias destrutivas), texto claro.
  - `ghost`: Fundo transparente, texto `#A0A7B4`.
- **Estados:** `isLoading` (exibe `CircularProgressIndicator` de `18 dp` mantendo largura), `disabled` (opacidade `0.42`), feedback tátil `scale(0.97)`.

### 2.2 `PremiumFAB` (`lib/shared/widgets/components/premium_fab.dart`)
- Fundo `#FF6B1A`, ícone/texto `#0B0C0E`, raio `16 dp`, glow laranja discreto.

---

## 3. Cards e Containers

### 3.1 `PremiumCard` (`lib/shared/widgets/components/premium_card.dart`)
- **Visual:** Fundo `#181B20`, borda `1 px` `#2B303A`, raio `18 dp`, padding padrão `16 dp`.
- **Propriedade `isSelected` / `highlightColor`:** Quando ativo/selecionado, borda `1.5 px` `#FF6B1A` e fundo `#20242B`.
- **Interação:** Se `onTap != null`, `InkWell` recortado no raio `18 dp` + `minHeight >= 48 dp`.

### 3.2 `HeroCard` & `HeroHeader` (`hero_card.dart`, `hero_header.dart`)
- **Uso:** Topo do `CaixaPage`, `EncerrarDiaPage`, `RelatoriosPage` e `DashboardPage`.
- **Visual:** Gradiente `gradientSurfaceHero` (`#20242B → #14161A`), borda laranja sutil (`#FF6B1A` a 28%), raio `22 dp`, barra de destaque lateral ou superior de `3 px` em `#FF6B1A`, valores com `tabularFigures`.

### 3.3 `MetricCard` (`metric_card.dart`) & `SparklineWidget` (`sparkline_widget.dart`)
- **Uso:** Grid 2×2 do `DashboardPage` e resumos financeiros.
- **Estrutura:** Ícone em container `36×36 dp` (fundo colorido a 14%), rótulo em `caption` (`#A0A7B4`), valor principal em `currencyMedium`/`statSmall` (`#F5F6F8`, `tabularFigures`), `SparklineWidget` opcional e badge de variação.
- **Regra 320 dp:** Em telas estreitas, nunca usar texto fixo grande que quebre linha de moeda (`FittedBox(fit: BoxFit.scaleDown)` nos valores numéricos).

---

## 4. Inputs e Seletores

### 4.1 `PremiumTextField` (`premium_text_field.dart`)
- **Visual:** `filled: true`, `fillColor: #20242B`, borda `1 px` `#2B303A`, foco `1.5 px` `#FF6B1A`, erro `1.5 px` `#EF4444`, raio `14 dp`.
- **Regras Obrigatórias:**
  - Suportar `FocusNode` externo (para foco automático no primeiro campo inválido).
  - Campos monetários novos iniciam vazios com `hintText: '0,00'` e selecionam tudo ao focar em edição.
  - Rótulo obrigatório com marcador visual (`*`) quando `isRequired: true`.

### 4.2 `PremiumSearchField` (`premium_search_field.dart`)
- **Visual:** Pill ou raio `14 dp`, fundo `#181B20`, ícone `Icons.search_rounded` em `#A0A7B4`, botão limpar (`Icons.close_rounded`) quando não vazio.

### 4.3 `QuantityStepperField` (`quantity_stepper_field.dart`)
- **Visual:** Container `#20242B`, borda `#2B303A`, botões circulares/arredondados `-` e `+` (mín. `44×44 dp`, área `48 dp`), valor central editável diretamente por teclado numérico. Botão `+` em `#FF6B1A` quando ativo/disponível.

### 4.4 `PremiumChip` (`premium_chip.dart`) & `StatusBadge` (`status_badge.dart`)
- **`PremiumChip`:** Selecionado = fundo `#FF6B1A` a 18% + borda `#FF6B1A` + texto `#FF8C42`; não selecionado = fundo `#181B20` + borda `#2B303A` + texto `#A0A7B4`.
- **`StatusBadge`:** Mapeia `PedidoStatus`, `CaixaStatus`, estoque (`Normal`, `Baixo`, `Esgotado`) e `EC`/`M` com cores semânticas padronizadas.

---

## 5. Modais, Sheets, Feedback e Estados

### 5.1 `AnimatedSnackBar` (`animated_snack_bar.dart`)
- **Uso exclusivo para:** Sucesso simples (2–3s) e avisos informativos/erros não bloqueantes.
- **Visual:** Flutuante acima do `AppBottomDock`, fundo `#20242B`, borda esquerda/contorno na cor semântica (`#22C55E` / `#EF4444` / `#FF6B1A`), texto `#F5F6F8`.

### 5.2 `PremiumDialog` (`premium_dialog.dart`)
- **Uso exclusivo para:** Confirmações destrutivas, cancelamento, estorno, fechamento de caixa e restauração de backup.
- **Visual:** Fundo `#181B20`, borda `#2B303A`, raio `24 dp`, ícone em destaque no topo, mensagem clara com **impacto concreto** (ex.: unidades devolvidas ao estoque), botão cancelar secundário + botão confirmar (`primary` ou `danger`).

### 5.3 `PremiumBottomSheet` (`premium_bottom_sheet.dart`)
- **Visual:** Fundo `#14161A`, topo arredondado `28 dp`, drag handle `#2B303A` (`40×4 dp`), `SafeArea`, padding `20 dp`.

### 5.4 `EmptyState`, `LoadingView`, `SkeletonCard`
- **`EmptyState`:** Ícone em container circular grafite (`72×72 dp`) com acento laranja sutil, título curto, mensagem humana e CTA opcional em `PremiumButton`.
- **`SkeletonCard`:** Shimmer suave entre `#181B20` e `#22262E`, sem flicker.
