# Changelog

Todos los cambios relevantes de **ScaleS400 Local** se documentan en este archivo siguiendo el formato [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/) y versionado semántico ([SemVer](https://semver.org/)).

## [Unreleased]

## [1.0.6] - 2026-12-21

### Added
- **Medidas corporales semanales (`body_tape_measurements`, esquema Drift `v3`):**
  - Nueva tabla `body_tape_measurements` (`chest_cm`, `waist_cm`, `hips_cm`, `thigh_cm`, `note`, `updated_at_utc`, `deleted_at_utc`) con migración automática segura `v2 → v3` en `AppDatabase`.
  - Sincronización bidireccional en **LAN Sync Wi-Fi "Plus"** (`SyncBundle` + `DeterministicMergeEngine` con LWW + *soft delete* + reconciliación de perfil).
  - Nueva pestaña **Medidas** en `HistoryScreen` (`Lista | Calendario | Comparador | Medidas`) con tarjetas de último valor y delta respecto al anterior (`AppTextStyles.numeric`), gráfica de evolución interactiva (`fl_chart`), historial con edición/borrado con deshacer y recordatorio discreto a partir de 7 días sin registros (también accesible desde `OverviewScreen`).
- **Exportación e importación de copia completa de datos (`FullBackupService`):**
  - Botón rápido **"Exportar todo"** en la barra lateral de escritorio Windows (`AppShell`) + atajo `Ctrl+Shift+E`, permitiendo exportar en 1 clic copia restaurable **`.sqlite`** (`VACUUM INTO`) o **`.json`** portable (perfiles, pesajes, etiquetas, medidas corporales y ajustes no sensibles; nunca incluye claves BLE ni secretos de `flutter_secure_storage`) con botón **"Abrir carpeta"** tras guardar.
  - Importación y restauración completa (`.sqlite` / `.db` / `.json`) desde `ImportExportScreen` y `SettingsScreen` sin duplicar registros y creando siempre un backup de seguridad automático previo.
- Nuevos tests unitarios de CRUD + migración Drift `v2 → v3`, merge LWW de medidas corporales, LAN Sync loopback y exportación/restauración completa `.json`/`.sqlite`.

## [1.0.5] - 2026-12-21

### Added
- **Autoactualizador in-app para Android y Windows (`ReleaseUpdateChecker` + `ReleaseUpdateInstaller`):**
  - Detección automática del binario correspondiente en GitHub Releases (APK firmado en Android, ZIP portable en Windows) y de `SHA256SUMS.txt`.
  - Descarga en streaming con barra de progreso en tiempo real, validación estricta de hosts oficiales de GitHub sobre HTTPS y verificación automática de integridad **SHA-256** antes de instalar.
  - **Android:** instalación directa desde la app mediante `FileProvider` dedicado (`${applicationId}.update_fileprovider`) + `REQUEST_INSTALL_PACKAGES` en `MainActivity.kt` (si falta el permiso de orígenes desconocidos, abre Ajustes y conserva el APK ya descargado para instalar con un toque).
  - **Windows:** cierre limpio de SQLite, script PowerShell oculto que extrae el ZIP sobre la carpeta portable y relanza automáticamente la app (con fallback al Explorador si la carpeta es de solo lectura).
  - Diálogo interactivo en **Ajustes → Buscar actualizaciones** y 5 nuevos tests unitarios (**60 tests en verde**).

## [1.0.4] - 2026-12-21

### Fixed
- **UI Android (`LanSyncScreen`):** Reemplazado el `ListTile` con 4 acciones en `trailing` de la sección *Dispositivos emparejados* por una tarjeta responsive en dos filas (cabecera con icono + nombre completo + IP/última sync arriba, botones en `Wrap` debajo) para evitar que el nombre del PC se muestre letra a letra en vertical en pantallas móviles estrechas.
- Envuelto el título *Sincronizar con PC (Cliente LAN)* en `Expanded` para evitar desbordamientos horizontales en móvil.
- Añadido test de regresión en ancho móvil (`360×800`) en `test/sync/lan_sync_screen_test.dart` (**55 tests en verde**).

## [1.0.3] - 2026-12-21

### Fixed (Remediación de Auditoría Técnica)
- **BLE Android real (`C-01`, `C-02`, `A-03`, `M-01`):**
  - `_runAfterWeighInSession()` ahora guarda el primer `frameCounter` solo como línea base (`AfterWeighInTriggerTracker`), evitando conexiones GATT prematuras ante paquetes idle, separa el pesaje actual por ventana `±120 s` y persiste los registros offline adicionales vía `upsertWithDeduplication()`.
  - `AndroidBleS400Transport.finalizeWeighIn()` recalcula la composición corporal con el perfil del invitado (`isGuest` / `userId` distinto) en lugar de devolver la evaluación del propietario.
  - Verificación real de API level Android (`MainActivity.kt` `MethodChannel` → `Build.VERSION.SDK_INT`) para exigir `BLUETOOTH_SCAN`/`BLUETOOTH_CONNECT` en Android 12+ sin fallback a ubicación; preservación de `ScaleConnectionState.error` en `finally`; cancelación inmediata de `Completer`/`_AsyncQueue` en `stop()`/`dispose()` y escucha de desconexión GATT (`device.connectionState`).
  - `MiBeaconS400Parser` clasifica `impRaw` como 250 kHz cuando `mass == 0 && impRaw > 0` incluso si la trama incluye frecuencia cardíaca.
- **LAN Sync Wi-Fi e integridad SQLite (`A-01`, `A-02`, `A-06`, `A-07`, `M-03`):**
  - `POST /sync` ejecuta lectura, merge determinista, escritura y actualización de peer dentro de una única transacción SQLite atómica (`executeAtomicServerSync` / `executeAtomicClientSync`), reemplaza `measurement_tags` por `measurementUuid` (sin resurrección de tags borrados), actualiza `updatedAtUtc` al reconciliar perfiles primarios, devuelve `serverCursorUtc` con margen de `-5 min`, protege `deviceId` cortos y preserva `pairedAtUtc`.
  - Límite de 10 MB en `POST /sync` (`HTTP 413`), validación de `nonce.length == 12` y Base64 devolviendo `HTTP 400/401` (nunca 500), `android:allowBackup="false"` en `AndroidManifest.xml`, y redacción de URIs `scales400sync://pair?data=...` y claves Base64 en `LogSanitizer`.
  - Edición manual de IP/puerto de peers emparejados en `LanSyncScreen`, restauración validada de backups SQLite (`DatabaseBackupService.restoreBackup` + UI en `SettingsScreen`), y aborto seguro de `ImportOrchestrator.commitImport()` si el backup previo falla.
- **Aislamiento Windows, Analítica, Persistencia, UI y CI/CD (`C-03`, `A-04`, `A-10`, `A-11`, `M-02`, `M-04`, `M-06`, `M-07`):**
  - Tabla `app_settings` (`schemaVersion = 2` con migración `onUpgrade`) para persistir `simulatorEnabled` (por defecto `false` en Windows → `DesktopNoBleTransport`), `healthAutoSyncEnabled` y `dashboardCustomization`; `widget_test.dart` aislado de `FlutterBluePlus`.
  - Corrección de `deltaVsYesterday` (día calendario anterior real) y `_computeStreakDays()` (devuelve `0` si la racha está rota) en `AnalyticsEngine`; filtrado de outliers en `MetricDetailSheet`; scroll en `QuickWeighInScreen`; `bodyScore` óptimo hasta `100`; soporte para limpiar `targetWeightKg`/`targetFatPercent` en Ajustes.
  - Añadido `THIRD_PARTY_NOTICES.md` con atribuciones Apache-2.0 (`ha-xiaomi-s400`, `xiaomi-s400-live`, `xiaomi-ble`) y `concurrency` + sufijo `-debug-signed` en `.github/workflows/release.yml`.

## [1.0.2] - 2026-12-21

### Fixed
- **Sincronización y actualización del perfil de usuario Android ↔ PC:**
  - UUID canónico compartido (`scales400-primary-profile`) para nuevas instalaciones y **reconciliación automática** en `MeasurementRepository.applySyncMergeTransaction` para instalaciones existentes que tenían UUIDs distintos en PC y Android (elige el perfil personalizado más reciente, reasigna todas las mediciones al perfil ganador y marca el duplicado por defecto como borrado).
  - `watchPrimaryProfile()` ordena por `updatedAtUtc DESC` y `LanSyncClient`/`LanSyncServer` envían siempre los perfiles completos en cada sync.
  - `SettingsScreen` refresca reactivamente todos los campos del perfil al recibir cambios por LAN Sync (usando firma `uuid@updatedAtUtc`) y añade selector de **Fecha de nacimiento**.
  - El Dashboard Hoy muestra el nombre del perfil activo en la cabecera del último pesaje.

### Added
- **8 temas visuales originales (4 oscuros y 4 claros)** en `AppThemePreset`, persistidos entre sesiones y seleccionables desde el menú **Ajustes → Tema visual**:
  - *Oscuros:* **Instrumento S400**, **Gruvbox Studio**, **Nord Fjord**, **Espresso & Latón**.
  - *Claros:* **Braun 1968** (Dieter Rams), **Wabi-Sabi Kyoto** (Japandi), **Swiss Monolith** (Estilo Internacional Suizo), **Editorial Monocle** (prensa impresa).
- Las gráficas de `ChartsScreen` adoptan dinámicamente los colores primario/secundario del tema elegido.
- 3 nuevos tests unitarios (`lan_sync_loopback_test.dart` reconciliación de perfil + `app_theme_test.dart`, **43 tests en verde**).

## [1.0.1] - 2026-12-21

### Fixed
- **Separación estricta entre datos de simulación y datos reales:**
  - Al desactivar `Modo Simulador Xiaomi S400`, los datos simulados (`Simulador`) se ocultan inmediatamente de Dashboard, Gráficas, Calendario, Comparador e Historial.
  - Se elimina el sembrado automático de 12 meses de datos demo al arrancar la app vacía (ahora solo se cargan bajo demanda desde **Ajustes → Cargar 12 meses demo**).
  - Nuevo botón **Eliminar datos de simulación** en Ajustes (`MeasurementRepository.deleteMockHistory`) para borrar permanentemente los registros `mock` sin tocar datos reales de báscula, importados ni manuales.
  - `getAllMeasurementsForSync` excluye siempre los registros `mock` para que nunca se sincronicen entre Android y Windows.
- **Origen visible en cada medición:** `_HistoryRowCard` muestra un `Chip` identificativo de origen (`BLE GATT Live`, `Backfill S400`, `Importado`, `Manual`, `Simulador`) y filtros rápidos por origen en Historial.
- **Pulido Android BLE:** suscripción únicamente a las 6 características del servicio Xiaomi `0xFE95`, respeto de `writeWithoutResponse`, `continuousUpdates: true` + `AndroidScanMode.lowLatency` en escaneo pasivo, y reinicio automático de captura al volver de `Onboarding BLE`.

## [1.0.0] - 2026-12-21

### Added (Fase 4 — Pulido Pro, Calendario Mensual, Comparador, Modo Invitado y Release Workflow)
- **Vista Calendario mensual (`CalendarHistoryView`):** cuadrícula mensual de 7 columnas integrada en `HistoryScreen` (`Lista | Calendario | Comparador`) con peso medio por día e inspector diario.
- **Comparador lado a lado (`ComparisonView` + `ComparisonEngine`):** comparación de dos fechas/pesajes concretos o dos meses completos (promedios limpios excluyendo atípicos y eliminados) con deltas de todas las métricas.
- **Modo Invitado (`QuickWeighInScreen`):** pesaje puntual para terceros con perfil temporal (sexo, altura, edad) y resumen en diálogo sin persistencia en SQLite ni subida a Health Connect.
- **Personalización del Dashboard (`OverviewScreen` + `DashboardCustomizationNotifier`):** hoja de configuración para mostrar/ocultar métricas y la barra de objetivos del Dashboard Hoy.
- **Atajos de teclado en Windows (`AppShell`):** `Ctrl+R` (LAN Sync), `Ctrl+E` (Exportación rápida Excel `.xlsx`), `Ctrl+I` (Importar/Exportar) y `Ctrl+N` (Pesaje rápido) con leyenda integrada en `NavigationRail`.
- **Comprobador manual de actualizaciones (`ReleaseUpdateChecker`):** botón bajo demanda en Ajustes para consultar nuevas versiones en GitHub Releases (`fabi799/ScaleS400F`) sin telemetría ni procesos en segundo plano.
- **Release automatizado (`.github/workflows/release.yml` + `android/app/build.gradle.kts`):** activación del workflow de releases con Flutter `3.50.3`, correcciones de auditoría (`RELEASE_VERSION`, mínimo privilegio `permissions`, comprobación `ANDROID_KEYSTORE_BASE64`), firma condicional con `key.properties` (fallback a debug) y generación de `SHA256SUMS.txt`.
- 6 nuevos tests unitarios (`comparison_engine_test.dart` y `release_update_checker_test.dart`, **39 tests totales en verde**).

### Added (Fase 3 — Importadores, LAN Sync Wi-Fi "Plus", Exportación y Health Connect)
- **LAN Sync Wi-Fi "Plus" (ADR-005):** `LanSyncCrypto` (cifrado AEAD `AES-256-GCM` + `HKDF-SHA256` + anti-replay), `DeterministicMergeEngine` (LWW + *soft deletes* + dedup semántica), `LanSyncServer` (Windows HTTP puerto `41401` + UDP `41400` + QR), `LanSyncClient` (triple descubrimiento IP cacheada + UDP + mDNS + `POST /sync` incremental), `LanSyncScreen` y `QrPairingScannerScreen`.
- **Importadores de histórico (`HistoryImporter`):** `XiaomiExportImporter` (`.csv` / `.json`), `UniversalSpreadsheetImporter` (`.csv` europeo `;`/`,` y `.xlsx` + plantilla descargable), `ImportOrchestrator` con previsualización y backup SQLite automático previo.
- **Exportación en 1 clic (`DataExporter`):** libro Excel `.xlsx` con 2 hojas (`Mediciones` y `Resumen Mensual`) y `.csv` UTF-8 con BOM (`ImportExportScreen`).
- **Android Health Connect (`ExternalHealthGateway`):** `HealthConnectGateway` (Android `minSdk = 26`, permisos y rationale en `AndroidManifest.xml`, escritura vía `sync_outbox` y lectura puntual), `NoopHealthGateway` en Windows y `HealthConnectScreen` con guía de puente a Huawei Health vía Health Sync.
- 8 nuevos tests (33 tests totales en verde), incluyendo test loopback real cliente ↔ servidor sobre `127.0.0.1` con cifrado AEAD y export/re-import `.xlsx`.

### Added (Fase 2 — Motor BLE Xiaomi S400 en Android)
- Capa criptográfica y de protocolo S400 en **Dart puro** (`lib/domain/ble_protocol/`): `S400Crypto` (`HKDF-SHA256`, `HMAC-SHA256`, `AES-128-CCM` 4B tag), `MiBeaconS400Parser` (`0xFE95` / `0x6E16` dual `50 kHz` / `250 kHz`), `MiotProtocol` + `S400StoredRecord` (33 campos nativos `fw 2.1.1_0006`), `S400GattSession` (handshake Mi Home v2, CMTP live/final y backfill offline sin borrado) y `MeasurementDeduplicator`.
- `AndroidBleS400Transport` aislado en `lib/platform/ble_android/` con máquina de estados BLE explícita, permisos Android 12+ (`AndroidManifest.xml`), modos *After-Weigh-In + Pasivo*, *Live GATT* y *Solo Pasivo*, backoff exponencial y limpieza GATT en `finally`.
- Almacenamiento seguro de credenciales (`flutter_secure_storage`), captura global de errores y `DiagnosticLogger` con sanitización automática.
- Pantallas de **Modo Pesaje Rápido** (`QuickWeighInScreen`), **Onboarding BLE** (`BleOnboardingScreen`) y **Visor de logs sanitizados** (`DiagnosticLogsScreen`).
- 14 nuevos tests unitarios del protocolo BLE (25 tests totales en verde).

### Added (Fase 1 — MVP Base, Entorno y CI)
- Repositorio público `https://github.com/fabi799/ScaleS400F` con licencia MIT y workflow `.github/workflows/ci.yml` fijado a Flutter `3.50.3` (`analyze-and-test`, `build-android`, `build-windows`).
- Proyecto Flutter multiplataforma (`android` + `windows`) con `ScaleTransport` desacoplado (`MockScaleTransport` + `DesktopNoBleTransport`, cero dependencias BLE nativas en Windows).
- Persistencia local-first en SQLite (`drift` WAL) con tablas `UserProfiles`, `Measurements`, `MeasurementTags`, `SyncPeers`, `SyncOutbox` y `DiagnosticLogs`, más `DatabaseBackupService` rotativo (`VACUUM INTO`).
- Motor de composición corporal (`BodyCompositionCalculator`) + evaluador de rangos saludables personalizados (`HealthyRangeEvaluator`).
- Motor de analítica temporal (`AnalyticsEngine`): SMA 7d, ventanas `7D/30D/90D/6M/1A/Todo`, calendario navegable `Semana/Mes/Año`, estadísticas y downsampling.
- UI Material 3 responsiva (Dark/Light, `tabularFigures`): Dashboard Hoy con las 18 métricas S400, detalle individual con barra de rangos saludables, gráficas interactivas `fl_chart`, historial con filtros/manual/Undo, pesaje simulado en vivo y Ajustes.
- Sanitizador de logs (`sanitizeLogMessage`) y suite inicial de 11 tests unitarios y de widget en verde.

### Added (Fase 0 — Auditoría, Arquitectura y Gobernanza)
- Auditoría completa de los 9 repositorios de referencia en `./repos_referencia/` y verificación de sus licencias reales (`Apache-2.0`, `MIT`, `GPL-3.0`, sin `LICENSE`).
- Especificación técnica completa del protocolo BLE Xiaomi S400 (`MJTZC01YM` / `yunmai.scales.ms104`, fw `2.1.1_0006`) en `docs/ARCHITECTURE.md`: Nivel 1 Pasivo MiBeacon `0xFE95` / `0x6E16`, Nivel 2 GATT autenticado Mi Home v2, MIoT `siid=9` (33 campos nativos), modo recomendado **After-Weigh-In + Pasivo** y máquina de estados BLE Android-only.
- Diseño del modelo de datos local-first en SQLite (`drift` WAL), `sync_outbox`, backups rotativos y nomenclatura explícita de impedancia dual (`impedance_50khz_ohm` / `impedance_250khz_ohm`).
- Registro de decisiones de arquitectura (ADR-001 a ADR-009) en `docs/DECISIONS.md`, incluyendo evaluación crítica de sincronización y propuesta **LAN Sync Wi-Fi "Plus"** con comparativa de alternativas (pendiente de confirmación).
- Auditoría y guía de CI/CD en `docs/GITHUB_ACTIONS.md` (documentando 3 correcciones necesarias en `templates/github_workflows/release.yml`, política de GitHub Secrets y verificación de `.gitignore`).
- Hoja de ruta detallada de Fases 0–4 en `docs/ROADMAP.md` y reglas operativas del workspace en `.agent/rules/project-rules.md`.

### Changed (Fase 0)
- Actualización de `AGENTS.md`, `HANDOFF.md` y `REPOSITORIOS_REFERENCIA.md` con los hallazgos verificados de Fase 0 y prerrequisitos del entorno local.
