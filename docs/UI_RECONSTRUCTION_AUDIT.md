# Auditoria de ReconstruÃ§Ã£o Visual â€” Gestor Cezinha V1

> **Status:** Auditoria inicial concluÃ­da sem modificaÃ§Ã£o de cÃ³digo.  
> **Base:** CÃ³digo-fonte verificado em `lib/`, `test/`, `pubspec.yaml` e contratos em `docs/`.  
> **Escopo:** Base tÃ©cnica oficial para os agentes **Antigravity (Visual/Arquitetura)**, **KiloCode** e **GitHub Copilot**.

---

## 1. Resumo Executivo

O **Gestor Cezinha V1** (`versÃ£o 1.0.7+8` em `pubspec.yaml`) Ã© um aplicativo Flutter **100% offline e local**, sem backend, sem APIs HTTP e sem autenticaÃ§Ã£o ativa, voltado principalmente para **Android** (alÃ©m de suporte de desenvolvimento em **Windows** via `window_manager`; iOS estÃ¡ listado no contexto do projeto, mas `flutter_launcher_icons` estÃ¡ com `ios: false` e o `main.dart` trata `!Platform.isAndroid` como desktop via `window_manager`).

A aplicaÃ§Ã£o implementa um fluxo operacional completo de produÃ§Ã£o e venda noturna de alimentos:
**Categorias e Produtos â†’ Insumos, Compras e Ficha TÃ©cnica â†’ Estoque (lotes FIFO) â†’ CardÃ¡pio DiÃ¡rio â†’ Pedidos (com reserva/baixa atÃ´mica) â†’ Caixa (com turno atravessando meia-noite) â†’ Despesas, Dashboard, RelatÃ³rios, HistÃ³rico e Backup**.

### Ponto CrÃ­tico Pendente (DecisÃ£o Humana)
- **Imagem de referÃªncia nÃ£o fornecida:** A solicitaÃ§Ã£o menciona a anÃ¡lise da imagem de referÃªncia ("escura, moderna, sofisticada, com grafite, preto e laranja como destaque"), porÃ©m nenhuma imagem foi anexada Ã  sessÃ£o nem existe no repositÃ³rio (`assets/` contÃ©m apenas `assets/images/logo_app.jpeg`). Portanto, os tokens exatos do novo Design System (grafite/preto/laranja) estÃ£o registrados como **hipÃ³teses e pontos pendentes** em `docs/SHARED_COMPONENT_CONTRACTS.md`.

---

## 2. Arquitetura Flutter e OrganizaÃ§Ã£o de DiretÃ³rios

O projeto segue uma arquitetura modular por *features* inspirada em **Clean Architecture pragmÃ¡tica** (`data / domain / presentation`), sem criaÃ§Ã£o de abstraÃ§Ãµes vazias:

