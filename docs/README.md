# DocumentaÃ§Ã£o do Gestor Cezinha

Este diretÃ³rio Ã© a fonte de contexto funcional e tÃ©cnico do projeto. O cÃ³digo
continua sendo a fonte final para detalhes de implementaÃ§Ã£o; as regras de
negÃ³cio confirmadas ficam em `REGRAS_DE_NEGOCIO.md`.

## Leitura rÃ¡pida

| Documento | Use quando precisar entender |
|---|---|
| `VISAO_DO_PRODUTO.md` | objetivo, usuÃ¡rio, escopo e jornada operacional |
| `REGRAS_DE_NEGOCIO.md` | comportamento obrigatÃ³rio e relaÃ§Ãµes entre mÃ³dulos |
| `ARQUITETURA_SISTEMA.md` | tecnologias, pastas, banco, rotas e pontos de extensÃ£o |
| `STATUS_E_ROADMAP.md` | o que existe, o que falta e a ordem aprovada |
| `AUTOMACAO_DE_TESTES.md` | robÃ´, comandos e estratÃ©gia de homologaÃ§Ã£o |
| `GUIA_PARA_OPENCODE.md` | prompts e formato para auditorias por agentes |
| `MANUAL_USUARIO.md` | operaÃ§Ã£o cotidiana do aplicativo |

## Resumo em uma frase

O Gestor Cezinha Ã© um aplicativo Flutter offline para planejar o cardÃ¡pio,
controlar produtos finais em estoque, vender por pedidos, acompanhar custos e
encerrar um dia operacional que pode atravessar a meia-noite.

## Fluxo principal

```text
Categoria e produto
        â†“
Insumos, compras e ficha tÃ©cnica â†’ custo e preÃ§o sugerido
        â†“
Entrada de produto final no estoque
        â†“
CardÃ¡pio de uma data operacional
        â†“
Pedido em caixa aberto â†’ reserva/baixa de estoque
        â†“
Pagamento, cancelamento ou estorno
        â†“
Fechamento do dia â†’ KPI, relatÃ³rio e histÃ³rico
```

## Estado verificado em 9 de agosto de 2026

- Flutter/Dart com Riverpod, GoRouter e Drift/SQLite.
- Banco local `bar_manager_v1.db`, schema 16 e 22 tabelas.
- Android e Windows suportados para desenvolvimento; Android Ã© o alvo principal.
- 16 rotas e barra inferior com InÃ­cio, Pedidos, CardÃ¡pio, Caixa e Mais.
- AnÃ¡lise estÃ¡tica limpa.
- 230 testes automatizados aprovados.
- RobÃ´ operacional com SQLite descartÃ¡vel implementado.
- Smoke robot da APK no LDPlayer aprovado em 1080Ã—2400/400; preenchimento
  operacional completo ainda pendente.

## Regra de atualizaÃ§Ã£o

Toda alteraÃ§Ã£o de regra, schema, rota, dependÃªncia, comando de entrega ou
estado do roadmap deve atualizar o documento correspondente no mesmo trabalho.

