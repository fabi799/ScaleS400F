# HANDOFF.md — Estado de Sesión y Continuidad

> Actualiza este documento al finalizar cada sesión de trabajo en Antigravity para que cualquier agente o nueva conversación retome el proyecto sin fricción.

## Estado Actual
- **Fase activa:** Fase 3 **COMPLETADA** — Listo para iniciar la **Fase 4 (Pulido Pro, Calendario Mensual, Comparador, Modo Invitado y `release.yml`)**
- **Stack seleccionado:** Flutter `3.50.3` (Dart `3.14.3`) — Android (BLE real S400 + Health Connect + cliente LAN Sync) + Windows (Centro de Análisis + Servidor LAN Sync sin pila BLE)
- **Repositorio Git remoto:** `https://github.com/fabi799/ScaleS400F` (Público, licencia MIT, rama `main`)
- **Sincronización Móvil ↔ PC (ADR-005):** **Implementada Opción A — LAN Sync Wi-Fi "Plus"** (puerto fijo `41401`, triple descubrimiento IP cacheada + UDP `41400` + mDNS, QR de emparejamiento, cifrado AEAD `AES-256-GCM` + anti-replay, merge determinista atómico).
- **GitHub Actions CI/CD:** `.github/workflows/ci.yml` activo y fijado a Flutter `3.50.3`. `release.yml` se activará en Fase 4 con las correcciones de `docs/GITHUB_ACTIONS.md`.
- **Última actualización:** 2026-12-20 — Cierre de Fase 3 (Importadores, LAN Sync, Exportación y Health Connect)

## Completado Hasta Ahora
- [x] **Fase 0:** Auditoría de los 9 repositorios, especificación BLE S400, arquitectura, ADRs y gobernanza.
- [x] **Fase 1 (MVP Base):** SQLite `drift` WAL + backups rotativos, composición corporal + rangos saludables, analítica temporal, simulador de 12 meses, Dashboard S400, gráficas interactivas y CI verde.
- [x] **Fase 2 (Motor BLE S400):** Protocolo S400 en Dart puro (Pasivo `0xFE95 / 0x6E16` + GATT Mi Home v2 + MIoT `siid=9` de 33 campos), `AndroidBleS400Transport`, Modo Pesaje Rápido, Onboarding BLE y visor de logs sanitizados.
- [x] **Fase 3 (Migración, LAN Sync Wi-Fi "Plus", Exportación y Health Connect):**
  - **LAN Sync Wi-Fi "Plus" (ADR-005):** `LanSyncCrypto` (`AES-256-GCM` + `HKDF-SHA256` + anti-replay `±5 min` + nonces), `DeterministicMergeEngine` (LWW `(updatedAtUtc, sourceDeviceId)` + tombstones *soft delete* + dedup semántica), `LanSyncServer` (Windows HTTP `41401` + UDP Broadcast `41400` + QR `scales400sync://pair`) y `LanSyncClient` (triple descubrimiento + `POST /sync` incremental + drenaje de `sync_outbox`).
  - **Importadores (`HistoryImporter`):** `XiaomiExportImporter` (`.csv` / `.json` RGPD), `UniversalSpreadsheetImporter` (`.csv` `;`/`,` europeo y `.xlsx` + plantilla descargable) y `ImportOrchestrator` (vista previa + backup automático SQLite previo + sin re-subir histórico antiguo a Health Connect).
  - **Exportador 1-clic (`DataExporter`):** Excel `.xlsx` con 2 hojas (**`Mediciones`** y **`Resumen Mensual`**) y `.csv` UTF-8 con BOM.
  - **Android Health Connect (`ExternalHealthGateway`):** `HealthConnectGateway` (Android-only, `minSdk = 26`, escritura vía `sync_outbox` y lectura puntual histórica) + `NoopHealthGateway` en Windows + guía integrada de puente a **Huawei Health** vía Health Sync.
  - **33 tests en verde** (incluyendo prueba loopback real cliente ↔ servidor sobre `127.0.0.1` con 2 bases SQLite en memoria y cifrado `AES-256-GCM`).

## Bloqueos o Decisiones Pendientes (Para Fase 4)
1. *(Para APK firmado en GitHub Releases de Fase 4)* Configurar los 4 GitHub Repository Secrets (`ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`) siguiendo `docs/GITHUB_ACTIONS.md`.

## Próximos Pasos Exactos (Siguiente Sesión — Arranque de Fase 4)
1. Implementar **Vista Calendario mensual**, **Comparador lado a lado** (fechas o meses), **Modo Invitado**, atajos de teclado en Windows (`Ctrl+R`, `Ctrl+E`, `Ctrl+I`) y personalización del Dashboard.
2. Activar `.github/workflows/release.yml` aplicando las 3 correcciones de auditoría de `docs/GITHUB_ACTIONS.md` (`RELEASE_VERSION`, mínimo privilegio `permissions`, comprobación `ANDROID_KEYSTORE_BASE64` en bash).
3. QA final de estabilidad y preparación del primer tag `v1.0.0`.