```text
lib/
â”œâ”€â”€ main.dart                     # Bootstrap: ErrorWidget, runZonedGuarded, window_manager, Drift DB, tema/visual confortÃ¡vel
â”œâ”€â”€ app.dart                      # GestorCezinhaApp (MaterialApp.router, PopScope, MediaQuery text scaling 1.0â€“1.5x)
â”œâ”€â”€ core/
â”‚   â”œâ”€â”€ config/                   # app_config.dart (ThemeMode, comfortableView), app_router.dart (GoRouter)
â”‚   â”œâ”€â”€ constants/                # app_info.dart, enums.dart (9 enums de domÃ­nio)
â”‚   â”œâ”€â”€ database/                 # app_database.dart (schema 16), tables.dart (21 tabelas), providers e reload scope
â”‚   â”œâ”€â”€ design/                   # Tokens atuais (Conceito B Dark-First) + ResponsiveLayout
â”‚   â”œâ”€â”€ theme/                    # app_animations.dart
â”‚   â””â”€â”€ utils/                    # date_utils.dart, money.dart, pix_payload.dart
â”œâ”€â”€ features/                     # 13 mÃ³dulos funcionais
â”‚   â”œâ”€â”€ backup/                   # data + presentation
â”‚   â”œâ”€â”€ caixa/                    # data + domain + presentation
â”‚   â”œâ”€â”€ cardapio/                 # data + domain + presentation (inclui widgets/)
â”‚   â”œâ”€â”€ configuracoes/            # data + domain + presentation
â”‚   â”œâ”€â”€ dashboard/                # data + domain + presentation
â”‚   â”œâ”€â”€ despesas/                 # data + domain + presentation
â”‚   â”œâ”€â”€ estoque/                  # data + domain + presentation
â”‚   â”œâ”€â”€ insumos/                  # data + domain + presentation
â”‚   â”œâ”€â”€ mais/                     # presentation (hub de navegaÃ§Ã£o)
â”‚   â”œâ”€â”€ pedidos/                  # data + domain + presentation
â”‚   â”œâ”€â”€ produtos/                 # data + domain + presentation
â”‚   â”œâ”€â”€ relatorios/               # data + domain + presentation
â”‚   â””â”€â”€ sobre/                    # presentation
â””â”€â”€ shared/
    â”œâ”€â”€ services/                 # database_service.dart, failure.dart, historico_service.dart, user_error_message.dart
    â”œâ”€â”€ usecases/                 # usecase.dart (contrato base)
    â””â”€â”€ widgets/                  # app_shell.dart, app_dialog.dart, app_logo.dart, botÃµes e components/ (27 arquivos)
```

---

## 3. Gerenciamento de Estado

- **Biblioteca:** `flutter_riverpod: ^2.6.1` (Riverpod 2).
- **PadrÃ£o predominante:**
  - `Provider` para singletons de infraestrutura (`appDatabaseProvider`, `databaseServiceProvider`, `historicoServiceProvider`, repositÃ³rios e use cases).
  - `FutureProvider` / `FutureProvider.family` / `FutureProvider.autoDispose` para consultas reativas (`caixasProvider`, `caixaAbertoProvider`, `cardapioAtivoProvider`, `estoquesProvider`, `getPedidosProvider`, `produtosListProvider`, `categoriasListProvider`, `insumosListProvider`, `despesasHojeProvider`, `pressaoCustosProvider`, `previsaoDemandaProvider`, etc.).
  - `StateNotifierProvider` para configuraÃ§Ãµes globais (`appConfigProvider`) e estado composto do Dashboard (`dashboardControllerProvider`, `DashboardState`).
  - `StatefulWidget` / `ConsumerStatefulWidget` com `setState` para estado local de formulÃ¡rios, filtros de busca, abas e seleÃ§Ãµes temporÃ¡rias.
- **Mecanismo de recarga total:** `AppDatabaseReloadScope` (`lib/core/database/app_database_reload_scope.dart`) incrementa `_generation` no `ProviderScope` apÃ³s restauraÃ§Ã£o de backup, fechando e reabrindo o SQLite com seguranÃ§a.

---

## 4. NavegaÃ§Ã£o e Rotas

- **Biblioteca:** `go_router: ^14.8.1`.
- **Estrutura hÃ­brida verificada no cÃ³digo (`lib/core/config/app_router.dart`):**
  - `StatefulShellRoute` com 5 branches fixas no dock inferior (`AppBottomDock`):
    1. `/` â€” `DashboardPage` (`InÃ­cio`)
    2. `/pedidos` â€” `PedidosPage` (`Pedidos`) + rota filha `/pedidos/:pedidoId` (`PedidoDetailPage`)
    3. `/cardapio` â€” `CardapioPage` (`CardÃ¡pio`)
    4. `/caixa` â€” `CaixaPage` (`Caixa`)
    5. `/mais` â€” `MaisPage` (`Mais`)
  - 11 rotas top-level fora do shell (acessadas via `MaisPage` ou atalhos): `/produtos`, `/categorias`, `/estoque`, `/relatorios`, `/configuracoes`, `/backup`, `/sobre`, `/insumos`, `/despesas`, `/encerrar-dia`, `/historico`.
  - **Total de rotas nomeadas/declaradas no GoRouter:** **17 rotas**.
  - **Subfluxos imperativos (`Navigator.push` / `MaterialPageRoute`):** Diversos formulÃ¡rios e sub-telas (`PedidoFormPage`, `ProdutoFormPage`, `_CategoriaFormPage`, `CardapioFormPage`, `CardapioDetailPage`, `HistoricoEstoquePage`, `MovimentacaoFormPage`, `ProdutoInsumosPage`, `GerarRelatorioFormPage`, `EncerrarDiaPage` a partir do `CaixaPage`) ainda usam `Navigator.of(context).push(...)` em vez de rotas GoRouter.

