# Mapa de Preservação Funcional

Este documento define os **contratos invioláveis** entre interface e domínio que devem permanecer 100% funcionais após a reconstrução visual.

---

## 1. Contratos Críticos por Fluxo

### 1.1 Categorias e Produtos
- **Identidade e unicidade:** Categoria tem nome único; Produto tem identidade `categoria + nome` e responsável financeiro fixo (`EC` ou `M`).
- **Inativação e reativação:** Registros usados em estoque, ficha, cardápio, pedido ou histórico nunca são apagados; são inativados. Tentar cadastrar duplicata inativa deve oferecer **"Reativar e editar"**.
- **Validação de formulário:** Campos obrigatórios sinalizados; ao salvar, valida tudo, rola e foca o primeiro campo inválido; campos monetários novos começam vazios (dica `0,00`) e selecionam todo o texto ao editar.
- **Criação contextual:** `ProdutoFormPage` permite criar/reativar categoria e retornar com ela selecionada.

### 1.2 Insumos, Compras e Ficha Técnica
- **Unidades e conversão:** Aceita `kg`, `g`, `l`, `ml`, `un`, `pacote` (`UnidadeConversor`). Compra futura, quantidade ≤ 0 ou valor ≤ 0 são bloqueados.
- **Custo do insumo e produto:** Custo atual do insumo vem da compra cronologicamente mais recente. Ficha técnica calcula:
  - `custo do lote = soma(qtd_insumo × custo_atual_unidade_base)`
  - `custo unitário = custo do lote ÷ rendimento do lote`
  - `preço sugerido = custo unitário × (1 + markup / 100)`
- **Proteção de preço:** O preço de venda **nunca** muda automaticamente; a UI exibe atual, sugerido e diferença para decisão humana.

### 1.3 Estoque e Lotes FIFO
- **Regra de ouro:** Saldo nunca pode ficar negativo. `saldo <= 0` = esgotado; `0 < saldo <= mínimo` = baixo (apenas para produtos ativos).
- **FIFO e rastreabilidade:** Saída de pedido consome lotes mais antigos primeiro (`alocacoes_lote_pedido`). Redução, remoção, cancelamento ou estorno devolve ao lote de origem **exatamente uma vez** na mesma transação.

### 1.4 Cardápio Diário
- **Unicidade e elegibilidade:** Máximo 1 cardápio por data operacional; apenas produto ativo com entrada em estoque é elegível; quantidade oferecida ≤ estoque atual.
- **Limite de venda:** Quantidade do cardápio diminui ao vender e retorna ao reduzir, remover, cancelar ou estornar. Item zerado permanece visível como **Esgotado**.
- **Cópia do último cardápio:** Abre prévia editável; nada é gravado até confirmar **"Salvar cardápio"**; usa preços atuais e limita quantidades ao estoque atual.

### 1.5 Pedidos, Pagamentos, Pix, Cancelamento e Estorno
- **Máquina de estados:** `em_andamento → finalizado → estornado` ou `em_andamento → cancelado`. Apenas `em_andamento` aceita edição de itens.
- **Snapshots:** Ao incluir item, congelar nome, categoria, `EC`/`M`, preço aplicado, custo FIFO e markup vigente. Total bruto é sempre recalculado no domínio/banco (nunca confiar em total enviado pela UI).
- **Desconto e pagamento:**
  - `total líquido = total bruto - desconto` (0 ≤ desconto ≤ bruto)
  - `pagamento líquido = Pix + cartão + dinheiro - troco` (deve cobrir `total líquido` dentro de `Money.normalize`)
  - Troco só existe quando há dinheiro e não pode exceder o dinheiro recebido.
- **Pix:** Usa telefone configurado (`PixPayload`) e `qr_flutter`; confirmação de recebimento é manual.
- **Cancelamento/Estorno:** Exigem confirmação modal informando impacto concreto (ex.: unidades devolvidas ao estoque) e preservam registro no histórico.

### 1.6 Caixa, Dia Operacional e Despesas
- **Sessão única:** Máximo 1 caixa `aberto`; data de abertura define a data operacional, inclusive após 0h.
- **Bloqueio de fechamento:** Não pode fechar caixa com pedido `em_andamento`.
- **Conferência:** `dinheiro esperado = saldo inicial + vendas líquidas em dinheiro`; `diferença = dinheiro contado - dinheiro esperado`. Despesas não reduzem dinheiro esperado do caixa, mas reduzem o lucro.
- **Fechamento transacional:** Grava caixa, fechamento, KPI, relatório e arquivamentos em transação única.

### 1.7 Dashboard, Relatórios e Previsão
- **Métricas:** `receita líquida` = pagamentos válidos de pedidos finalizados; `lucro = receita líquida - custo congelado vendido - despesas`; `ticket médio = receita líquida / pedidos finalizados`.
- **Previsão:** Média das 4 ocorrências anteriores do mesmo dia da semana (`PrevisaoDemandaService`); < 4 amostras exibe "dados insuficientes".
- **Exportação:** PDF e Excel via `RelatorioExportService`.

### 1.8 Backup, Configurações e Mensagens
- **Backup (`.gcz`):** Formato 1 com checksum SHA-256; aceita schema igual ou anterior (migra ao reabrir), bloqueia schema futuro, cria cópia de segurança antes de substituir e exige confirmação reforçada + `AppDatabaseReloadScope.reloadDatabase()`.
- **Mensagens:** Sucesso simples usa `AnimatedSnackBar` (2–3s); ações destrutivas/financeiras usam modal (`PremiumDialog`); erros passam por `userErrorMessage()` — **nunca** exibir `null`, SQL, stack trace ou `Exception` bruta.
- **Acessibilidade:** 320–430 dp, alvos ≥ 48 dp, escala de fonte até 150% (barra inferior limitada a 115% pelo sistema quando aplicável).
