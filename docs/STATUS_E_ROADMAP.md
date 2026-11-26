# Status e roadmap da V1

Atualizado em 25 de novembro de 2026. Este documento diferencia fatos verificados,
decisões aprovadas e trabalho ainda pendente.

## 1. Estado verificado

| Item | Estado | Evidência |
|---|---|---|
| Análise estática | Aprovada | `dart analyze`: sem issues |
| Suíte automatizada | Aprovada | 235 testes |
| Robô operacional isolado | Implementado | `test/robot/homologacao_operacional_robot_test.dart` |
| Executor de fumaça no LDPlayer | Implementado e aprovado | `tool/homologar_ldplayer.ps1` |
| 320–430 dp / fonte 150% | Coberto por widgets | `responsive_phone_test.dart` |
| Refinamento visual Dark-First | Em evolução; validação humana pendente | dock persistente, Dashboard analítico, catálogo visual do Cardápio e topo côncavo no Pedido; testes de widget |
| Erro `null` ao salvar produto sem categoria | Corrigido e testado | testes em `migrated_pages_test.dart` |
| APK real dirigida automaticamente | Smoke aprovado | navegação total; jornada com preenchimento ainda pendente |
| Homologação visual humana completa | Pendente | executar tela a tela no perfil Redmi |
| Instalação limpa/abertura no LDPlayer | Aprovada manualmente | APK abriu o Dashboard sem erro de SQLite |
| Jornada operacional na APK real | Aprovada de forma guiada | produto → estoque → cardápio → caixa → pedido Pix → Dashboard |
| Massa volumosa no LDPlayer | Implementada e validada | 42 dias, 410 pedidos, custos, KPIs e relatórios reais |

Versão declarada no `pubspec.yaml`: `1.0.7+8`.

## 2. O que os testes atuais comprovam

- criação e estados de categoria/produto/insumo;
- compras, conversões, ficha técnica, custo e markup;
- estoque, lotes FIFO, saldo mínimo e devolução;
- cardápio único por data e limite por estoque;
- pedido, snapshots, desconto, pagamento, troco, cancelamento e estorno;
- caixa, turno atravessando meia-noite, despesas e fechamento;
- Dashboard, relatórios, custos congelados e previsão semanal;
- backup válido, checksum e incompatibilidade;
- ausência de overflow nos principais estados simulados.
- stepper inline e resumo fixo do pedido em 320 dp com escala de texto 150%,
  mantendo a navegação inferior e permitindo rolar a lista até o último item.

Eles não comprovam sozinhos:

- permissões e diretórios reais do Android;
- instalação/upgrade da APK no LDPlayer ou Redmi;
- teclado, botão voltar, seletor de arquivos e compartilhamento nativos;
- beleza, hierarquia e facilidade percebida por uma pessoa;
- todos os caminhos raros de cada menu contextual.

## 3. Decisões aprovadas para o refinamento

- Ordem orientada por risco, com integridade e automação antes do acabamento.
- Combinar testes de domínio/widget com robô dirigindo APK no LDPlayer.
- Robô usa dados descartáveis; APK de produção não recebe dados demo.
- Validação inline, rolagem e foco no primeiro campo inválido.
- Aviso automático para sucesso; modal somente para risco.
- Campos monetários novos vazios e seleção rápida ao editar.
- Mensagem humana para erro e detalhe técnico apenas em log.
- Cópia de cardápio passa por prévia e cria somente ao salvar.
- Quantidade do cardápio é limite de venda e retorna com cancelamento/estorno.
- Abertura do caixa inicia o dia; cardápio pode ser preparado antes.
- Operação após meia-noite pertence ao caixa aberto.
- Produto sem categoria oferece criação contextual.
- Essencial primeiro, detalhes expansíveis.
- Dashboard prioriza ações e alertas antes da análise financeira.
- Histórico de Cardápio e Caixa fica recolhido até ser solicitado.
- Relatórios usam visões Resumo, Tendências, Previsão, Custos e Arquivos.
- Modo Visual confortável aumenta texto e respiro dos controles e é persistido.
- Layout confortável e opção de controles/textos maiores.
- Barra inferior permanece Início, Pedidos, Cardápio, Caixa e Mais.
- Produto mais vendido abre resumo simples de decisão.
- Páginas grandes serão divididas gradualmente, sem reescrita brusca.

## 4. Achados a tratar

### Refinamento em andamento — agosto de 2026

- dock de navegação, Dashboard, Cardápio e Pedidos refinados em Dark-First; no
  detalhe do pedido, a finalização fica no painel de resumo fixo acima das cinco
  abas, e os métodos de pagamento podem ser percorridos horizontalmente;
