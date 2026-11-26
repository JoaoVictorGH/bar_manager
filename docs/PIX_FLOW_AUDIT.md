# Auditoria do Fluxo de Finalização de Pedidos via PIX

> **Data:** 26 de novembro de 2026  
> **Regra de Segurança:** Nenhuma linha de código de pagamento, API, banco ou regra de negócio foi alterada nesta investigação.

---

## 1. Fluxo Atual Verificado no Código

O Gestor Cezinha é **100% offline**. **Não existe** integração com gateway de pagamento, API bancária, geração de cobrança online ou webhooks.

1. **Checkout (`PedidoDetailPage._finalizarPedidoModerno`, `lib/features/pedidos/presentation/pages/pedido_detail_page.dart:1276`):**
   - Lê `pix_telefone`, `pix_cidade` e `nome_estabelecimento` via `configuracaoRepositoryProvider`.
   - Abre `showDialog<_PagamentoPedido>` com seleção de método (`Pix`, `Cartão`, `Dinheiro`, `Misto`), desconto e campos de valor.
2. **Geração do QR Code PIX (`lib/core/utils/pix_payload.dart:4`):**
   - `PixPayload.gerar(...)` monta localmente um **BR Code estático** (EMV) com chave telefone `+55...`, valor e `txid: 'PED${pedido.id}'`, calculando CRC16-CCITT.
   - A confirmação do recebimento é **manual** pelo operador.
3. **Persistência e Status (`PedidoRepositoryImpl.finalizarPedido`, `lib/features/pedidos/data/repositories/pedido_repository_impl.dart:432`):**
   - Executa em **transação única** (`_databaseService.db.transaction`).
   - Recalcula `totalBruto` no banco, valida desconto, valida soma líquida (`Pix + Cartão + Dinheiro - Troco == totalCalculado` em centavos via `Money`), valida `tipoPagamento == 'Pix'` (`receitaPix == totalCalculado`, `fontesUsadas == 1`, `troco == 0`) e atualiza o pedido para `finalizado`.

---

## 2. Resultado da Reprodução em Testes Automatizados

Executado `flutter test test/unit/pix_payload_test.dart test/unit/pedido_repository_test.dart test/integration/pedido_flow_test.dart --concurrency=1`:
- **23/23 testes passaram** (`All tests passed!`), cobrindo geração/validação de BR Code Pix, finalização, pagamento misto, desconto, troco, rollback e histórico.
- **Conclusão:** **Nenhuma falha foi reproduzida** na suíte automatizada atual de PIX e pedidos.

---

## 3. Riscos e Pontos de Atenção Identificados no Código

| Risco | Evidência no Código | Impacto |
|---|---|---|
| **Erro silencioso ao gerar QR Pix** | `pedido_detail_page.dart:1324-1332`: `try { pixPayload = PixPayload.gerar(...); } catch (_) {}` | Se `pix_telefone` estiver mal formatado ou inválido, o QR Code simplesmente não aparece sem explicar o motivo ao usuário. A finalização manual continua funcionando. |
| **Ausência de trava de duplo toque na UI** | `pedido_detail_page.dart:1711-1734`: não há flag `_isFinalizando` desabilitando o botão durante `await finalizarPedido(...)` | **Risco mitigado no banco:** `_getPedidoEmAndamento(id)` na transação bloqueia segunda finalização e lança `ValidationFailure`, mas pode exibir erro transitório se o usuário tocar duas vezes rápido. |
| **Gateway / Webhook / Duplicidade de pedido** | N/A (aplicativo offline) | **Inexistente:** não há cobrança assíncrona nem criação de pedido no checkout. |

---

## 4. Correção Recomendada (Para Tarefa Técnica Independente)

1. Exibir mensagem amigável quando `PixPayload.gerar` falhar (ex.: telefone Pix inválido nas configurações) em vez de `catch (_) {}`.
2. Adicionar estado `_isSubmitting` no diálogo/botão de finalização em `pedido_detail_page.dart` para evitar duplo disparo.
3. Adicionar teste de widget cobrindo finalização via PIX em `PedidoDetailPage` (com telefone válido e inválido).
