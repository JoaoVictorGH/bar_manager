# Critérios Objetivos de Aceitação Visual (QA & Revisão)

> **Regra de Ouro:** Uma tela **não** está aprovada apenas porque compila ou porque seus testes unitários passam. Ela deve cumprir todos os critérios objetivos abaixo antes do merge.

---

## 1. Checklist de Aprovação por Tela (Comparação Visual / Screenshots)

### 1.1 Identidade Obsidian & Ember
- [ ] Fundo do `Scaffold` usa `#0B0C0E` (dark) ou `#F4F5F7` (light) — **zero** fundos azul-marinho (`#101722`) ou vermelho legado (`#D65248`).
- [ ] Superfícies de cards usam `#181B20` (ou `#20242B` elevado) com borda `1 px` `#2B303A` visível e uniforme.
- [ ] Cor primária de ação/destaque é `#FF6B1A` (laranja), com texto `#0B0C0E` sobre botões sólidos laranja.
- [ ] Sem cores hardcoded fora de `AppColors` / `ThemeColors` (exceto cores semânticas de módulo definidas em `AppColors`).

### 1.2 Tipografia e Alinhamento
- [ ] Hierarquia clara: `pageTitle` > `sectionTitle` > `cardTitle` > `body` > `caption`.
- [ ] Todos os valores monetários (`R$ ...`) e contadores numéricos usam `tabularFigures` e nunca quebram no meio do número em `320 dp`.
- [ ] Nenhum texto truncado de forma ilegível em títulos principais ou valores financeiros.

### 1.3 Espaçamento, Alvos e Responsividade
- [ ] Margem lateral padrão `16 dp` e respiro inferior ≥ `96 dp` nas telas com `AppBottomDock` (último item da lista 100% visível e clicável ao rolar até o fim).
- [ ] Todos os botões, chips clicáveis, tiles e steppers possuem área de toque ≥ `48×48 dp`.
- [ ] Zero `RenderFlex overflow` ou clipping em **320 dp, 360 dp, 393 dp e 430 dp** (retrato) e com **escala de fonte em 150%**.
- [ ] Paisagem utilizável sem elementos inacessíveis.

### 1.4 Estados e Feedback
- [ ] Estados de **Loading** (`SkeletonCard` / `LoadingView`), **Vazio** (`EmptyState`), **Erro** (mensagem humana via `userErrorMessage()`, sem `null`/SQL/stack trace) e **Populado** verificados.
- [ ] Sucessos simples usam `AnimatedSnackBar` (2–3s); ações destrutivas/financeiras usam `PremiumDialog` com impacto concreto.
- [ ] QR Code Pix (`PedidoDetailPage`) possui fundo branco com padding mínimo de `12 dp` ao redor do QR para garantir leitura por câmera.

---

## 2. Portão Automatizado Obrigatório

1. `dart analyze` → **0 errors, 0 warnings, 0 infos novos**.
2. `.\tool\testar_app.cmd -Completo` → **100% dos testes aprovados** (incluindo `responsive_phone_test.dart`, `premium_components_test.dart`, `migrated_pages_test.dart` e `homologacao_operacional_robot_test.dart`).
3. `flutter build apk --release` → build sem falhas.
4. Inspeção visual em emulador/dispositivo (LDPlayer / perfil Redmi `1080×2400`) com massa populada (`.\tool\popular_ldplayer.cmd`).
