# Arquitetura do sistema

Atualizado a partir do cÃ³digo em 9 de agosto de 2026.

## 1. Tecnologias

| Responsabilidade | Tecnologia |
|---|---|
| Interface multiplataforma | Flutter / Material |
| Linguagem | Dart 3.7 |
| Estado e injeÃ§Ã£o | Riverpod 2 |
| NavegaÃ§Ã£o | GoRouter 14 |
| PersistÃªncia | Drift 2 + SQLite |
| SQLite empacotado | sqlite3_flutter_libs |
| Datas e moeda na UI | intl |
| Backup | archive + crypto + file_picker + share_plus |
| RelatÃ³rios | pdf + excel |
| Pix visual | qr_flutter |
| Desktop | window_manager |
| Testes | flutter_test + NativeDatabase.memory |

O aplicativo nÃ£o possui backend. Toda regra, arquivo e dado operacional fica
localmente no dispositivo.

## 2. OrganizaÃ§Ã£o

```text
lib/
â”œâ”€â”€ core/
â”‚   â”œâ”€â”€ config/       rotas e configuraÃ§Ã£o global
â”‚   â”œâ”€â”€ constants/    enums
â”‚   â”œâ”€â”€ database/     tabelas, conexÃ£o, migrations e providers
â”‚   â”œâ”€â”€ design/       cores, tipografia, espaÃ§amento e responsividade
â”‚   â””â”€â”€ utils/        datas, moeda e utilitÃ¡rios puros
â”œâ”€â”€ features/
â”‚   â”œâ”€â”€ backup/
â”‚   â”œâ”€â”€ caixa/
â”‚   â”œâ”€â”€ cardapio/
â”‚   â”œâ”€â”€ configuracoes/
â”‚   â”œâ”€â”€ dashboard/
â”‚   â”œâ”€â”€ despesas/
â”‚   â”œâ”€â”€ estoque/
â”‚   â”œâ”€â”€ insumos/
â”‚   â”œâ”€â”€ mais/
â”‚   â”œâ”€â”€ pedidos/
â”‚   â”œâ”€â”€ produtos/
â”‚   â”œâ”€â”€ relatorios/
â”‚   â””â”€â”€ sobre/
â”œâ”€â”€ shared/
â”‚   â”œâ”€â”€ services/     banco, falhas, histÃ³rico e serviÃ§os comuns
â”‚   â”œâ”€â”€ usecases/     contratos comuns
â”‚   â””â”€â”€ widgets/      shell e componentes reutilizÃ¡veis
â””â”€â”€ main.dart
```

As features seguem parcialmente Data/Domain/Presentation:

```text
presentation/page ou controller
        â†“ Riverpod
domain/repository ou use case
        â†“
data/repository_impl
        â†“
DatabaseService / Drift / SQLite
```

Nem todo mÃ³dulo possui todas as camadas. Refatorar deve ser incremental; nÃ£o Ã©
necessÃ¡rio criar abstraÃ§Ãµes vazias apenas por simetria.

## 3. InicializaÃ§Ã£o e banco

- Arquivo: `bar_manager_v1.db`.
- Schema atual: 16.
- Android, Windows e Linux usam arquivo no diretÃ³rio de documentos da aplicaÃ§Ã£o.
- Outras plataformas usam banco em memÃ³ria.
- `AppDatabase.create()` abre e migra o banco antes de montar as telas.
- `PRAGMA foreign_keys = ON` Ã© aplicado em `beforeOpen`.
- Banco novo recebe configuraÃ§Ãµes de nome, lembrete de backup e tema.
- Arquivo gerado `app_database.g.dart` vem do build_runner.

### Tabelas: 22

| Grupo | Tabelas |
|---|---|
| CatÃ¡logo | `categorias`, `produtos` |
| Custos | `insumos`, `compras_insumos`, `produto_insumos` |
| CardÃ¡pio | `cardapios`, `itens_cardapio` |
| Pedidos | `pedidos`, `itens_pedido` |
| Estoque | `estoque`, `movimentacoes_estoque`, `lotes_estoque`, `alocacoes_lote_pedido` |
| Caixa | `caixa`, `fechamentos_caixa` |
| AnÃ¡lise | `k_p_is`, `relatorios`, `despesas` |
| Sistema | `configuracoes`, `historico`, `usuarios` |

