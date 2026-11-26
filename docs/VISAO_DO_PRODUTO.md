# Visão do produto

## Problema resolvido

O Gestor Cezinha organiza uma operação noturna de produção e venda de alimentos
em um único celular, mesmo sem internet. O aplicativo deve responder rapidamente
a quatro perguntas:

1. O que pode ser vendido hoje?
2. Quanto existe em estoque e quanto foi vendido?
3. Quanto cada produto custa e qual preço preserva o markup desejado?
4. Qual foi o resultado real do dia operacional?

## Usuário e contexto

- Uso por uma operação pequena, sem login ou PIN nesta versão.
- Um dispositivo por vez, sem sincronização online.
- Operação principal em celulares equivalentes ao Xiaomi Redmi 10/11/12.
- Retrato é a orientação principal; paisagem deve continuar utilizável.
- O trabalho normalmente começa por volta das 18h e pode terminar após 0h.
- Produtos pertencem financeiramente a Edson Cesar (`EC`) ou Márcia (`M`).

## Escopo funcional

- Categorias e produtos.
- Insumos, histórico de compras, conversões e ficha técnica por lote.
- Estoque físico somente de produtos finais, inclusive itens comprados prontos
  para revenda.
- Cardápio diário preparado antes ou depois da abertura do caixa.
- Pedidos, desconto e registro de pagamento por Pix, cartão, dinheiro ou misto.
- Troco, cancelamento e estorno auditável.
- Caixa, conferência e dia operacional atravessando a meia-noite.
- Despesas, Dashboard, relatórios, previsão e exportações.
- Configuração de Pix por telefone e QR Code com valor.
- Backup compartilhável e restauração integral.

## Fora do escopo atual

- Conta online, servidor ou sincronização entre celulares.
- Login, PIN e permissões por usuário.
- Integração real com banco, adquirente ou maquininha.
- Cobrança de taxa de cartão.
- Baixa de saldo físico de insumos.
- Importação de banco da antiga V2.
- Dados de demonstração dentro da APK de produção.

## Princípios de experiência

- A informação essencial aparece primeiro; detalhes ficam expansíveis.
- Cada tela tem uma ação principal evidente e poucas ações concorrentes.
- Listas priorizam nome, estado, valor/saldo e ação frequente.
- Campos novos começam vazios; `0,00` funciona como dica, não como conteúdo.
- Formulários dizem o que falta e levam o usuário ao primeiro erro.
- Sucessos simples desaparecem sozinhos; decisões financeiras exigem confirmação.
- O sistema nunca mostra `null`, SQL ou texto de exceção ao usuário.
- Controles têm no mínimo 48 dp e permanecem legíveis com fonte em 150%.

## Navegação aprovada

Barra inferior:

1. Início/Dashboard
2. Pedidos
3. Cardápio
4. Caixa
5. Mais

Em Mais ficam Produtos, Categorias, Estoque, Insumos, Despesas, Relatórios,
Histórico, Backup, Configurações e Sobre.

## Definição de sucesso da V1

A V1 está pronta quando uma instalação limpa no Android permite executar toda
a jornada operacional sem erro de banco, overflow, estoque incorreto, resultado
financeiro divergente, gravação parcial, botão sem função ou mensagem técnica.
