[← Volver al selector de idioma](README.md)

# Bar Manager — Gestor Cezinha

Aplicación Flutter offline para costos, stock, menú, pedidos, caja e informes de una operación nocturna.

## Comience con la documentación

Toda la documentación técnica y funcional está en `docs/`. Lectura recomendada:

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
- Android (objetivo principal) y Windows (desarrollo)

## Características centrales

- Categorías y productos
- Insumos, compras y ficha técnica por lote
- Stock físico de productos terminados
- Menú diario por fecha operativa
- Pedidos, descuento y pago (Pix, tarjeta, efectivo, mixto)
- Cambio, cancelación y reembolso auditable
- Caja y día operativo que atraviesa la medianoche
- Gastos, dashboard, informes y exportaciones
- Configuración de Pix por teléfono y QR Code con monto
- Copia de seguridad compartible y restauración completa

## Desarrollo

```powershell
flutter pub get
dart analyze
.\tool\testar_app.cmd
flutter build apk --release
```

## Estado actual

- Base de datos local `bar_manager_v1.db`, schema 16 y 22 tablas
- 16 rutas y barra inferior (Inicio, Pedidos, Menú, Caja, Más)
- Análisis estático limpio
- 230 pruebas automatizadas aprobadas
- Robot operativo con SQLite descartable implementado
- Smoke robot del APK en LDPlayer aprobado en 1080×2400/400; llenado operativo completo aún pendiente