`usuarios` existe no schema, mas login e PIN estÃ£o fora do escopo atual.

### Unicidade e Ã­ndices importantes

- categoria: nome Ãºnico;
- estoque: um saldo por produto;
- cardÃ¡pio: uma linha por data;
- item de cardÃ¡pio: um produto por cardÃ¡pio;
- ficha: um insumo por produto;
- consultas indexadas por pedido, produto, data operacional, caixa, status e
  disponibilidade de lote.

### Snapshots e auditoria

`itens_pedido` congela nome, categoria, EC/M, custo e markup. A tabela
`alocacoes_lote_pedido` congela o custo FIFO e mantÃ©m a trilha de devoluÃ§Ã£o,
mesmo quando a linha visual do pedido Ã© removida. `fechamentos_caixa`, `k_p_is`
e `relatorios` congelam resultados do encerramento.

## 4. RepositÃ³rios principais

| DomÃ­nio | ImplementaÃ§Ã£o | Responsabilidade central |
|---|---|---|
| Categoria | `CategoriaRepositoryImpl` | cadastro, duplicidade, estado e exclusÃ£o segura |
| Produto | `ProdutoRepositoryImpl` | catÃ¡logo, custo/markup e estado |
| Insumo | `InsumoRepositoryImpl` | cadastro e unidade-base |
| Compra | `CompraInsumoRepositoryImpl` | conversÃ£o, Ãºltima compra e recÃ¡lculo |
| Ficha | `ProdutoInsumoRepositoryImpl` | vÃ­nculos e custo por rendimento |
| Estoque | `EstoqueRepositoryImpl` | saldo, lotes FIFO, movimentos e devoluÃ§Ãµes |
| CardÃ¡pio | `CardapioRepositoryImpl` | unicidade diÃ¡ria, itens, cÃ³pia e arquivo |
| Pedido | `PedidoRepositoryImpl` | estado, snapshots, pagamento e estoque atÃ´mico |
| Caixa | `CaixaRepositoryImpl` | sessÃ£o, resumo e fechamento transacional |
| Dashboard | `DashboardRepositoryImpl` | consultas operacionais e histÃ³ricos |
| Despesa | `DespesaRepositoryImpl` | despesas por dia operacional/perÃ­odo |
| RelatÃ³rio | `RelatorioRepositoryImpl` | consultas e relatÃ³rios por perÃ­odo |

Regras financeiras e de estoque pertencem aos repositÃ³rios/serviÃ§os, nÃ£o a
widgets. A UI pode validar cedo para conforto, mas o domÃ­nio valida novamente.

## 5. Estado com Riverpod

Controllers em `presentation/controllers` expÃµem os repositÃ³rios e
`FutureProvider`s. OperaÃ§Ãµes relacionadas devem invalidar de forma coordenada:

- produto/categoria;
- estoque/lotes/movimentaÃ§Ãµes;
- cardÃ¡pio/itens;
- pedido/itens/lista;
- caixa/resumo;
- Dashboard/relatÃ³rios.

AtualizaÃ§Ã£o visual incompleta geralmente Ã© falha de invalidaÃ§Ã£o, nÃ£o de
persistÃªncia. Antes de adicionar `setState`, confirme quais providers ficaram
obsoletos.

## 6. Rotas: 17

| Caminho | Tela |
|---|---|
| `/` | Dashboard |
| `/pedidos` | Pedidos |
| `/pedidos/:pedidoId` | Detalhe do pedido |
| `/cardapio` | CardÃ¡pio |
| `/produtos` | Produtos |
| `/categorias` | Categorias |
| `/estoque` | Estoque |
| `/caixa` | Caixa |
| `/relatorios` | RelatÃ³rios |
| `/configuracoes` | ConfiguraÃ§Ãµes |
| `/backup` | Backup |
| `/sobre` | Sobre |
| `/insumos` | Insumos |
| `/despesas` | Despesas |
| `/encerrar-dia` | Encerrar dia |
| `/mais` | Mais |
| `/historico` | HistÃ³rico |

`AppShell` mapeia InÃ­cio, Pedidos, CardÃ¡pio, Caixa e Mais para a barra inferior.
As demais rotas sÃ£o acessadas por Mais ou por atalhos contextuais.

## 7. Design system e responsividade

