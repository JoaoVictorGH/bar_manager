# Regras de negócio

Este documento é a referência funcional normativa do Gestor Cezinha. Em caso
de divergência entre interface e estas regras, investigue o repositório e os
testes antes de modificar o comportamento. O estado de implementação de cada
melhoria aprovada fica em `STATUS_E_ROADMAP.md`.

## 1. Modelo operacional

```text
Produto cadastrado
  → primeira entrada em estoque
  → seleção no cardápio da data operacional
  → inclusão em pedido de um caixa aberto
  → finalização, cancelamento ou estorno
  → fechamento transacional do dia
```

- Produto pode existir com saldo zero.
- Entrada em estoque torna o produto elegível ao cardápio, mas não o inclui
  automaticamente.
- Cardápio pode ser preparado antes de abrir o caixa.
- Venda exige caixa aberto e produto oferecido no cardápio operacional.
- O caixa aberto define o dia operacional, inclusive depois da meia-noite.

## 2. Categorias e produtos

### Categorias

- Categoria possui nome único, descrição, preço padrão e estado ativo/inativo.
- O preço padrão apenas preenche inicialmente o preço de um novo produto.
  Alterações posteriores na categoria não alteram produtos existentes.
- Categoria inativa continua localizável por filtro e pode ser reativada.
- Nome de categoria inativa não pode ser reutilizado como novo cadastro; deve
  ser oferecida a reativação.

### Produtos

- Produto pertence a uma categoria e a um responsável financeiro fixo: `EC`
  ou `M`.
- Produtos de categorias diferentes podem ter o mesmo nome. A identidade de
  negócio é `categoria + nome`.
- Produto possui preço de venda, custo, markup desejado, rendimento do lote,
  estado e observações.
- Produto inativo permanece visível nos filtros e pode ser reativado.
- Duplicata inativa oferece “Reativar e editar”, nunca cria um segundo registro.
- Cadastro utilizado por estoque, ficha, cardápio, pedido ou histórico não deve
  ser excluído definitivamente.
- Mudanças futuras no cadastro não podem alterar vendas passadas.

### Validação de formulário

- Campos obrigatórios devem ter marcador e mensagem específica.
- Ao salvar, a tela valida tudo, rola e foca o primeiro campo inválido.
- Se não houver categoria, o produto oferece caminho direto para criar ou
  reativar uma categoria e retorna com ela selecionada.
- Campos monetários novos começam vazios. Ao editar um valor, o conteúdo é
  selecionado para substituição rápida.

## 3. Insumos, compras e custo

- Insumos servem para custo; não possuem saldo físico na V1.
- Unidade-base aceita `kg`, `g`, `l`, `ml`, `un` e `pacote` conforme o cadastro.
- Cada compra registra insumo, data, quantidade, unidade de compra, valor total,
  quantidade convertida e custo por unidade-base.
- O custo atual do insumo é o custo unitário da compra cronologicamente mais
  recente. O histórico anterior é preservado.
- Conversões automáticas existem entre kg/g e l/ml. Pacote exige conteúdo por
  embalagem quando sua unidade difere da unidade-base.
- Compra futura, quantidade não positiva ou valor não positivo são inválidos.
- Produto e insumo precisam estar ativos para criar um vínculo.
- Um insumo aparece no máximo uma vez em cada ficha técnica.

### Ficha técnica por lote

```text
custo do lote = soma(quantidade do insumo × custo atual na unidade-base)
custo unitário = custo do lote ÷ rendimento do lote
preço sugerido = custo unitário × (1 + markup desejado / 100)
```

- O custo do produto é recalculado ao vincular, editar ou remover insumo e ao
  registrar nova compra de um insumo vinculado.
- O preço de venda nunca muda automaticamente. A interface mostra atual,
  sugerido e diferença; o usuário decide se aplica o novo valor.
- Produto comprado pronto para revenda pode receber custo diretamente por lote
  de entrada, sem exigir ficha técnica de produção.

