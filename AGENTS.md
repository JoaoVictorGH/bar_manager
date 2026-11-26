# Instruções para agentes de código

Este repositório contém a versão principal do **Gestor Cezinha V1**. Não
reintroduza arquivos, conceitos, telas ou estruturas da antiga experiência V2.

## Leitura obrigatória

Antes de propor ou implementar mudanças, leia nesta ordem:

1. `docs/README.md`
2. `docs/VISAO_DO_PRODUTO.md`
3. `docs/REGRAS_DE_NEGOCIO.md`
4. `docs/ARQUITETURA_SISTEMA.md`
5. `docs/STATUS_E_ROADMAP.md`
6. `docs/AUTOMACAO_DE_TESTES.md`

Para produzir uma auditoria estruturada, siga também
`docs/GUIA_PARA_OPENCODE.md`.

Para tarefas pontuais, use o mapa de código em `docs/ARQUITETURA_SISTEMA.md` e
carregue somente os módulos envolvidos.

## Princípios obrigatórios

- O aplicativo é offline, local e destinado principalmente a um celular Android.
- Preserve o fluxo mental: Produto → Estoque → Cardápio → Pedido → Caixa
  → Relatórios.
- Refinamento tem precedência sobre reconstrução. Não altere uma regra sem
  evidência de inconsistência e teste de regressão.
- Não acesse Drift diretamente a partir da interface quando existir repositório.
- Operações que combinam pedido, estoque, lotes, cardápio ou caixa devem ser
  atômicas.
- Históricos financeiros devem usar snapshots da venda, nunca o cadastro atual.
- Registros utilizados devem ser inativados ou estornados, não apagados.
- Nunca exponha `Exception`, `Failure`, SQL, stack trace ou `null` ao usuário.
- Erros de formulário devem indicar o campo, explicar a correção e focar o
  primeiro campo inválido.
- Sucesso simples usa aviso temporário. Modal fica reservado para risco,
  confirmação irreversível ou decisão financeira.
- Preserve acessibilidade entre 320 e 430 dp e fonte do Android em até 150%.
- Não altere `app_database.g.dart` manualmente.
- Migrações de schema exigem incremento de `schemaVersion`, caminho de upgrade,
  teste com banco anterior e teste de instalação limpa.

## Critério de conclusão

Uma mudança não está pronta apenas porque compila. Ela precisa:

1. preservar as regras descritas em `REGRAS_DE_NEGOCIO.md`;
2. incluir ou atualizar testes proporcionais ao risco;
3. passar em `dart analyze` e na suíte relevante;
4. não gerar overflow, erro técnico ou estado parcialmente gravado;
5. atualizar a documentação se modificar regra, schema, fluxo ou status.

## Comandos

```powershell
flutter pub get
dart analyze
.\tool\testar_app.cmd
.\tool\testar_app.cmd -Visual
.\tool\testar_app.cmd -Completo
flutter build apk --release
```

## Como relatar uma análise

Classifique achados em:

- **P0:** perda/corrupção de dados, estoque ou financeiro incorreto, app
  inutilizável no Android;
- **P1:** fluxo principal bloqueado, resultado histórico incorreto ou ação
  ambígua de alto impacto;
- **P2:** automação, desempenho, clareza, acessibilidade e manutenibilidade;
- **P3:** acabamento visual e conveniências sem impacto operacional.

Sempre diferencie: fato comprovado no código, comportamento coberto por teste,
hipótese a validar e melhoria proposta.
