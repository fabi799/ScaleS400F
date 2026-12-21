# HANDOFF.md — Estado de Sesión y Continuidad

> Actualiza este documento al finalizar cada sesión de trabajo en Antigravity para que cualquier agente o nueva conversación retome el proyecto sin fricción.

## Estado Actual
- **Fase activa:** **`v1.0.6` PUBLICADA** (Medidas corporales semanales + copia completa exportable/restaurable en Windows + botón rápido `Exportar todo`)
- **Stack seleccionado:** Flutter `3.50.3` (Dart `3.14.3`) — Android (BLE real S400 + Health Connect + cliente LAN Sync) + Windows (Centro de Análisis + Servidor LAN Sync sin pila BLE)
- **Repositorio Git remoto:** `https://github.com/fabi799/ScaleS400F` (Público, licencia MIT, rama `main`)
- **Sincronización Móvil ↔ PC (ADR-005):** **Implementada Opción A — LAN Sync Wi-Fi "Plus"** (puerto fijo `41401`, UDP `41400` + IP cacheada + edición manual IP/puerto + QR, cifrado AEAD `AES-256-GCM` + anti-replay, límite HTTP 10 MB, merge determinista en transacción atómica única con cursor de servidor `-5 min` y reemplazo limpio de tags).
- **GitHub Actions CI/CD:** `.github/workflows/ci.yml` y `.github/workflows/release.yml` (con `concurrency`, firma Android configurada con los 4 GitHub Secrets y sufijo `-debug-signed` solo como fallback) activos y fijados a Flutter `3.50.3`.
- **Última actualización:** 2026-12-21 — Implementación de `v1.0.6` (`1.0.6+7`): tabla `body_tape_measurements` (`schemaVersion = 3`), sincronización LAN Sync, UI de medidas con `fl_chart`, y `FullBackupService` + botón rápido Windows `Exportar todo` (`Ctrl+Shift+E`).

## Completado Hasta Ahora
- [x] **Fase 0:** Auditoría de los 9 repositorios, especificación BLE S400, arquitectura, ADRs y gobernanza.
- [x] **Fase 1 (MVP Base):** SQLite `drift` WAL + backups rotativos, composición corporal + rangos saludables, analítica temporal, simulador de 12 meses, Dashboard S400, gráficas interactivas y CI verde.
- [x] **Fase 2 (Motor BLE S400):** Protocolo S400 en Dart puro (Pasivo `0xFE95 / 0x6E16` + GATT Mi Home v2 + MIoT `siid=9` de 33 campos), `AndroidBleS400Transport`, Modo Pesaje Rápido, Onboarding BLE y visor de logs sanitizados.
- [x] **Fase 3 (Migración, LAN Sync Wi-Fi "Plus", Exportación y Health Connect):** LAN Sync Wi-Fi "Plus" (`AES-256-GCM` + triple descubrimiento + QR), importadores Xiaomi/CSV/XLSX con backup automático previo, exportación `.xlsx` (2 hojas) / `.csv` y Android Health Connect (puente a Huawei Health).
- [x] **Fase 4 (Pulido Pro, Calendario, Comparador, Modo Invitado y Release Workflow):**
  - **Vista Calendario mensual (`CalendarHistoryView`):** cuadrícula mensual de 7 columnas con peso por día e inspector de detalle diario integrada en `HistoryScreen` (`Lista | Calendario | Comparador`).
  - **Comparador lado a lado (`ComparisonView` + `ComparisonEngine`):** comparación fecha vs fecha y mes vs mes (promedios excluyendo atípicos y eliminados) con deltas por métrica.
  - **Modo Invitado (`QuickWeighInScreen`):** pesaje puntual para terceros configurando sexo, altura y edad sin guardar datos en SQLite ni enviarlos a Health Connect.
  - **Personalización del Dashboard (`OverviewScreen` + `DashboardCustomizationNotifier`):** selector para ocultar/mostrar métricas y barra de progreso de objetivos.
  - **Atajos de teclado en Windows (`AppShell`):** `Ctrl+R` (LAN Sync), `Ctrl+E` (Exportación rápida Excel `.xlsx`), `Ctrl+I` (Importar/Exportar) y `Ctrl+N` (Pesaje rápido) con leyenda en `NavigationRail`.
  - **Comprobador manual de actualizaciones (`ReleaseUpdateChecker`):** consulta bajo demanda a GitHub Releases sin telemetría ni polling en segundo plano.
  - **Release Workflow (`.github/workflows/release.yml`) + firma condicional Android (`android/app/build.gradle.kts`):** genera APK firmado (o debug-signed si faltan secrets), ZIP portable Windows y `SHA256SUMS.txt`.
  - **65 tests en verde** (`dart format`, `flutter analyze --no-pub`, `flutter test`).

## Próximos Pasos Exactos (Post-`v1.0.6`)
1. Verificar en GitHub Actions que el release `v1.0.6` compila y publica `ScaleS400Local-android-1.0.6.apk` firmado y el ZIP portable Windows con `SHA256SUMS.txt` (y probar el autoactualizador in-app desde `v1.0.5` → `v1.0.6`).
2. *(En dispositivo físico Android con la báscula S400)* Configurar `MAC`, `ble_key` y `login_token` en **Ajustes → Onboarding BLE S400** y realizar la primera captura real + sincronización LAN con el PC Windows.
