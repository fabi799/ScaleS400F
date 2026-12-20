# HANDOFF.md — Estado de Sesión y Continuidad

> Actualiza este documento al finalizar cada sesión de trabajo en Antigravity para que cualquier agente o nueva conversación retome el proyecto sin fricción.

## Estado Actual
- **Fase activa:** Fase 1 **COMPLETADA** — Listo para iniciar la **Fase 2 (Motor BLE Xiaomi S400 en Android)**
- **Stack seleccionado:** Flutter `3.50.3` (Dart `3.14.3`) — Android (BLE en Fase 2 + Health Connect en Fase 3 + App móvil) + Windows (Centro de Análisis + Servidor LAN Sync sin pila BLE)
- **Repositorio Git remoto:** `https://github.com/fabi799/ScaleS400F` (Público, licencia MIT, rama `main`)
- **Sincronización Móvil ↔ PC (ADR-005):** **Confirmada Opción A — LAN Sync Wi-Fi "Plus"** (se implementa en Fase 3).
- **GitHub Actions CI/CD:** `.github/workflows/ci.yml` activo y fijado a Flutter `3.50.3` (`analyze-and-test`, `build-android`, `build-windows`). `release.yml` se activará en Fase 4 con las correcciones documentadas en `docs/GITHUB_ACTIONS.md`.
- **Entorno local (Windows):** Git `2.56.1`, Flutter `3.50.3` instalado en `C:\src\flutter` (añadido a `PATH` de usuario), `Visual Studio Build Tools 2022 17.14.45` verificado. *(Nota: si Windows tiene el Modo de Desarrollador desactivado, habilitarlo en Configuración para compilar plugins en local; GitHub Actions compila Windows y Android automáticamente).*
- **Última actualización:** 2026-12-20 — Cierre de Fase 1 (MVP Base)

## Completado Hasta Ahora
- [x] **Fase 0:** Auditoría de los 9 repositorios en `repos_referencia/`, especificación BLE S400, arquitectura, ADRs y gobernanza.
- [x] **Setup GitHub & Entorno:** Repositorio público `https://github.com/fabi799/ScaleS400F`, licencia MIT, Flutter `3.50.3` instalado en `C:\src\flutter` y `.github/workflows/ci.yml` activado.
- [x] **Fase 1 (MVP Base):**
  - Esqueleto Flutter `android` + `windows` con `ScaleTransport` desacoplado (`DesktopNoBleTransport` + `MockScaleTransport`, cero dependencias BLE nativas).
  - SQLite local-first vía `drift` en modo `WAL` (`app_database.dart` + `app_database.g.dart`), índices, `MeasurementRepository` y `DatabaseBackupService` (`VACUUM INTO` con rotación de 6 copias).
  - Motor de composición corporal limpio en Dart puro (`BodyCompositionCalculator`) + evaluador personalizado de rangos saludables (`HealthyRangeEvaluator`).
  - Motor de analítica temporal (`AnalyticsEngine`): SMA 7d, deltas, racha, ritmo semanal, ventanas `7D/30D/90D/6M/1A/Todo`, calendario navegable `Semana/Mes/Año`, estadísticas y downsampling.
  - Simulador de 12 meses + sesión de pesaje simulado en vivo (`MockScaleTransport` + `SimulatedWeighInDialog`).
  - UI Material 3 responsiva (Dark/Light, `tabularFigures`, sidebar multipanel en Windows y barra inferior en Android): Dashboard Hoy con las 18 métricas S400, detalle individual con barra de rangos saludables, Gráficas interactivas (`fl_chart`), Historial con filtros/manual/atípico/Undo y Ajustes.
  - Sanitizador automático de logs (`sanitizeLogMessage`) y 11 tests unitarios/widget en verde (`dart format`, `flutter analyze --fatal-infos`, `flutter test --coverage`).

## Bloqueos o Decisiones Pendientes (Antes de Fase 2)
1. *(Para probar BLE real en Fase 2)* Extraer `MAC`, `login_token` (24 hex) y `ble_key` (32 hex) con `Xiaomi-cloud-tokens-extractor` tras exportar el histórico de Xiaomi Smart Home, y eliminar la báscula de Xiaomi Home **sin factory reset**.
2. *(Opcional en local Windows)* Activar el **Modo de Desarrollador** de Windows si se desea ejecutar `flutter run -d windows` / `flutter build windows --release` localmente con plugins Flutter.
3. *(Para Fase 3)* Guardar el archivo histórico exportado desde Xiaomi Smart Home en `exports/`.

## Próximos Pasos Exactos (Siguiente Sesión — Arranque de Fase 2)
1. Implementar en **Dart puro** (`lib/domain/ble_protocol/`) con tests unitarios en verde antes de tocar UI:
   - Nivel 1: Descifrado MiBeacon `0xFE95` (AES-128-CCM) y parser del objeto `0x6E16` (`impedance_50khz_ohm` / `impedance_250khz_ohm` / FC).
   - Nivel 2: Handshake GATT Mi Home v2 (`HKDF-SHA256`, `HMAC-SHA256`, `AES-128-CCM`), ensamblador multipaquete CMTP/VEND1A, tramas Live/Final y MIoT `siid=9` (33 campos nativos).
2. Implementar `AndroidBleS400Transport` (solo Android, detrás de `ScaleTransport` sin romper Windows), máquina de estados BLE, permisos Android 12+, Modo Pesaje Rápido, Onboarding BLE y visor de logs sanitizados.
