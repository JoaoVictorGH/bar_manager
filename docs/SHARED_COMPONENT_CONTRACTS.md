# Contratos de Componentes Compartilhados

> **Fonte Oficial de Identidade Visual:** Este documento consome integralmente os tokens definidos em [DESIGN_SYSTEM_SPEC.md](file:///c:/bar_manager/docs/DESIGN_SYSTEM_SPEC.md) (**Obsidian & Ember**). Em caso de divergÃªncia de cores, raios, tipografia ou sombras, prevalece `DESIGN_SYSTEM_SPEC.md`.

---

## 1. Resumo de Consumo do Design System

- **Paleta Alvo (`DESIGN_SYSTEM_SPEC.md`):** Fundo `#0B0C0E`, superfÃ­cies `#14161A` / `#181B20` / `#20242B`, borda `#2B303A`, destaque primÃ¡rio `#FF6B1A` (`textOnPrimary: #0B0C0E`).
- **Raios e EspaÃ§amentos:** `input: 14.0`, `button: 14.0`, `card: 18.0`, `dialog: 24.0`, `bottomSheet: 28.0`, `dock: 32.0` (cÃ¡psula flutuante), grade `4 dp`, touch targets â‰¥ `48 dp`.
- **Estado no CÃ³digo Atual:** Os arquivos em `lib/core/design/` ainda refletem o tema anterior (`#101722` / `#F2A93B`) e serÃ£o migrados na **Onda 1**.

---

## 2. Contratos dos Componentes Compartilhados

Todos os componentes abaixo residem em `lib/shared/widgets/` e `lib/shared/widgets/components/` e **nÃ£o devem quebrar assinaturas pÃºblicas** sem atualizar todos os consumidores listados.

### 2.1 Estrutura e NavegaÃ§Ã£o
- **`AppShell`** (`lib/shared/widgets/app_shell.dart`):
  - Contrato: `title`, `body`, `actions?`, `floatingActionButton?`, `showAppBar`, `bottomNavigationBar?`, `bottomPanel?`, `automaticallyImplyLeading`, `appBar?`, `moduleColor?`, `leading?`, `titleWidget?`, `enableZoom`.
  - Invariante: aplica `SafeArea(top: false)`, respeita `AppNavigationShellScope.isHosted(context)` para nÃ£o duplicar `AppBottomDock`, e empilha `bottomPanel` acima do dock quando necessÃ¡rio (ex.: `PedidoDetailPage`).
- **`AppBottomDock`** (`lib/shared/widgets/app_shell.dart`):
  - Contrato: `selectedIndex` (0..4), `onSelected(int)`.
  - Invariante: 5 destinos fixos (`InÃ­cio`, `Pedidos`, `CardÃ¡pio`, `Caixa`, `Mais`), altura compacta, feedback recortado em `ClipRRect`, sem overflow em 320 dp.

### 2.2 Cards, Headers e MÃ©tricas
- `PremiumCard`, `GlassCard`, `HeroCard`, `HeroHeader` (`HeroStat`), `MetricCard`, `ChartCard`, `QuickActionCard`, `ProgressIndicatorCard`, `PageHeader`, `SectionTitle`, `SparklineWidget`, `TimelineItem`.
- Invariante: devem adaptar-se a `Theme.of(context).brightness` (dark-first e light mode preservado) via `ThemeColors` / `AppColors`, sem cores hardcoded que quebrem contraste.

### 2.3 BotÃµes, Inputs e Controles
- **Consolidar duplicaÃ§Ã£o:** Hoje coexistem `PrimaryButton`, `SecondaryButton`, `DangerButton` (`lib/shared/widgets/`) e `PremiumButton` (`lib/shared/widgets/components/`). Manter as assinaturas pÃºblicas ou delegar internamente para o mesmo token/estilo.
- **`PremiumTextField`**, **`PremiumSearchField`**, **`QuantityStepperField`**:
  - Invariante de formulÃ¡rio: `FocusNode`, `validator`, rolagem/foco no primeiro erro, alvos de toque â‰¥ 48Ã—48 dp, seleÃ§Ã£o rÃ¡pida em campos monetÃ¡rios, suporte a entrada numÃ©rica direta no stepper.
- **`PremiumChip`**, **`StatusBadge`**, **`ProductBadge`**, **`PremiumProgressBar`**, **`PremiumFAB`**, **`BottomActionBar`**.
- **`CurvedCategorySelector`** e **`CategoryArcCarousel`**: usados no fluxo visual do `CardapioPage` (`TodayMenuProductCarousel`).

### 2.4 Feedback, Estados e Modais
- **`AnimatedSnackBar`**: avisos temporÃ¡rios (2â€“3s) para sucesso simples e erros amigÃ¡veis.
- **`PremiumDialog`** e **`AppDialog`** (`ConfirmationDialog`, `SuccessDialog`, `ErrorDialog`): modais para aÃ§Ãµes destrutivas/financeiras. Regra: novos fluxos devem usar `AnimatedSnackBar` para sucesso simples e `PremiumDialog` para risco.
- **`PremiumBottomSheet`**: folhas modais com drag handle e `SafeArea`.
- **`EmptyState`**, **`LoadingView`**, **`SkeletonCard`**: estados padronizados de vazio, erro (com `onAction`) e carregamento.

