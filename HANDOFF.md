# HANDOFF.md — Estado de Sesión y Continuidad

> Actualiza este documento al finalizar cada sesión de trabajo en Antigravity para que cualquier agente o nueva conversación retome el proyecto sin fricción.

## Estado Actual
- **Fase activa:** Fase 2 **COMPLETADA** — Listo para iniciar la **Fase 3 (Importadores de Histórico, LAN Sync Wi-Fi "Plus" y Health Connect)**
- **Stack seleccionado:** Flutter `3.50.3` (Dart `3.14.3`) — Android (BLE real S400 + Modo Pesaje Rápido + Health Connect en Fase 3) + Windows (Centro de Análisis + Servidor LAN Sync sin pila BLE)
- **Repositorio Git remoto:** `https://github.com/fabi799/ScaleS400F` (Público, licencia MIT, rama `main`)
- **Sincronización Móvil ↔ PC (ADR-005):** **Confirmada Opción A — LAN Sync Wi-Fi "Plus"** (lista para implementar en Fase 3).
- **GitHub Actions CI/CD:** `.github/workflows/ci.yml` activo y fijado a Flutter `3.50.3` (`analyze-and-test`, `build-android`, `build-windows`).
- **Última actualización:** 2026-12-20 — Cierre de Fase 2 (Motor BLE Xiaomi S400 en Android)

## Completado Hasta Ahora
- [x] **Fase 0:** Auditoría de los 9 repositorios en `repos_referencia/`, especificación BLE S400, arquitectura, ADRs y gobernanza.
- [x] **Fase 1 (MVP Base):** SQLite `drift` WAL + backups rotativos, composición corporal + rangos saludables, analítica temporal, simulador de 12 meses, Dashboard S400, gráficas interactivas y CI verde.
- [x] **Fase 2 (Motor BLE Xiaomi S400 en Android):**
  - Protocolo BLE S400 completo en **Dart puro** (`lib/domain/ble_protocol/`) verificado con **14 tests unitarios dedicados** (25 tests totales en verde):
    - Criptografía (`pointycastle`): `HKDF-SHA256`, `HMAC-SHA256`, `AES-128-CCM` (tag 4B, nonce 12B).
    - Nivel 1 Pasivo: decodificador MiBeacon `0xFE95` / `0x6E16` (`impedance_50khz_ohm` y `impedance_250khz_ohm`, FC) + `PassiveS400Accumulator`.
    - Nivel 2 GATT Mi Home v2: ensamblador multipaquete `CmtpParcelAssembler`, handshake `S400GattSession`, tramas Live/Final y MIoT `siid=9` (33 campos nativos, sin enviar `siid=9, aiid=2`).
    - Deduplicación inteligente (`MeasurementDeduplicator`) con prioridad de riqueza (`bleGattOffline > bleGattLive > blePassive > imported > manual > mock`).
  - `AndroidBleS400Transport` aislado en `lib/platform/ble_android/` (máquina de estados BLE explícita, permisos Android 12+ en `AndroidManifest.xml`, modos **After-Weigh-In + Pasivo**, **Live GATT** y **Solo Pasivo**, backoff exponencial y cierre GATT en `finally`).
  - Almacenamiento seguro (`flutter_secure_storage`), captura global de errores + logger sanitizado (`DiagnosticLogger`).
  - UI de **Modo Pesaje Rápido** (`QuickWeighInScreen`), **Onboarding BLE paso a paso** (`BleOnboardingScreen`) y **Visor de logs sanitizados** (`DiagnosticLogsScreen`).

## Bloqueos o Decisiones Pendientes (Para Fase 3)
1. *(Opcional para ajustar parser Xiaomi con datos reales)* Colocar tu exportación RGPD de Xiaomi Smart Home en `exports/` (excluida de Git). No bloquea implementar el importador Xiaomi/CSV/XLSX con fixtures sintéticos.
2. *(Para probar BLE real en tu teléfono Android)* Extraer `MAC`, `ble_key` (32 hex) y `login_token` (24 hex) con `Xiaomi-cloud-tokens-extractor` tras exportar el histórico, eliminar la S400 de Xiaomi Home **sin factory reset** e introducir las credenciales en Ajustes → Onboarding BLE.

## Próximos Pasos Exactos (Siguiente Sesión — Arranque de Fase 3)
1. Implementar `HistoryImporter`: importador Xiaomi Smart Home / Mi Fitness / Zepp Life (`.csv`/`.json`), importador universal `.csv`/`.xlsx` (decimales `,`/`.`), lectura puntual Health Connect (Android), vista previa y backup automático SQLite previo.
2. Implementar motor de **merge determinista**, `sync_outbox` y **LAN Sync Wi-Fi "Plus"** (ADR-005): servidor HTTP Windows en puerto fijo `41401`, triple descubrimiento (mDNS + UDP `41400` + IP cacheada/QR), cifrado AEAD `AES-256-GCM` + anti-replay y `POST /sync` incremental por cursor.
3. Implementar exportación en 1 clic a **Excel (`.xlsx`)** (con resumen mensual) y **`.csv`**.
4. Implementar escritura automática en **Android Health Connect** (`ExternalHealthGateway`) con guía de puente a Huawei Health vía Health Sync.
