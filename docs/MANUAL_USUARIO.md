# Manual operacional

Este manual descreve a jornada desejada da V1. Consulte `STATUS_E_ROADMAP.md`
para saber quais refinamentos ainda aguardam homologação no Android.

## 1. Navegação

A barra inferior mantém as tarefas mais frequentes:

- **Início:** situação do dia e alertas;
- **Pedidos:** comandas abertas e histórico;
- **Cardápio:** itens oferecidos no dia operacional;
- **Caixa:** abertura, conferência e encerramento;
- **Mais:** cadastros, estoque, custos, relatórios e configurações.

## 2. Primeira configuração

1. Em Mais → Configurações, escolha tema e configure telefone Pix se usar QR.
2. Cadastre as categorias.
3. Cadastre produtos, responsável EC/M, preço, markup e rendimento.
4. Cadastre os insumos e registre suas compras.
5. Abra a ficha técnica de cada produto produzido e informe o consumo do lote.
6. Faça uma entrada dos produtos finais no estoque.
7. Gere e compartilhe o primeiro backup.

## 3. Categoria e produto

Categoria organiza produtos e pode sugerir o primeiro preço. Produto pode ser
cadastrado sem estoque, mas só se torna elegível ao cardápio depois de uma
entrada.

Ao preencher um formulário:

- `*` indica campo obrigatório;
- mensagem abaixo do campo explica a correção;
- ao salvar, o app leva ao primeiro campo inválido;
- registro inativo pode ser localizado e reativado pelos filtros.

## 4. Insumos e custo

### Registrar uma compra

1. Entre em Mais → Insumos.
2. Escolha o insumo e “Registrar compra”.
3. Informe data, quantidade, unidade comprada e valor total.
4. Para pacote, informe o conteúdo quando solicitado.
5. Confirme o custo convertido para a unidade-base.

A compra mais recente atualiza o custo do insumo e recalcula os produtos
afetados.

### Montar ficha técnica

1. Abra Produtos e escolha “Ficha técnica/Insumos”.
2. Adicione todos os insumos usados no lote.
3. Informe no produto quantas unidades o lote produz.
4. Confira custo do lote, custo unitário e preço sugerido.
5. O preço de venda só muda se você decidir aplicá-lo.

Produto comprado pronto pode receber custo no lote de entrada do estoque.

## 5. Estoque

Em Mais → Estoque, cada produto mostra saldo e estado. Use entrada para
produção ou compra pronta e ajuste o estoque mínimo para receber alertas.

- **Normal:** acima do mínimo.
- **Baixo:** maior que zero e menor ou igual ao mínimo.
- **Esgotado:** zero.

Toque no produto para consultar lotes e movimentações. Saídas de pedidos e
devoluções são automáticas.

## 6. Preparar o cardápio

O cardápio pode ser montado antes de abrir o caixa.

### Novo cardápio

1. Abra Cardápio e escolha a data operacional.
2. Selecione produtos elegíveis.
3. O app sugere o saldo, mas você pode oferecer uma quantidade menor.
4. Nenhuma quantidade pode ultrapassar o estoque.
5. Revise e salve.

### Copiar o anterior

1. Toque em “Copiar último cardápio”.
2. Revise produtos, preços atuais e quantidades limitadas ao estoque.
3. Remova ou ajuste o que quiser.
4. Somente “Salvar cardápio” cria o novo registro.

Produto zerado permanece marcado como esgotado. Repor estoque não aumenta a
quantidade oferecida sem sua decisão.

## 7. Abrir o dia operacional

1. Abra Caixa.
2. Informe o saldo inicial em dinheiro, se houver.
3. Confirme “Abrir caixa”.

Essa abertura inicia a operação. Não é necessário um segundo “Iniciar dia”. Se
o trabalho passar de 0h, pedidos e despesas continuam vinculados ao mesmo caixa.

## 8. Pedidos

### Criar

1. Abra Pedidos e toque na ação de novo pedido.
2. Use busca e categorias para localizar produtos do cardápio.
3. Selecione vários produtos e ajuste suas quantidades.
4. Revise o resumo e crie o pedido.

O estoque e a quantidade do cardápio baixam ao adicionar o item. Se o item for
reduzido ou removido, a diferença retorna automaticamente.

### Finalizar

1. Abra o pedido e confira os itens.
2. Informe desconto, se houver.
3. Selecione Pix, cartão, dinheiro ou pagamento misto.
4. Em dinheiro, informe o recebido; o app calcula o troco.
5. Confira o resumo e confirme.

O app registra o método, mas não confirma pagamento junto ao banco ou maquininha.

### Cancelar ou estornar

- **Cancelar:** pedido ainda em andamento; devolve tudo ao estoque/cardápio.
- **Estornar:** pedido pago; preserva o original, devolve saldo e anula a receita.

Para corrigir venda paga, estorne e crie outro pedido.

## 9. Dashboard

O Início prioriza:

- caixa aberto/fechado;
- receita, custo, despesas e lucro;
- pedidos em andamento/finalizados;
- estoque baixo/esgotado;
- produtos mais vendidos;
- atalhos operacionais.

Pedidos em andamento aparecem na operação, mas não entram na receita. Puxe
para atualizar quando necessário.

## 10. Despesas

Em Mais → Despesas, informe tipo fixa/variável, descrição, valor e data. Uma
despesa após 0h pertence ao turno aberto. Ela reduz lucro, mas não altera a
quantidade física de dinheiro esperada no caixa.

## 11. Fechar o dia

1. Garanta que não existe pedido em andamento.
2. Abra Caixa → Encerrar dia.
3. Confira vendas, descontos, despesas, custo e formas de pagamento.
4. Conte o dinheiro físico e informe o valor.
5. Confira sobra ou falta.
6. Confirme o fechamento.

O fechamento salva uma fotografia do resultado, gera KPI/relatório, arquiva a
operação e encerra o cardápio correspondente.

## 12. Relatórios e previsão

Em Mais → Relatórios, filtre por dia, semana, mês e EC/M. Consulte receita,
custo vendido, despesas, lucro, desconto, pagamento, categoria e produtos.

A previsão de amanhã compara as quatro ocorrências anteriores do mesmo dia da
semana. Com menos de quatro, o app informa dados insuficientes.

## 13. Backup

1. Entre em Mais → Backup.
2. Exporte e compartilhe para armazenamento externo, Drive, WhatsApp ou outro
   destino oferecido pelo Android.
3. Para restaurar, escolha o pacote, confira data/schema/resumo e confirme.

A restauração substitui todos os dados. O app valida checksum e cria uma cópia
recuperável antes da troca.

## 14. Mensagens

- Aviso verde/temporário: ação concluída.
- Aviso amarelo: dado precisa de atenção.
- Campo em erro: corrija o texto mostrado abaixo dele.
- Confirmação modal: ação possui impacto em dinheiro, estoque ou dados.

Se aparecer `null`, SQL, “Failure” ou texto de exceção, registre tela e passos:
isso é defeito, não mensagem esperada.
