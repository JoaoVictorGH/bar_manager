# Roadmap de Implementação da Reconstrução Visual

> **Princípio:** Reconstrução incremental por ondas, mantendo 100% dos testes e regras de negócio verdes ao fim de cada onda.

---

## Fase 0 — Alinhamento Visual e Desacoplamento (Pré-execução)
1. **Receber e analisar a imagem de referência** (decisão humana pendente) para fechar a paleta exata grafite/preto/laranja, tipografia, bordas e sombras.
2. **Desacoplar acessos diretos a `databaseServiceProvider` na UI:**
   - Mover `pressaoCustosProvider` SQL para `RelatorioRepositoryImpl`.
   - Substituir leitura direta de configurações em `pedido_detail_page.dart` pelo `getConfiguracaoProvider`.
   - Encapsular `BackupService` em provider próprio.
3. **Checkpoint:** `dart analyze` limpo + suíte atual passando.

---

## Fase 1 — Design System e Shell Compartilhado
1. Atualizar `lib/core/design/` (`app_colors.dart`, `app_theme.dart`, `app_typography.dart`, `app_shadows.dart`, `app_radius.dart`), eliminando inconsistências legadas (`gradientPrimary` vermelho, `gradientBackground` antigo, etc.).
2. Reconstruir `AppShell` e `AppBottomDock` (`lib/shared/widgets/app_shell.dart`) mantendo os 5 destinos (`Início`, `Pedidos`, `Cardápio`, `Caixa`, `Mais`), `SafeArea`, e suporte a `bottomPanel`.
3. Reconstruir os componentes em `lib/shared/widgets/components/` preservando assinaturas públicas e contratos de acessibilidade (≥ 48 dp, 320–430 dp, escala 150%).
4. **Portão da Fase 1:** `test/widget/premium_components_test.dart`, `test/widget/premium_text_field_test.dart`, `test/widget/app_smoke_test.dart` passando.

---

## Fase 2 — Fluxos Principais (Core Operacional)
Execução paralela sem conflito de arquivos:
- **Trilha A (Antigravity):** `DashboardPage` → `PedidosPage` + `PedidoFormPage` + `PedidoDetailPage` (extraindo subwidgets para reduzir as 1906 linhas) → `CardapioPage` (alinhando o carrossel e sheets à nova identidade).
- **Trilha B (KiloCode):** `CaixaPage` → `EncerrarDiaPage` → `EstoquePage` → `DespesasPage`.
- **Portão da Fase 2:** `test/integration/*` e `test/robot/homologacao_operacional_robot_test.dart` verdes + `responsive_phone_test.dart` sem overflow.

---

## Fase 3 — Cadastros, Relatórios e Sistema
Execução paralela:
- **Trilha C (Copilot):** `ProdutosPage` / `ProdutoFormPage` / `CategoriasPage` → `InsumosPage` / `ProdutoInsumosPage` → `RelatoriosPage` / `HistoricoPage` → `MaisPage`, `ConfiguracoesPage`, `BackupPage`, `SobrePage`.
- **Portão da Fase 3:** Toda a suíte `test/widget/` atualizada e passando em 320–430 dp com fonte em 150%.

---

## Fase 4 — Homologação Final e Release
1. `dart analyze` (zero issues).
2. `.\tool\testar_app.cmd -Completo` (todos os testes unitários, integração, widget e robô aprovados).
3. `flutter build apk --release` e validação no emulador/dispositivo (LDPlayer / perfil Redmi 1080×2400) via `.\tool\homologar_ldplayer.cmd` e `.\tool\homologar_dados_ldplayer.cmd`.
4. Homologação visual humana tela a tela.