- as cinco abas mantêm a dock estática durante a transição do conteúdo; o
  Dashboard apresenta quatro métricas com dados reais; o Cardápio usa seletor
  curvo de categorias e quantidade inline; o detalhe do Pedido usa cabeçalho
  côncavo e controles circulares, com a ação de adicionar item consolidada no
  app bar;
- ficha técnica passa a classificar insumos por responsável `EC` ou `M`, com
  migração do schema 15 para 16 e escolha em abas;
- a navegação inferior restaura a raiz da seção quando acionada de uma tela de
  detalhe;
- a seleção de itens do cardápio recebe entrada numérica direta, mantendo a
  validação do limite de estoque no repositório;
- importação de backup aceita schema igual ou anterior: o banco restaurado
  migra para o schema atual ao reabrir, preenchendo campos novos com valor
  padrão e preservando dados; schema futuro permanece bloqueado. Versão
  `1.0.7+8`.

### Refinamento visual — 25 de novembro de 2026

- A tela inicial do Cardápio ativo apresenta busca, categorias em carrossel
  curvo paginado e produtos reais em cards horizontais; tocar no produto abre
  o fluxo existente de edição do cardápio, sem repetir o botão “Abrir
  cardápio”. Sem foto cadastrada, usa ícone da categoria, sem criar imagens ou
  dados fictícios.
- O dock mantém as cinco abas com ícones, rótulos acessíveis e feedback de
  interação recortado no formato arredondado. A altura do dock permanece
  limitada ao próprio conteúdo para preservar a área útil das telas.
- A abertura do detalhe de um pedido em andamento usa uma rota filha do GoRouter,
  evitando o travamento reproduzido ao empilhar uma `MaterialPageRoute` no
  navegador de uma aba; o fluxo tem teste de regressão.
- `dart analyze` passou sem issues e `flutter test --concurrency=1` aprovou
  235 testes. A validação visual manual após hot reload permanece pendente.

### P0 — confiabilidade e automação

- Ampliar o smoke runner aprovado: hoje instala a APK limpa e abre todas as
  rotas; falta preencher a operação completa por toques.
- Cobrir inicialização e migration do banco em armazenamento Android real.
- Validar restauração fechando/reabrindo SQLite no Android.
- Confirmar atomicidade sob falha injetada nos limites pedido/estoque/cardápio e
  fechamento/relatório.
- Gerar artefatos do robô: log, screenshots e resumo aprovado/reprovado.

### P1 — fluxos bloqueados ou ambíguos

- Homologar cópia do cardápio como prévia sem criar registro fantasma.
- Auditar invalidações para Dashboard, pedido, cardápio e estoque atualizarem
  imediatamente depois de cada operação.
- Padronizar todos os formulários para nunca exibirem `null` ou exceção bruta
  (formulários principais cobertos; auditoria dos caminhos raros em andamento).
- Acrescentar criação contextual de categoria no formulário do produto.
- Homologar pagamento misto e QR Pix na APK real.
- Revisar todas as ações destrutivas e seus efeitos mostrados ao usuário.

### P2 — clareza, acessibilidade e manutenibilidade

- Centralizar tradução de `Failure/Exception` para mensagens humanas.
- Substituir diálogos de sucesso restantes por avisos temporários.
- Criar configuração de visualização confortável/ampliada.
- Decompor, nesta ordem: detalhe do Pedido, Cardápio, Encerramento, Relatórios,
  Estoque e Produtos.
- Adicionar golden tests para claro/escuro, 320/393/430 dp e estados preenchidos.
- Remover informações institucionais ou técnicas sem utilidade operacional.

### P3 — acabamento

- Ajustar ritmo de espaçamento, contraste e agrupamentos tela a tela.
- Refinar animações curtas sem atrasar operação.
- Adicionar detalhe acionável de produto mais vendido.
- Revisar ícones e microtextos com usuário real.

## 5. Sequência de execução

### Etapa 1 — portão Android e robô

1. Configurar manualmente, quando desejado, um perfil equivalente ao Redmi;
   o executor nunca altera resolução, densidade ou orientação.
2. Instalar APK limpa.
3. Criar driver visual da jornada principal.
4. Capturar banco/log/screenshot em falha.
5. Bloquear release se o robô reprovar.

### Etapa 2 — confiabilidade transversal

1. Centralizar mensagens de erro.
2. Auditar transações e invalidações.
3. Exercitar cardápio, pedido e fechamento no dispositivo.
4. Exercitar backup/restauração real.

### Etapa 3 — refinamento dos fluxos frequentes