---

## 5. Banco de Dados, Models/DTOs, AutenticaÃ§Ã£o e IntegraÃ§Ãµes

- **Banco de Dados:** `drift: ^2.25.1` + `sqlite3_flutter_libs: ^0.5.28`, arquivo local `bar_manager_v1.db`.
- **Schema atual:** `schemaVersion = 16`, com **21 tabelas** declaradas em `@DriftDatabase` (`lib/core/database/app_database.dart`):
  - CatÃ¡logo: `categorias`, `produtos`
  - Custos/Insumos: `insumos`, `compras_insumos`, `produto_insumos`
  - CardÃ¡pio: `cardapios`, `itens_cardapio`
  - Pedidos: `pedidos`, `itens_pedido`
  - Estoque: `estoque`, `movimentacoes_estoque`, `lotes_estoque`, `alocacoes_lote_pedido`
  - Caixa: `caixa`, `fechamentos_caixa`
  - AnÃ¡lise: `k_p_is`, `relatorios`, `despesas`
  - Sistema: `configuracoes`, `historico`, `usuarios`
- **Models e DTOs:** A camada de apresentaÃ§Ã£o consome diretamente as classes de linha geradas pelo Drift (`Produto`, `Categoria`, `Pedido`, `ItensPedidoData`, `Cardapio`, `EstoqueData`, `CaixaData`, `Insumo`, `Despesa`, `Relatorio`, etc.), alÃ©m de entidades/DTOs de domÃ­nio especÃ­ficos como `DashboardData`/`DashboardState`/`KpiDiario`, `CaixaResumo`, `PressaoCusto` e `PrevisaoProduto`.
- **AutenticaÃ§Ã£o:** NÃ£o hÃ¡ login, PIN ou controle de sessÃ£o ativo na V1 (a tabela `usuarios` existe no schema apenas como reserva estrutural).
- **APIs externas:** Nenhuma. Aplicativo 100% offline.
- **IntegraÃ§Ãµes locais/dispositivo:**
  - **Pix estÃ¡tico:** `lib/core/utils/pix_payload.dart` + `qr_flutter: ^4.1.0` (gera payload EMV/QR Code com telefone configurado).
  - **Backup (.gcz):** `archive`, `crypto` (SHA-256 checksum), `file_picker`, `share_plus`, `path_provider`.
  - **ExportaÃ§Ã£o de RelatÃ³rios:** `pdf` e `excel` via `RelatorioExportService`.
  - **Desktop:** `window_manager` (janela 412Ã—732 no Windows/Linux).

---

## 6. Tema e Estilos Atuais (Estado HistÃ³rico no CÃ³digo)

