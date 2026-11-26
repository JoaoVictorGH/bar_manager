# Guia de análise para Open Code e outros agentes

## Objetivo

Permitir que um agente novo entenda o projeto com pouco contexto, investigue a
parte correta e entregue achados comprováveis sem reconstruir regras já definidas.

## Contexto mínimo

Peça ao agente para ler:

```text
AGENTS.md
docs/README.md
docs/VISAO_DO_PRODUTO.md
docs/REGRAS_DE_NEGOCIO.md
docs/ARQUITETURA_SISTEMA.md
docs/STATUS_E_ROADMAP.md
```

Depois, indique apenas o módulo ou fluxo a analisar. Para uma auditoria completa,
divida por fronteiras e consolide no final:

1. banco, migrations e backup;
2. produtos, categorias, insumos e custo;
3. estoque, lotes e cardápio;
4. pedidos, pagamento, cancelamento e estorno;
5. caixa, dia operacional, despesas e fechamento;
6. Dashboard, relatórios e previsão;
7. navegação, design system, formulários e acessibilidade;
8. testes, build e execução Android.

## Prompt recomendado para auditoria completa

```text
Analise o Gestor Cezinha V1 usando AGENTS.md e a documentação em docs/ como
contrato. Não implemente ainda.

Audite código, banco, regras, UI/UX, invalidação de estado e testes. Para cada
achado, informe:
- prioridade P0/P1/P2/P3;
- comportamento esperado;
- comportamento comprovado no código;
- arquivos e linhas envolvidos;
- cenário de reprodução;
- risco financeiro, de estoque, dados ou usabilidade;
- correção mínima recomendada;
- teste que impedirá regressão.

Diferencie fato, hipótese e sugestão. Não considere uma funcionalidade pronta
somente porque existe uma tela. Não proponha V2, servidor, login ou migração
estrutural de dinheiro/datas sem solicitação.

Ao final, entregue:
1. mapa das relações críticas;
2. falhas ordenadas por impacto;
3. lacunas de testes;
4. melhorias de UX ordenadas por frequência;
5. plano em ondas pequenas;
6. perguntas somente onde existirem alternativas reais de negócio.
```

## Prompt recomendado para implementar um achado

```text
Implemente somente o achado [IDENTIFICADOR]. Preserve REGRAS_DE_NEGOCIO.md.
Antes de editar, localize o repositório, providers, telas e testes relacionados.
Adicione um teste que falhe antes da correção. Faça a menor mudança coerente,
execute a suíte proporcional ao risco e atualize STATUS_E_ROADMAP.md se o estado
mudar. Não exponha exceção bruta e não altere schema sem aprovação.
```

## Formato esperado dos achados

| Campo | Exemplo |
|---|---|
| ID | `PED-004` |
| Prioridade | `P0` |
| Fluxo | reduzir item de pedido |
| Evidência | repositório X, método Y, teste Z ausente |
| Impacto | devolução duplicada de estoque |
| Correção | transação única e marcador de quantidade devolvida |
| Aceite | saldo e lote voltam exatamente uma vez sob repetição/falha |

## Regras de eficiência

- Use busca por símbolo/`rg` antes de abrir páginas grandes inteiras.
- Comece pelo contrato de repositório, depois implementação, controller e UI.
- Para relações financeiras, leia também os testes existentes.
- Não confunda widget renderizado com fluxo funcional homologado.
- Não repita achados equivalentes; crie uma causa raiz e liste ocorrências.
- Mudança visual deve apontar a tarefa que fica mais rápida ou clara.
- Métrica de Dashboard precisa ser rastreada até pedido/caixa/snapshot.

## Checklist de entrega do agente

- [ ] Leu os contratos antes do código.
- [ ] Citou arquivos/linhas e testes.
- [ ] Separou implementado, pendente e proposta.
- [ ] Avaliou meia-noite/dia operacional.
- [ ] Avaliou rollback e repetição de ações.
- [ ] Avaliou registros inativos e históricos.
- [ ] Avaliou 320 dp e fonte 150%.
- [ ] Não sugeriu mudança fora do escopo como solução automática.
- [ ] Indicou teste de regressão para cada falha relevante.