- Tokens ficam em `lib/core/design`.
- Componentes reutilizÃ¡veis ficam em `lib/shared/widgets/components`.?
- `AppShell` aplica SafeArea, cores das barras do sistema e navegaÃ§Ã£o.
- A barra inferior limita sua escala tipogrÃ¡fica a 115% para evitar quebra; o
  conteÃºdo continua sendo testado atÃ© 150%.
- Alvo de layout: 320, 360, 393 e 430 dp.
- Temas claro e escuro devem usar tokens semÃ¢nticos, nÃ£o cores locais aleatÃ³rias.

As pÃ¡ginas mais extensas sÃ£o Pedido, RelatÃ³rios, CardÃ¡pio, Produtos, Estoque e
Encerramento. Extraia formulÃ¡rios, seÃ§Ãµes e diÃ¡logos aos poucos, mantendo testes
de regressÃ£o.

## 8. Datas e dinheiro

### Estado atual

- Valores monetÃ¡rios sÃ£o colunas SQLite `REAL`/Dart `double`.
- `Money.normalize` arredonda operaÃ§Ãµes financeiras para centavos.
- Custos de g/ml podem manter maior precisÃ£o antes do custo final.
- Datas operacionais de pedidos, caixas, relatÃ³rios e despesas usam texto
  `yyyy-MM-dd` ou `yyyy-MM-dd HH:mm`.
- Metadados `createdAt/updatedAt` usam `DateTime` do Drift.
- A UI apresenta datas brasileiras pelos utilitÃ¡rios em `core/utils`.

### DÃ­vida tÃ©cnica consciente

Migrar dinheiro para centavos inteiros e todas as datas operacionais para epoch
seria estrutural e arriscado nesta fase. NÃ£o faÃ§a essa migraÃ§Ã£o junto de um
refinamento visual ou correÃ§Ã£o pequena. AtÃ© lÃ¡, normalize no domÃ­nio e use os
formatadores centrais.

## 9. Backup

`BackupService` cria pacote compartilhÃ¡vel com:

- `formatVersion = 1`;
- schema do banco;
- data e tamanho;
- checksum de integridade;
- arquivo SQLite.

RestauraÃ§Ã£o valida formato, schema e checksum e deve preservar uma cÃ³pia do
banco atual antes da substituiÃ§Ã£o.

## 10. Testes

```text
test/
â”œâ”€â”€ unit/          cÃ¡lculos, repositÃ³rios, backup e consultas
â”œâ”€â”€ integration/   fluxos com mÃºltiplos repositÃ³rios
â”œâ”€â”€ widget/        componentes, formulÃ¡rios e responsividade
â””â”€â”€ robot/         jornada operacional autÃ´noma
```

Os testes usam `NativeDatabase.memory()` sempre que precisam manipular dados.
Consulte `AUTOMACAO_DE_TESTES.md` para comandos e lacunas atuais.

## 11. Como localizar uma mudanÃ§a

| MudanÃ§a | Comece por |
|---|---|
| regra de pedido ou pagamento | `pedido_repository_impl.dart` + testes de pedido |
| saldo, FIFO ou devoluÃ§Ã£o | `estoque_repository_impl.dart` + alocaÃ§Ãµes |
| disponibilidade de venda | repositÃ³rios de cardÃ¡pio, pedido e estoque |
| custo | compra, produto-insumo, Money e ficha tÃ©cnica |
| resultado do dia | caixa + Dashboard + testes de fechamento |
| mÃ©trica na tela | consulta do Dashboard e invalidaÃ§Ã£o dos providers |
| overflow/contraste | design system, AppShell e responsive_phone_test |
| banco Android | AppDatabase.create, migration e teste no LDPlayer |

## 12. RestriÃ§Ãµes de evoluÃ§Ã£o

- NÃ£o reintroduzir V2.
- NÃ£o duplicar design systems.
- NÃ£o salvar total de pedido fornecido arbitrariamente pela UI.
- NÃ£o calcular relatÃ³rio histÃ³rico com nome/custo atual do produto.
- NÃ£o fazer operaÃ§Ã£o financeira multi-tabela fora de transaÃ§Ã£o.
- NÃ£o enviar exceÃ§Ã£o bruta para diÃ¡logo.
- NÃ£o considerar teste de widget substituto de instalaÃ§Ã£o da APK real.

