[← Voltar ao seletor de idioma](README.md)

# Bar Manager — Gestor Cezinha

Aplicativo Flutter offline para custos, estoque, cardápio, pedidos, caixa e relatórios de uma operação noturna.

## Comece pela documentação

Toda a documentação técnica e funcional está em `docs/`. Leitura recomendada:

1. `docs/README.md`
2. `docs/VISAO_DO_PRODUTO.md`
3. `docs/REGRAS_DE_NEGOCIO.md`
4. `docs/ARQUITETURA_SISTEMA.md`
5. `docs/STATUS_E_ROADMAP.md`
6. `docs/AUTOMACAO_DE_TESTES.md`

## Stack

- Flutter/Dart (SDK ^3.7.2)
- Riverpod, GoRouter
- Drift/SQLite (offline)
- Android (alvo principal) e Windows (desenvolvimento)

## Características centrais

- Categorias e produtos
- Insumos, compras e ficha técnica por lote
- Estoque físico de produtos finais
- Cardápio diário por data operacional
- Pedidos, desconto e pagamento (Pix, cartão, dinheiro, misto)
- Troco, cancelamento e estorno auditável
- Caixa e dia operacional atravessando a meia-noite
- Despesas, dashboard, relatórios e exportações
- Configuração de Pix por telefone e QR Code com valor
- Backup compartilhável e restauração integral

## Desenvolvimento

```powershell
flutter pub get
dart analyze
.\tool\testar_app.cmd
flutter build apk --release
```

## Estado atual

- Banco local `bar_manager_v1.db`, schema 16 e 22 tabelas
- 16 rotas e barra inferior (Início, Pedidos, Cardápio, Caixa, Mais)
- Análise estática limpa
- 230 testes automatizados aprovados
- Robô operacional com SQLite descartável implementado
- Smoke robot da APK no LDPlayer aprovado em 1080×2400/400; preenchimento operacional completo ainda pendente
