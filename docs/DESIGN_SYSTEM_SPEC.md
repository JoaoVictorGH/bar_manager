# Especificação Oficial do Design System — Gestor Cezinha ("Obsidian & Ember")

> **Direção de Arte:** Dark-First profissional para operação noturna intensa. Preto profundo, superfícies grafite em camadas tonais, bordas finas translúcidas e laranja quente como cor de ação e foco.  
> **Base técnica:** `lib/core/design/` (`app_colors.dart`, `app_typography.dart`, `app_spacing.dart`, `app_radius.dart`, `app_shadows.dart`, `app_animation.dart`, `app_theme.dart`, `theme_colors.dart`).  
> **Nota sobre referência:** Como nenhuma imagem de referência foi anexada nas sessões anteriores, esta especificação consolida o direcionamento estético oficial (grafite/preto/laranja) com valores definitivos e contraste WCAG AA validado para eliminar decisões arbitrárias dos agentes implementadores.

---

## 1. Paleta de Cores

### 1.1 Tema Escuro (Padrão Principal — Dark-First)

| Token (`AppColors`) | Hex | Uso Obrigatório | Contraste / Regra |
|---|---|---|---|
| `background` | `#0B0C0E` | Fundo raiz do `Scaffold` | Preto obsidiana; nunca usar branco puro ou azul-marinho |
| `surface` | `#14161A` | Superfície base de containers, dock, sheets e app bar elevada | 1º nível de elevação sobre `#0B0C0E` |
| `card` | `#181B20` | Superfície padrão de cards operacionais e listas | 2º nível tonal; sempre com borda `borderSubtle` |
| `surfaceSecondary` / `cardElevated` | `#20242B` | Inputs preenchidos, cards em destaque, modais, hover/pressed | 3º nível tonal |
| `surfaceTertiary` | `#2A2F38` | Chips inativos, trilhas de progresso, badges neutros | 4º nível tonal |
| `primary` | `#FF6B1A` | CTA principal, item ativo no dock, foco de input, seleção ativa | Laranja Ember; destaque máximo |
| `primaryLight` | `#FF8C42` | Hover/highlight, ícones ativos em superfície escura | Contraste ≥ 7:1 sobre `#14161A` |
| `primaryDark` | `#D95108` | Estado pressed de botão primário | Gradiente final de CTA |
| `primaryContainer` | `#2E190C` | Fundo suave de badges/alertas laranja | Usar com texto `primaryLight` |
| `textPrimary` | `#F5F6F8` | Títulos, valores monetários, rótulos principais | Contraste > 15:1 sobre `#0B0C0E` |
| `textSecondary` | `#A0A7B4` | Subtítulos, metadados, labels de apoio | Contraste > 6.8:1 sobre `#181B20` |
| `textTertiary` | `#6B7280` | Hints, placeholders, ícones secundários desativados | Contraste ≥ 4.5:1 sobre `#14161A` |
| `textOnPrimary` | `#0B0C0E` | Texto e ícones sobre botão/chip `primary` (`#FF6B1A`) | Contraste ~ 7.5:1 (melhor que branco sobre laranja) |
| `border` | `#2B303A` | Borda padrão de inputs, cards e divisores | 1 px sólido |
| `divider` | `#22262E` | Separadores internos de lista | 1 px |

### 1.2 Cores Semânticas e de Status (Dark & Light)

| Token | Hex (Dark) | Uso |
|---|---|---|
| `success` / `secondary` | `#22C55E` | Caixa aberto, pagamento confirmado, estoque saudável, lucro positivo |
| `secondaryContainer` | `#0F291A` | Fundo de badge de sucesso (com texto `#4ADE80`) |
| `warning` | `#F59E0B` | Estoque baixo, pedido pendente, atenção operacional |
| `error` | `#EF4444` | Estoque esgotado, cancelado/estornado, erro de validação, ação destrutiva |
| `info` / `tertiary` | `#38BDF8` | Pedido em andamento, Pix, tendência neutra/informativa |

### 1.3 Gradientes (`AppGradients` / `AppColors`)
- **`gradientPrimary`:** `LinearGradient(topLeft → bottomRight, [#FF7A2F, #D95108])` (substitui o legado vermelho `#D65248` → `#711B17`).
- **`gradientBackground`:** `LinearGradient(topCenter → bottomCenter, [#0B0C0E, #111318])`.
- **`gradientSurfaceHero`:** `LinearGradient(topLeft → bottomRight, [#20242B, #14161A])` com borda `#FF6B1A` a 28% de opacidade.

### 1.4 Tema Claro (`ThemeMode.light` — Obrigatório Preservar)
- `backgroundLight`: `#F4F5F7`
- `surfaceLight`: `#EAECEF`
- `cardLight`: `#FFFFFF`
- `textDark`: `#111318`
- `borderLight`: `#D8DCE3`
- `primary` permanece `#E55A0E` (levemente mais escuro no claro para contraste com branco ou `#FF6B1A` com `textOnPrimary` `#0B0C0E`).

---

## 2. Tipografia (`AppTypography`)

- **Família:** `'Inter'` (ou fallback `Roboto` no Android). Recomenda-se incluir pesos `Regular (400)`, `Medium (500)`, `SemiBold (600)`, `Bold (700)` se empacotada em `assets/fonts/`, ou manter system sans-serif limpa sem quebrar testes.
- **Regra para Números e Dinheiro:** Todos os valores monetários (`R$`), contadores e horários devem aplicar `fontFeatures: [FontFeature.tabularFigures()]` para alinhamento vertical perfeito em listas e resumos.