1. Produto/categoria/insumos.
2. Estoque/cardápio.
3. Pedido/pagamento.
4. Caixa/fechamento.

Cada módulo entrega lista, filtros, formulário, estados, mensagens,
persistência e testes antes do próximo.

### Etapa 4 — leitura e decisão

1. Dashboard e produto mais vendido.
2. Relatórios e previsão.
3. Despesas, Histórico, Backup e Configurações.

### Etapa 5 — release

1. `dart analyze`.
2. `tool/testar_app.cmd -Completo`.
3. build release Android.
4. robô em instalação limpa e upgrade.
5. homologação humana no perfil Redmi.
6. registrar versão, hash e checklist.

## 6. Critério final de aceite

- zero erro de conexão/migration do banco;
- zero overflow nos perfis suportados;
- zero exceção técnica apresentada ao usuário;
- nenhum estoque negativo ou devolução duplicada;
- nenhum pedido/fechamento parcialmente gravado;
- Dashboard e relatórios conferem com dados controlados;
- backup válido restaura e arquivo inválido não altera dados;
- nenhum placeholder, botão vazio ou registro inacessível;
- robô e homologação humana aprovados.

## 7. Homologação Android mais recente

Em 10/08/2026, a APK release foi percorrida automaticamente no LDPlayer 9,
identificado pelo Android como Redmi 10, preservando os dados instalados e sem
alterar resolução, densidade ou orientação do emulador.

- Resultado do percurso por todas as abas e módulos: **APROVADO**.
- Dashboard, Pedidos, Cardápio, Caixa, Mais, Produtos, Categorias, Insumos,
  Estoque, Despesas, Relatórios, Histórico, Backup, Configurações e Sobre
  abriram sem mensagem técnica ou erro de banco.
- O `logcat` não apresentou exceção Flutter não tratada, falha SQLite,
  `DatabaseException`, `FATAL EXCEPTION` ou erro de operador nulo no percurso.
- Evidências: `build/homologacao_ldplayer/20260810_093007`.
- APK validada: `build/app/outputs/flutter-apk/app-release.apk`.
- SHA-256: `41BF18673C627214656E5B0CA8223F6D58F108491F3D7C790BEAD77E2540B2CE`.

Esta aprovação valida abertura, navegação, renderização e ausência de erros
técnicos visíveis no perfil atual. A jornada operacional preenchida e a
homologação humana em retrato equivalente ao Redmi continuam como portões
separados; o usuário controla manualmente esse perfil do LDPlayer.

Uma segunda homologação, em 10/08/2026 às 13:06, usou uma base descartável de
42 dias e 414 pedidos. Além de percorrer todas as telas, o executor confirmou
automaticamente R$ 62,00 de receita, quatro pedidos finalizados, um pendente,
cardápio ativo e caixa aberto no turno iniciado em 09/08 às 18h. Resultado:
**APROVADO — DADOS CONTROLADOS VALIDADOS**. Evidências em
`build/homologacao_ldplayer/20260810_130422`.

Às 16:05, o robô passou a executar também uma mutação real pela interface:
abriu o pedido #426, selecionou Pix e confirmou a venda de R$ 10,00. A receita
foi de R$ 62,00 para R$ 72,00, Pix foi para R$ 45,00, finalizados passaram de
quatro para cinco e pendentes de um para zero. Pedidos, Caixa e Dashboard
concordaram após a operação. Resultado: **APROVADO — VENDA PIX EXECUTADA E
PROPAGADA**. Evidências em
`build/homologacao_ldplayer/20260810_160253`.

Às 16:36, a massa passou a criar um segundo pedido pelos repositórios reais,
reservando duas unidades do Espeto pronto premium. O robô cancelou esse pedido
pela interface, confirmou pendentes de um para zero e abriu Estoque para exigir
o retorno do saldo de 14 para 16. Resultado: **APROVADO — CANCELAMENTO COM
DEVOLUÇÃO EXATA**. Evidências em
`build/homologacao_ldplayer/20260810_163432`.

## 8. Estado de liberação da V1

Em 10/08/2026 às 16:46, a APK release final foi instalada por atualização sobre
o banco de homologação e percorreu todas as rotas sem erro técnico ou de banco.
O portão completo aprovou `flutter analyze`, 228 testes, build Android release e
build Windows release. Consulte `docs/RELEASE_V1.md` para hashes, evidências e
comandos de reteste.

O desenvolvimento técnico automatizado da V1 está concluído. Permanece apenas
a homologação humana em retrato equivalente ao Redmi, controlada manualmente
pelo usuário, especialmente para conforto visual e preferência de uso.