## 4. Estoque

- O estoque controla somente produtos finais.
- Saldo nunca pode ficar negativo.
- Toda entrada, saída, devolução ou correção registra saldo anterior, saldo
  posterior, quantidade, origem, data e pedido relacionado quando aplicável.
- Estoque mínimo maior que zero habilita alerta de baixo estoque.
- `saldo <= 0` significa esgotado; `0 < saldo <= mínimo` significa baixo.
- Produtos inativos não contam nos alertas operacionais.

### Lotes e custo FIFO

- Entrada cria lote com origem `producao`, `compra_pronta` ou `legado`.
- Saída de pedido consome primeiro os lotes mais antigos com saldo disponível.
- Cada alocação congela lote, quantidade e custo unitário.
- Redução, remoção, cancelamento ou estorno devolve ao lote de origem.
- A mesma quantidade não pode ser devolvida duas vezes.
- Pedido, item, estoque, lote, alocação e movimentação mudam na mesma
  transação.

## 5. Cardápio

- Existe no máximo um cardápio para cada data operacional.
- Cardápio define o que será oferecido; cadastro e estoque, sozinhos, não
  tornam um produto vendável.
- Apenas produto ativo e com entrada de estoque pode ser selecionado.
- A quantidade sugerida é o saldo atual, mas o usuário pode reduzi-la.
- Quantidade escolhida não pode ultrapassar o estoque.
- A quantidade do cardápio é o limite diário de venda. Ela diminui ao vender e
  retorna ao reduzir, remover, cancelar ou estornar.
- O estoque físico também diminui na inclusão do item no pedido.
- Item que chega a zero permanece visível como “Esgotado” e bloqueia inclusão.
- Reposição de estoque não aumenta silenciosamente o limite do cardápio; o
  usuário decide editar a quantidade oferecida.

### Cópia

- “Copiar último cardápio” abre uma prévia editável.
- Nada é criado até confirmar “Salvar cardápio”.
- Usa preços atuais, ignora inativos e limita quantidades ao estoque atual.
- O cardápio anterior permanece histórico e não pode continuar como cardápio
  operacional concorrente.

## 6. Pedidos

### Estados

```text
em_andamento → finalizado → estornado
       └──────────→ cancelado
```

- Apenas pedido em andamento aceita inclusão, edição ou remoção de itens.
- Finalizado, cancelado e estornado são estados bloqueados para edição.
- Corrigir pedido pago exige estorno auditável e criação de novo pedido.
- Pedido precisa estar vinculado ao caixa aberto.
- Inclusão aceita vários produtos e quantidades em uma única confirmação.
- Itens idênticos podem ser consolidados; observações diferentes justificam
  linhas separadas.

### Snapshots

Ao incluir o item, congelar:

- nome do produto;
- categoria;
- responsável EC/M;
- preço aplicado;
- custo unitário FIFO;
- markup vigente.

O total bruto é sempre recalculado a partir dos itens no domínio/banco.

### Desconto e pagamento

```text
total líquido = total bruto - desconto
pagamento líquido = Pix + cartão + dinheiro - troco
```

- Desconto deve ser não negativo e não pode exceder o total bruto.
- Pix, cartão, dinheiro e pagamento misto são apenas registros de recebimento;
  o app não processa transações financeiras.
- Não existem taxas de cartão.
- Troco só existe quando há dinheiro e não pode exceder o dinheiro recebido.
- O pagamento líquido deve cobrir exatamente o total líquido dentro da
  normalização monetária.
- Antes de finalizar, mostrar resumo de itens, bruto, desconto, total, formas de
  pagamento, recebido e troco.

### Cancelamento e estorno

- Cancelar pedido em andamento devolve estoque e cardápio exatamente uma vez.
- Estornar preserva o pedido original, devolve estoque/cardápio e remove sua
  contribuição das métricas financeiras.
- Pedidos cancelados e estornados permanecem no histórico.

## 7. Caixa e dia operacional