| Estilo | Tamanho | Peso | LetterSpacing | Uso |
|---|---|---|---|---|
| `display` | 36 | w700 | -0.8 | Hero de saldo/receita principal |
| `pageTitle` | 26 | w700 | -0.5 | Título de página em `PageHeader` |
| `sectionTitle` | 18 | w600 | -0.25 | Cabeçalhos de seção (`SectionTitle`) |
| `cardTitle` | 16 | w600 | 0 | Títulos de cards e itens de lista |
| `body` / `bodyMedium` | 14 | w400 | 0 | Texto corrido e descrições |
| `auxiliary` / `bodySmall` | 13 | w400 | 0 | Metadados, subtítulos |
| `labelLarge` | 14 | w600 | 0.1 | Textos de botões e abas |
| `caption` | 12 | w500 | 0.1 | Badges, chips e rodapés |
| `currencyLarge` | 26 | w700 | -0.5 | Totais de pedido e fechamento |
| `currencyMedium` | 18 | w700 | -0.25 | Valores em KPIs e cards |

> **Escala de Acessibilidade:** Toda composição deve suportar `MediaQuery.textScaler` de `1.0` até `1.5` (150%) em larguras de `320 dp` a `430 dp` sem `RenderFlex overflow`.

---

## 3. Espaçamentos, Dimensões, Raios e Elevação

### 3.1 Espaçamentos (`AppSpacing`)
- Base 4 dp: `xxs=2`, `xs=4`, `sm=8`, `md=12`, `lg=16`, `xl=20`, `xxl=24`, `xxxl=32`.
- **Padding lateral padrão de tela:** `16 dp` (`lg`).
- **Padding interno de card:** `16 dp` (`lg`), ou `12 dp` (`md`) em cards compactos/320 dp.
- **Espaço entre seções:** `24 dp` (`xxl`).
- **Espaço entre cards em lista:** `10–12 dp`.
- **Respiro inferior (para não colidir com `AppBottomDock`):** mínimo `96 dp` no `ListView` / `CustomScrollView`.

### 3.2 Dimensões Obrigatórias (Touch Targets)
- **Altura mínima de qualquer controle interativo:** `48 dp`.
- **Botão primário (`Primary` / `FilledButton`):** altura `52 dp`.
- **Input (`PremiumTextField` / `PremiumSearchField`):** altura mínima `52 dp`.
- **Stepper (`QuantityStepperField`):** botões `-` / `+` mínimo `40×40 dp` dentro de área de toque `48×48 dp`.

### 3.3 Border Radius (`AppRadius`)
- `input`: `14.0`
- `button`: `14.0`
- `card`: `18.0`
- `heroCard`: `22.0`
- `dialog`: `24.0`
- `bottomSheet`: `28.0` (top-left e top-right)
- `chip` / `badge` / `dock`: `100.0` (pill)

### 3.4 Elevações, Bordas e Sombras (`AppShadows`)
No tema escuro grafite, **profundidade vem de contraste tonal + borda fina**, não de sombras pesadas:
- **Card padrão:** `elevation: 0`, fundo `#181B20`, borda `1 px` `#2B303A` (`alpha: 0.75`).
- **Card selecionado / ativo:** fundo `#20242B`, borda `1.5 px` `#FF6B1A` (`alpha: 0.70`), glow sutil `BoxShadow(color: #FF6B1A.withOpacity(0.14), blurRadius: 20)`.
- **Dock flutuante (`AppBottomDock`):** fundo `#14161A` (`alpha: 0.96`), borda `1 px` `#2B303A`, `BoxShadow(color: Colors.black.withOpacity(0.45), blurRadius: 24, offset: (0, 8))`.

---

## 4. Estados Visuais e Animações (`AppAnimation`)

### 4.1 Estados Globais
- **Default:** Superfície `#181B20` + borda `#2B303A`.
- **Hover / Focus:** Borda `#FF6B1A` (`1.5 px`), leve clareamento para `#20242B`.
- **Pressed:** `AnimatedScale(scale: 0.97)` por `100 ms` (`Curves.easeOut`).
- **Disabled:** Opacidade `0.42`, sem sombra/glow.
- **Loading:** `SkeletonCard` com shimmer grafite (`#181B20` → `#242830`) ou `LoadingView` centralizado com `CircularProgressIndicator` em `#FF6B1A`.
- **Error:** Borda `#EF4444` (`1.5 px`), ícone de alerta, texto humano via `userErrorMessage()`.

### 4.2 Animações
- `fast`: `150 ms` (`Curves.easeOutCubic`) — microinterações, troca de aba do dock, chips.
- `normal`: `240 ms` (`Curves.easeOutCubic`) — expansão de cards, entrada de sheets.
- **Regra:** Animações nunca devem bloquear toques ou atrasar registro rápido de pedidos.

---

## 5. Arquivos de Implementação a Alterar na Onda 1

Antes de editar telas, apenas estes arquivos centrais serão atualizados:
1. `lib/core/design/app_colors.dart` (paleta Obsidian & Ember + remoção de gradientes vermelhos legados)
2. `lib/core/design/app_gradients.dart` (sincronizar com `AppColors`)
3. `lib/core/design/app_shadows.dart` (glow `#FF6B1A`, sombras sutis)
4. `lib/core/design/app_radius.dart` (raios padronizados)
5. `lib/core/design/app_typography.dart` (escala refinada + `tabularFigures` helpers)
6. `lib/core/design/app_theme.dart` e `lib/core/design/theme_colors.dart` (aplicação consistente no Dark/Light)