> **Nota de Hierarquia:** Esta seÃ§Ã£o registra o **estado atual encontrado no cÃ³digo-fonte** antes da reconstruÃ§Ã£o. A especificaÃ§Ã£o visual alvo oficial estÃ¡ definida em [DESIGN_SYSTEM_SPEC.md](file:///c:/bar_manager/docs/DESIGN_SYSTEM_SPEC.md) (**Obsidian & Ember**).

O projeto jÃ¡ possui uma base de Design System em `lib/core/design/`:
- **Conceito atual:** "Conceito B â€” Dark-First / OperaÃ§Ã£o Noturna ConfortÃ¡vel" (azul-marinho escuro `#101722` + superfÃ­cie `#1C2735` + destaque Ã¢mbar `#F2A93B`).
- **InconsistÃªncias detectadas:**
  - `AppColors.gradientPrimary` ainda usa tons vermelhos legados (`#D65248` â†’ `#711B17`) e `AppColors.gradientBackground` usa `#111111` â†’ `#181818`, divergindo da paleta `#101722`.
  - `AppShadows.hero` e `AppShadows.glow` usam `#FF8A00`, enquanto `AppColors.primary` Ã© `#F2A93B`.
  - `AppTypography.fontFamily` declara `'Inter'`, mas nÃ£o hÃ¡ fontes customizadas declaradas em `pubspec.yaml` (cai na fonte padrÃ£o do sistema).
  - Coexistem botÃµes legados (`PrimaryButton`, `SecondaryButton`, `DangerButton` em `lib/shared/widgets/`) e botÃµes novos (`PremiumButton` em `lib/shared/widgets/components/`), alÃ©m de `AppDialog` vs `PremiumDialog`.

---

## 7. Testes Existentes

- **30 arquivos de teste** em `test/`:
  - `test/unit/` (18 arquivos): repositÃ³rios, cÃ¡lculos monetÃ¡rios (`money_test.dart`), `pix_payload_test.dart`, `previsao_demanda_service_test.dart`, `backup_service_test.dart`, `v1_business_rules_test.dart`, `user_error_message_test.dart`, etc.
  - `test/integration/` (5 arquivos): `caixa_flow_test.dart`, `despesa_flow_test.dart`, `fechar_dia_flow_test.dart`, `insumo_flow_test.dart`, `pedido_flow_test.dart`.
  - `test/widget/` (5 arquivos): `app_smoke_test.dart`, `migrated_pages_test.dart`, `premium_components_test.dart`, `premium_text_field_test.dart`, `responsive_phone_test.dart`.
  - `test/robot/` (2 arquivos): `gerar_banco_homologacao_test.dart`, `homologacao_operacional_robot_test.dart`.

---

## 8. Principais Riscos TÃ©cnicos para a ReconstruÃ§Ã£o

1. **PÃ¡ginas monolÃ­ticas (alto acoplamento UI + lÃ³gica):** `cardapio_page.dart` (1975 linhas), `relatorios_page.dart` (1944 linhas) e `pedido_detail_page.dart` (1906 linhas) concentram mÃºltiplas telas, modais, diÃ¡logos e regras de estado local no mesmo arquivo. Alterar visual sem extrair contratos/subwidgets gera alto risco de conflito entre agentes e regressÃµes.
2. **Acesso direto a `databaseServiceProvider` na camada `presentation/`:**
   - `relatorio_controller.dart` importa `package:drift/drift.dart` e executa SQL bruto (`customSelect`).
   - `pedido_detail_page.dart` (linha 1278) lÃª `databaseServiceProvider.configuracoes.get()` diretamente na UI.
   - `relatorios_page.dart` (linhas 1082, 1110) e `backup_page.dart` passam `databaseServiceProvider` diretamente para serviÃ§os.
3. **Mistura de `GoRouter` e `Navigator.push`:** Subfluxos com `Navigator.push` exigem cuidado para nÃ£o quebrar o `AppBottomDock`, `PopScope` ou retorno de resultados (`pop(true)` / `pop(pedidoId)`).
4. **Acessibilidade e responsividade obrigatÃ³ria:** Qualquer nova UI precisa passar entre **320 dp e 430 dp** e **escala de fonte atÃ© 150%** (`responsive_phone_test.dart`), alÃ©m de respeitar Ã¡reas seguras e `AppBottomDock`.
5. **AusÃªncia da imagem de referÃªncia:** Sem o arquivo visual de referÃªncia, a nova identidade (grafite/preto/laranja) nÃ£o pode ser fechada em valores hexadecimais definitivos sem validaÃ§Ã£o humana.