- Pode existir somente um caixa aberto.
- Abrir caixa inicia o dia operacional; não existe um segundo botão obrigatório
  “Iniciar dia”.
- A data de abertura identifica a data operacional.
- Pedidos e despesas feitos após 0h pertencem ao caixa ainda aberto.
- Um dia operacional já encerrado não pode ser reaberto silenciosamente.
- Fechamento é bloqueado enquanto houver pedido em andamento.

### Conferência

```text
dinheiro esperado = saldo inicial + vendas líquidas em dinheiro
diferença = dinheiro contado - dinheiro esperado
```

- Pix e cartão não entram no dinheiro físico contado.
- Despesas afetam lucro, mas não reduzem o dinheiro esperado do caixa.
- Fechamento valida pendências, calcula tudo, salva caixa, snapshot, KPI,
  relatório e arquivamentos em uma transação.
- Fechamento duplicado ou gravação parcial é proibido.

## 8. Dashboard e relatórios

### Indicadores

```text
receita líquida = pagamentos válidos de pedidos finalizados
lucro = receita líquida - custo congelado vendido - despesas
ticket médio = receita líquida / pedidos finalizados
```

- Pedidos em andamento aparecem em contagem e lista, mas não como receita.
- Cancelados e estornados não contribuem para receita, custo vendido ou ranking.
- Rankings exibem `Categoria • Produto`, EC/M, unidades, receita, custo e margem.
- Ao tocar em produto mais vendido, o resumo aprovado mostra 7/30 dias,
  unidades, receita, custo, margem, categoria, EC/M e dias mais fortes.
- Fechamentos usam snapshots; alterações futuras nos cadastros não reescrevem
  o passado.

### Previsão

- Previsão de um dia usa as quatro ocorrências anteriores do mesmo dia da
  semana.
- Dia comparável com produto oferecido e zero vendas conta como amostra zero.
- Menos de quatro ocorrências exibe “dados insuficientes”.
- Sugestão é a média das quatro amostras; necessidade de reposição considera
  o estoque atual.

## 9. Despesas

- Despesa é fixa ou variável, com data, descrição, valor e observação.
- Pode ser relacionada a um insumo para análise, sem alterar seu custo de compra
  automaticamente.
- Pertence ao dia operacional do caixa que abrange seu horário.
- Despesa depois da meia-noite continua no turno aberto.
- Valor deve ser positivo.

## 10. Pix

- Configuração usa telefone como chave Pix.
- QR Code pode incluir o valor do pedido informado pelo usuário.
- O QR Code facilita abrir/copiar o pagamento; confirmação de recebimento
  continua manual.
- O aplicativo não consulta banco nem confirma Pix automaticamente.

## 11. Backup e restauração

- Backup é pacote compartilhável, formato 1, contendo banco e metadados.
- Metadados incluem versão do formato, schema e checksum.
- Importação valida integridade antes de alterar dados.
- Importação aceita backup de schema igual ou anterior ao do app instalado; a
  migração para o schema atual acontece ao reabrir o banco, preenchendo campos
  novos com valor padrão (ex.: responsável `EC`), sem perder dados existentes.
- Importação bloqueia backup de schema futuro (feito em app mais novo).
- Antes de restaurar, criar cópia recuperável do banco atual.
- Restauração substitui integralmente o banco; não mescla registros.
- Conexão SQLite precisa ser fechada e reaberta corretamente.
- Ação exige confirmação reforçada e uma prévia do arquivo.

## 12. Mensagens e ações destrutivas

- Sucesso comum usa aviso temporário de 2–3 segundos.
- Modal é reservado para exclusão, restauração, cancelamento, estorno,
  fechamento e outras decisões de risco.
- Mensagem deve dizer efeito concreto: “2 unidades devolvidas ao estoque”.
- Erro inesperado mostra texto humano e registra detalhe técnico internamente.
- Nenhuma tela deve exibir interpolação direta de exceção.
