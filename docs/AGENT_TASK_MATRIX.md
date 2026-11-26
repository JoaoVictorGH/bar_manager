# Matriz de Distribuição de Trabalho entre Agentes

> **Regra de Ouro:** Nenhum par de agentes pode editar o mesmo arquivo simultaneamente.  
> Toda alteração visual deve preservar os contratos de `docs/FUNCTIONAL_PRESERVATION.md` e passar em `dart analyze` + testes relevantes.

---

## 1. Papéis dos Agentes

| Agente | Foco Principal | Responsabilidade |
|---|---|---|
| **Antigravity (Agente Visual & Arquitetura)** | Design System, Shell, Componentes Compartilhados, Telas Principais (Dashboard, Pedidos, Cardápio) | Definir tokens após imagem de referência, reconstruir `lib/core/design/`, `lib/shared/widgets/`, `DashboardPage`, `CardapioPage` e `PedidoDetailPage`. |
| **KiloCode** | Desacoplamento, Decomposição e Módulos Operacionais | Extrair acoplamentos de `databaseServiceProvider` na UI, decompor páginas grandes e reconstruir `CaixaPage`, `EncerrarDiaPage`, `EstoquePage`, `DespesasPage`. |
| **GitHub Copilot** | Cadastros, Relatórios, Sistema e Testes | Reconstruir `ProdutosPage`/`ProdutoFormPage`, `InsumosPage`/`ProdutoInsumosPage`, `RelatoriosPage`/`HistoricoPage`, `MaisPage`, `BackupPage`, `ConfiguracoesPage`, `SobrePage` + atualizar testes de widget. |
| **Agente de Revisão / QA** | Portão de Qualidade e Regressão | Executar `dart analyze`, `tool/testar_app.cmd -Completo`, validar `responsive_phone_test.dart` (320–430 dp, fonte 150%) e auditar conformidade com `REGRAS_DE_NEGOCIO.md`. |

---

## 2. Arquivos Compartilhados (Controle Estrito de Posse por Onda)

| Arquivo / Pasta | Dono Exclusivo | Regra para Outros Agentes |
|---|---|---|
| `lib/core/design/*` | Antigravity (Onda 1) | Somente leitura após Onda 1 |
| `lib/shared/widgets/*` | Antigravity (Onda 1) | Somente leitura após Onda 1 |
| `lib/core/config/app_router.dart` | Antigravity (Onda 1/2) | Não alterar sem coordenação |
| `lib/features/*/data/*` e `domain/*` | **Intocáveis** na reconstrução visual | Alterar apenas se houver extração aprovada de acoplamento (KiloCode na Onda 0/1) |
| `lib/core/database/*` | **Bloqueado** | Proibido alterar schema ou `app_database.g.dart` |

---

## 3. Matriz de Tarefas e Arquivos Exclusivos (Execução Paralela)

### Onda 0 — Desacoplamento Seguro (Pré-requisito opcional / rápido)
| Tarefa | Agente | Arquivos Exclusivos | Dependências |
|---|---|---|---|
| T0.1 — Mover SQL de `pressaoCustosProvider` para `RelatorioRepository` e expor serviços via providers | KiloCode | `lib/features/relatorios/domain/repositories/relatorio_repository.dart`, `lib/features/relatorios/data/repositories/relatorio_repository_impl.dart`, `lib/features/relatorios/presentation/controllers/relatorio_controller.dart` | Nenhuma |
| T0.2 — Expor `backupServiceProvider` e remover `databaseServiceProvider` de `pedido_detail_page.dart` | KiloCode | `lib/features/backup/presentation/pages/backup_page.dart`, `lib/features/pedidos/presentation/pages/pedido_detail_page.dart` (apenas linha 1278) | Nenhuma |

### Onda 1 — Design System & Componentes Compartilhados (Bloqueante para UI)
| Tarefa | Agente | Arquivos Exclusivos | Dependências |
|---|---|---|---|
| T1.1 — Tokens Grafite/Preto/Laranja (`AppColors`, `AppTheme`, `AppTypography`, `AppShadows`, `AppRadius`) | Antigravity | `lib/core/design/*`, `lib/core/theme/*` | Imagem de referência validada |
| T1.2 — `AppShell`, `AppBottomDock` e Componentes (`lib/shared/widgets/*`) | Antigravity | `lib/shared/widgets/*.dart`, `lib/shared/widgets/components/*.dart` | T1.1 |

### Onda 2 — Módulos em Paralelo (Sem Conflito de Arquivos)
| Tarefa | Agente | Arquivos Exclusivos | Dependências |
|---|---|---|---|
| T2.1 — Dashboard (`DashboardPage` + modais) | Antigravity | `lib/features/dashboard/presentation/pages/dashboard_page.dart` | T1.2 |
| T2.2 — Pedidos (`PedidosPage`, `PedidoDetailPage`, `PedidoFormPage`) | Antigravity | `lib/features/pedidos/presentation/pages/*` | T1.2 |
| T2.3 — Cardápio (`CardapioPage`, `TodayMenuProductCarousel`) | Antigravity | `lib/features/cardapio/presentation/pages/*`, `lib/features/cardapio/presentation/widgets/*` | T1.2 |
| T2.4 — Caixa e Encerramento (`CaixaPage`, `EncerrarDiaPage`) | KiloCode | `lib/features/caixa/presentation/pages/*` | T1.2 |
| T2.5 — Estoque e Despesas (`EstoquePage`, `DespesasPage`) | KiloCode | `lib/features/estoque/presentation/pages/*`, `lib/features/despesas/presentation/pages/*` | T1.2 |
| T2.6 — Produtos, Categorias e Insumos | Copilot | `lib/features/produtos/presentation/pages/*`, `lib/features/insumos/presentation/pages/*` | T1.2 |
| T2.7 — Relatórios, Histórico e Sistema (`Mais`, `Backup`, `Config`, `Sobre`) | Copilot | `lib/features/relatorios/presentation/pages/*`, `lib/features/mais/*`, `lib/features/backup/presentation/*`, `lib/features/configuracoes/presentation/*`, `lib/features/sobre/*` | T1.2, T0.1 |

### Onda 3 — Revisão, Testes e Homologação
| Tarefa | Agente | Arquivos Exclusivos | Dependências |
|---|---|---|---|
| T3.1 — Atualizar/expandir testes de widget e responsividade (320–430 dp, 150% fonte) | Copilot + Revisão | `test/widget/*` | Onda 2 |
| T3.2 — Portão final (`dart analyze`, `testar_app.cmd -Completo`, build APK, LDPlayer) | Revisão / QA | Nenhum (execução e relatório) | T3.1 |
