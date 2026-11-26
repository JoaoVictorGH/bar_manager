[← Back to language selector](README.md)

# Bar Manager — Gestor Cezinha

Offline Flutter app for costs, stock, menu, orders, cash register and reports of a nighttime operation.

## Start with the documentation

All technical and functional documentation is in `docs/`. Recommended reading:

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
- Android (main target) and Windows (development)

## Core features

- Categories and products
- Inputs, purchases and technical sheet by batch
- Physical stock of finished products
- Daily menu by operational date
- Orders, discount and payment (Pix, card, cash, mixed)
- Change, cancellation and auditable refund
- Cash register and operational day crossing midnight
- Expenses, dashboard, reports and exports
- Pix configuration by phone and QR Code with amount
- Shareable backup and full restore

## Development

```powershell
flutter pub get
dart analyze
.\tool\testar_app.cmd
flutter build apk --release
```

## Current status

- Local database `bar_manager_v1.db`, schema 16 and 22 tables
- 16 routes and bottom bar (Home, Orders, Menu, Cash, More)
- Clean static analysis
- 230 automated tests passing
- Operational robot with disposable SQLite implemented
- APK smoke robot on LDPlayer approved at 1080×2400/400; full operational filling still pending
