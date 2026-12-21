# Informe de Auditoría Técnica Externa — ScaleS400 Local (`ScaleS400F`)

- **Rol:** Auditor Técnico Externo (Senior Flutter, BLE/Criptografía y Seguridad)
- **Fecha de auditoría:** 2026-12-21
- **Commit auditado:** `0bd6ba3` (`v1.0.2+3`, rama `main`)
- **Alcance:** 100 % de `lib/`, `test/`, configuración nativa `android/` y `windows/`, `.github/workflows/`, `.gitignore` y contraste byte a byte del protocolo BLE S400 frente a `./repos_referencia/` (`ha-xiaomi-s400`, `xiaomi-s400-live`, `miscale`, `openScale`, `ScaleLauncher`).

---

## Veredicto Ejecutivo

> **Estado:** **APROBADO CON RESERVAS — NO LISTO PARA PRODUCCIÓN SIN CORRECCIONES**

El proyecto **no es código de relleno**: el núcleo criptográfico BLE en Dart puro (`HKDF-SHA256`, `HMAC-SHA256`, `AES-128-CCM`, MIoT `siid=9` de 33 campos), la persistencia SQLite en modo WAL (`drift`) y el cifrado AEAD `AES-256-GCM` de LAN Sync están implementados de forma genuina y pasan sus pruebas unitarias.

Sin embargo, la auditoría sobre la realidad en disco demuestra **26 hallazgos reales** que impiden considerar todas las fases como cerradas y estables:

| Severidad | Cantidad | Resumen del impacto |
| :--- | :---: | :--- |
| **Crítico** | **3** | Aislamiento BLE Windows incumplido a nivel nativo (`flutter_blue_plus_winrt` enlazado en Windows); disparo GATT prematuro y descarte de registros en modo *After-Weigh-In*; Modo Invitado en Android BLE real ignora el perfil del invitado. |
| **Alto** | **11** | Servidor LAN Sync sin anunciador mDNS ni edición manual de IP; `POST /sync` no atómico (TOCTOU), zombie tags y pérdida por desfase de cursor; fallos de permisos Android 12+ y ciclo de vida en `AndroidBleS400Transport`; `sync_outbox` sin worker y preferencias sin persistir; falta `BoneMassRecord` en Health Connect; sin restauración de backups; endurecimiento HTTP/Android pendiente; importador sin mapeo visual/previsualización; carencias en `ChartsScreen`/`HistoryScreen`; bugs en `AnalyticsEngine` (`deltaVsYesterday`/`streakDays`); falta de atribución Apache-2.0 / revisión de licencia en fórmulas corporales. |
| **Medio** | **8** | Desviación sutil en `MiBeaconS400Parser` (`mass==0 && hr>0`); riesgo de overflow vertical en `QuickWeighInScreen`; `LogSanitizer` no enmascara URIs/Base64 LAN; `bodyScore > 95` marcado como `"Alto"`; código muerto (`SimulatedWeighInDialog`, `themeModeProvider`); imposible limpiar objetivos en Ajustes; `release.yml` sin `concurrency` y fallback debug-signed; huecos críticos en cobertura de tests. |
| **Bajo** | **4** | Documentación/textos UI desfasados (`HANDOFF.md` dice 39 tests vs 43 reales); `tabularFigures` ausente en chips secundarios; sin *skeleton loaders* ni modo tema `Sistema`; warnings de Drift en tests de loopback. |
| **Total** | **26** | — |

---

## 1. Evidencia de Comprobaciones Reales en Terminal

> **Nota de entorno:** En la sesión de shell auditada, `dart` y `flutter` no estaban en el `PATH` por defecto; se ejecutaron directamente desde la instalación verificada en `C:\src\flutter\bin\dart.bat` y `C:\src\flutter\bin\flutter.bat`.

### 1.1 `git status --short` y `git check-ignore -v repos_referencia exports`
- **Código de salida:** `0`
- **Salida exacta:**
```text
---CHECK-IGNORE---
.gitignore:6:repos_referencia/	repos_referencia
.gitignore:40:exports/	exports
```
- **Verificación adicional (`git ls-files`):** 0 archivos sensibles rastreados (ni `*.sqlite`, `*.db`, `*.jks`, `*.keystore`, `key.properties`, `.env`, `repos_referencia/` ni `exports/`).

### 1.2 `dart format --output=none --set-exit-if-changed .`
- **Código de salida:** `0`
- **Salida exacta:**
```text
Formatted 78 files (0 changed) in 0.92 seconds.
```

### 1.3 `flutter analyze`
- **Ejecución estándar (`C:\src\flutter\bin\flutter.bat analyze`):** **Código de salida `1`** (bloqueado en la resolución implícita de plugins de Windows por Developer Mode desactivado):
```text
Resolving dependencies...
Downloading packages...
  archive 3.6.1 (4.7.1 available)
  bluez 0.8.3 (0.9.0 available)
  cross_file 0.3.5+5 (0.4.1 available)
  cupertino_icons 1.0.9 (2.0.0 available)
  dbus 0.7.15 (0.8.1 available)
  equatable 2.1.0 (3.0.0 available)
  material_color_utilities 0.13.0 (0.13.1 available)
  qr 3.0.3 (4.0.1 available)
  test_api 0.7.14 (0.7.16 available)
  vector_math 2.4.3 (2.4.4 available)
  xml 6.6.1 (7.2.0 available)
Got dependencies!
11 packages have newer versions incompatible with dependency constraints.
Try `flutter pub outdated` for more information.
Building with plugins requires symlink support.

Please enable Developer Mode in your system settings. Run
  start ms-settings:developers
to open settings.
```
- **Verificación complementaria sin paso de symlinks (`flutter analyze --no-pub` y `dart analyze --fatal-infos`):** **Código de salida `0`**:
```text
Analyzing ScaleS400Local...                                     
No issues found! (ran in 6.6s)
---DART ANALYZE---
Analyzing ScaleS400Local...
No issues found!
```

### 1.4 `flutter test`
- **Código de salida:** `0` (`00:05 +43: All tests passed!` — 43 tests en 18 archivos; `HANDOFF.md` línea 26 reporta 39).
- **Extracto exacto con las 2 anomalías reales detectadas en la ejecución:**
```text
00:01 +38: E:/Projectos/ScaleS400Local/test/sync/lan_sync_loopback_test.dart: end-to-end LAN Sync loopback merges Android and Windows DBs over AEAD
WARNING (drift): It looks like you've created the database class AppDatabase multiple times. When these two databases use the same QueryExecutor, race conditions will occur and might corrupt the database.
...
00:04 +41: E:/Projectos/ScaleS400Local/test/widget_test.dart: ScaleS400App renders dashboard and navigation cleanly
[FBP] stopScan: already stopped
00:04 +42: E:/Projectos/ScaleS400Local/test/transport/mock_scale_transport_test.dart: live weigh-in stream emits readings and ends stabilized
00:05 +43: All tests passed!
```
> **Observación crítica:** `[FBP] stopScan: already stopped` en `test/widget_test.dart` demuestra que `FlutterBluePlus` se instancia y ejecuta llamadas BLE durante tests de widgets al tomar `defaultTargetPlatform == TargetPlatform.android`.

### 1.5 `flutter build windows --release`
- **Código de salida:** `1` (bloqueado en esta máquina por Developer Mode desactivado):
```text
Building with plugins requires symlink support.

Please enable Developer Mode in your system settings. Run
  start ms-settings:developers
to open settings.
```
- **Evidencia nativa en disco:** Aunque el build local no pudo completar la creación de symlinks sin Developer Mode, `windows/flutter/generated_plugins.cmake` (líneas 5–9) y `windows/flutter/generated_plugin_registrant.cc` (líneas 9–19) confirman que el binario de Windows **enlaza y registra `flutter_blue_plus_winrt` y `permission_handler_windows`** (ver Hallazgo **C-03**).

### 1.6 `flutter build apk --debug`
- **Código de salida:** `1` — **Android SDK no disponible en esta máquina** (`ANDROID_HOME=` y `ANDROID_SDK_ROOT=` vacíos):
```text
[1/1] Android SDK
  ├─ [1/6] android-arm-profile/windows-x64                         525ms
  ├─ [2/6] android-arm-release/windows-x64                         238ms
  ├─ [3/6] android-arm64-profile/windows-x64                       357ms
  ├─ [4/6] android-arm64-release/windows-x64                       210ms
  ├─ [5/6] android-x64-profile/windows-x64                         348ms
  └─ [6/6] android-x64-release/windows-x64                         211ms
[!] No Android SDK found. Try setting the ANDROID_HOME environment variable.
```

---

## 2. Auditoría Detallada por Bloques (Bloques 1 a 7)

### Bloque 1 — Detección de código falso, incompleto o desconectado
- **Búsqueda automática en `lib/**/*.dart`:** 0 `TODO`, 0 `FIXME`, 0 `UnimplementedError`, 0 `onPressed: () {}` vacíos. No hay datos mock hardcodeados fuera de `MockScaleTransport`.
- **Código muerto / desconectado detectado:**
  - `lib/features/weigh_in/simulated_weigh_in_dialog.dart` (149 líneas): nunca importado ni usado en ninguna ruta.
  - `themeModeProvider` (`lib/features/shared/providers.dart#L225-L234`): huérfano (`main.dart` usa `themePresetProvider`).
  - `_currentBackoff` y `_bumpBackoff()` (`lib/platform/ble_android/android_ble_s400_transport.dart#L108,L186,L190,L591,L698-L706`): estado solo de escritura, nunca se aplica ningún retardo ni reintento.
- **Funcionalidades prometidas en `PROMPT_ANTIGRAVITY.md` ausentes o a medias:**
  - Anunciador mDNS `_scales400._tcp` en Windows (`LanSyncServer`), edición manual de IP en peers emparejados y auto-sync al abrir en Android.
  - Worker de reintentos para `sync_outbox` (solo escribe `health_connect` una vez; `lan_sync` jamás encola nada).
  - Persistencia de `healthAutoSyncEnabledProvider`, `dashboardCustomizationProvider` y `simulatorEnabledProvider`.
  - Restauración/exportación de copia completa SQLite (`DatabaseBackupService` / `SettingsScreen`).
  - Previsualización de filas, detalle de errores y mapeo visual de columnas en `ImportExportScreen`.
  - Edición de registros existentes, filtro por rango/mes-año y etiqueta `'Viaje'` en `HistoryScreen`.
  - `BoneMassRecord` (`BONE_MASS`) en `HealthConnectGateway`.
  - Gráficas de ratio `250/50 kHz` y FC, modo calendario `Día`, mín/máx en Año y zoom/pan en `ChartsScreen`.
  - *Skeleton loaders* y selector de tema `Sistema`.

### Bloque 2 — Exactitud binaria del protocolo BLE Xiaomi S400 (contraste byte a byte con `./repos_referencia/`)

| Elemento de protocolo | Implementación en `lib/domain/ble_protocol/` | Referencia (`ha-xiaomi-s400`, `xiaomi-s400-live`, `miscale`) | Estado |
| :--- | :--- | :--- | :---: |
| Servicio `0xFE95` y características `0x10/17/19/1a/1b/1c` | `s400_constants.dart#L9-L27` | `ha-xiaomi-s400/.../protocol.py#L4-L14` | **EXACTO** |
| Opcodes Mi Home v2 (`24000000`, `0000000b0100`, `0000000a0200`, `00000101`, `00000100`, `21000000`, `23000000`, `e0..e3`) | `s400_constants.dart#L36-L48` | `xiaomi-s400-live/.../protocol.py#L19-L42` | **EXACTO** |
| `HKDF-SHA256` (`mible-login-info`, `salt=appRand\|\|devRand`, 64 B → `devKey/appKey/devIv/appIv`) | `s400_crypto.dart#L33-L60` | `ha-xiaomi-s400/.../crypto.py#L22-L37` | **EXACTO** |
| `HMAC-SHA256` mutuo (`devKey, devRand\|\|appRand` y `appKey, appRand\|\|devRand`) | `gatt_session_protocol.dart#L308-L321` | `ha-xiaomi-s400/.../auth.py#L116-L119` | **EXACTO** |
| `AES-128-CCM` CMTP/VEND1A (`nonce = iv(4)\|\|00000000\|\|iterLE(2)\|\|0000`, tag 4 B, AAD vacío) | `s400_crypto.dart#L121-L163` | `ha-xiaomi-s400/.../crypto.py#L46-L71` | **EXACTO** |
| MiBeacon `0xFE95` pasivo (`frctrl`, nonce `macRev\|\|data[2:5]\|\|data[-7:-4]`, AAD `0x11`, MIC 4 B, `0x6E16` `<BII>`) | `mibeacon_s400_parser.dart#L55-L195` | `ha-xiaomi-s400/.../mibeacon.py#L28-L76`, `miscale/s400_export.py#L139-L243` | **DESVIACIÓN SUTIL (M-01)** |
| MIoT `request-offline-data` (`siid=9, aiid=1, piid=4, uint8=0`, sin `aiid=2`) | `miot_protocol.dart#L80-L127` | `ha-xiaomi-s400/.../offline.py#L17-L42` (`0e20010005090100010400011000`) | **EXACTO** |
| Registro offline 33 campos (`f[0]..f[32]`, `f[31]=50 kHz`, `f[32]=250 kHz`, `f[22]=bodyType`, `f[5]=HR`, calcetines) | `miot_protocol.dart#L237-L297` | `ha-xiaomi-s400/.../offline.py#L64-L110` | **EXACTO** |
| Trama final Live CMTP (`parts[1]=profileSlot`, `parts[3]=weight*10`, `parts[4]=stable`, `parts[6]=ts`, `parts[-2]=50kHz`, `parts[-1]=250kHz`) | `gatt_session_protocol.dart#L160-L175` | `ha-xiaomi-s400/.../session.py#L78-L93` | **EXACTO** |
| Flujo *After-Weigh-In*, máquina de estados, permisos Android 12+, desconexión GATT y Modo Invitado BLE | `android_ble_s400_transport.dart` | `ha-xiaomi-s400/coordinator.py` | **FALLOS CRÍTICOS / ALTOS (C-01, C-02, A-03)** |

### Bloque 3 — Aislamiento Android vs. Windows
- **Incumplimiento a nivel nativo (C-03):** `pubspec.yaml` incluye `flutter_blue_plus: ^2.3.17` y `permission_handler: ^13.1.1` globalmente. Flutter genera `windows/flutter/generated_plugins.cmake` (líneas 5–9) y `windows/flutter/generated_plugin_registrant.cc` (líneas 9–19) enlazando y registrando `flutter_blue_plus_winrt` y `permission_handler_windows` en el binario de Windows.
- **Importaciones incondicionales en Dart:** `platform_registry.dart#L8`, `quick_weigh_in_screen.dart#L11`, `providers.dart#L25` y `lan_sync_screen.dart#L11` importan directamente `android_ble_s400_transport.dart`, `health_connect_gateway.dart` y `qr_pairing_scanner_screen.dart` sin *conditional imports*.
- **Comportamiento en runtime:** En Windows, `PlatformRegistry.isAndroid` evita instanciar `HealthConnectGateway` y `AndroidBleS400Transport`, pero `simulatorEnabledProvider` (`providers.dart#L238`) inicializa en `true` en Windows (usando `MockScaleTransport` en vez de `DesktopNoBleTransport`). En `flutter test`, donde `defaultTargetPlatform` es `android`, sí se invocó `FlutterBluePlus.stopScan()`.

### Bloque 4 — SQLite, LAN Sync por Wi-Fi e Importadores
- **SQLite (`app_database.dart`):** WAL (`PRAGMA journal_mode = WAL`) y claves foráneas (`PRAGMA foreign_keys = ON`) activos en `beforeOpen`; `soft delete` (`deletedAtUtc`) implementado; `VACUUM INTO` y rotación de 6 backups en `DatabaseBackupService`. Sin embargo, falta restauración de backups (**A-06**) y no existen tests de migraciones ni de `DatabaseBackupService` (**M-08**).
- **LAN Sync Wi-Fi "Plus":** Cifrado `AES-256-GCM` con `HKDF-SHA256` y anti-replay (`LanSyncCrypto`) correctamente diseñado, pero con fallos graves: sin anunciador mDNS en Windows ni edición manual de IP (**A-01**), `POST /sync` no atómico (TOCTOU), tags borrados no eliminados al sincronizar, pérdida de cambios por desfase de reloj en cursor incremental, re-parenting de perfiles sin actualizar `updatedAtUtc` y `RangeError` si `deviceId.length < 6` (**A-02**), además de falta de límite de body HTTP y excepciones Base64/nonce no capturadas (**A-07**).
- **Importadores:** Deduplicación real en `ImportOrchestrator` y **verificado que NO disparan subidas masivas a Health Connect** (`commitImport` solo llama a `repository.insertBatch`). Fallos detectados: sin previsualización de filas ni mapeo visual de columnas en UI, colisiones en `autoDetectMapping()` y `TypeError` si JSON Xiaomi trae `data` como `Map` (**A-08**), más fallo de backup previo ignorado silenciosamente (**A-06**).

### Bloque 5 — UI/UX y analítica completa
- **Presente y operativo:** Tarjeta Hero con SMA 7d, 18 tarjetas de métricas (12 principales + Edad Metabólica + Body Type + Body Score + 50 kHz + 250 kHz + ratio 250/50), `MetricDetailSheet` con barra `Bajo/Óptimo/Alto` y selector `Día/Semana/Mes/Año`, `CalendarHistoryView`, `ComparisonView`, atajos Windows (`Ctrl+R/E/I/N`), 8 temas originales y `AppTextStyles.numeric` (`tabularFigures`) en la mayoría de vistas.
- **Brechas y bugs:** Ver **A-09** (`ChartsScreen`, `HistoryScreen`, `ComparisonView`), **A-10** (`AnalyticsEngine`, `MetricDetailSheet`), **M-02** (`QuickWeighInScreen` overflow), **M-04** (`HealthyRangeEvaluator`), **M-06** (borrar objetivos) y **B-02/B-03**.

### Bloque 6 — Seguridad, privacidad, licencias y CI/CD
- **Secretos y `.gitignore`:** Limpios. Ninguna clave real, MAC real ni ruta local hardcodeada en el repositorio; uso correcto de `flutter_secure_storage`.
- **Seguridad/Privacidad:** Ver **A-07** (sin límite HTTP, Base64/nonce → HTTP 500, `cleartextTrafficPermitted="true"` global, ausencia de `android:allowBackup="false"`) y **M-03** (`LogSanitizer` no enmascara URIs `scales400sync://pair?data=...` ni secretos Base64; `DiagnosticLogs` sin purga ni `.catchError`).
- **Licencias (Sala Limpia):** Confirmado 0 código copiado de `ScaleLauncher` (GPL-3.0). No obstante, `body_composition_calculator.dart` reproduce las constantes y ramificaciones exactas de `ha-xiaomi-s400/s400/body.py` (Apache-2.0) / `miscale` (sin archivo `LICENSE` en local) / `openScale/MiScaleLib.kt` (GPL-3.0) sin archivo `NOTICE`/atribución Apache-2.0 (**A-11**).
- **CI/CD:** `.github/workflows/ci.yml` bien configurado (`concurrency`, `paths-ignore`, `permissions: contents: read`, cachés, formato + `analyze --fatal-infos` + `test --coverage` + builds Android/Windows). `.github/workflows/release.yml` carece de `concurrency` y publica silenciosamente APKs firmados con `debug` si faltan secrets (**M-07**).

### Bloque 7 — Calidad real de los tests
- Los 43 tests en 18 archivos incluyen pruebas genuinas de valor (`gatt_session_protocol_test.dart`, `miot_offline_test.dart`, `lan_sync_loopback_test.dart`), pero presentan huecos críticos en vectores externos reales, paquetes corruptos/truncados, backups, `ImportOrchestrator`, conflictos complejos de merge, HTTP 401/400 y edge cases de fechas/DST (**M-08**).

---

## 3. Catálogo Completo de Hallazgos por Severidad

### Severidad CRÍTICA

#### [C-01] Modo *After-Weigh-In* dispara conexión GATT prematura en el primer anuncio idle y descarta registros offline múltiples
- **Bloque:** 2 (BLE S400)
- **Archivo y líneas:** `lib/platform/ble_android/android_ble_s400_transport.dart#L233-L296`
- **Evidencia:** En `_runAfterWeighInSession()`, la condición `if (counter != null && counter != lastCounter)` se cumple en el **primer** paquete recibido (`lastCounter == null`), aunque sea un anuncio idle sin usuario en la báscula, fijando `lastChangeAt = DateTime.now()`. Pasados 12 s (`afterWeighInDelay`), abre sesión GATT prematuramente mientras el usuario aún se pesa (impidiendo que la S400 calcule su evaluación nativa; en `repos_referencia/ha-xiaomi-s400/custom_components/xiaomi_s400/coordinator.py#L256` se exige `self._last_counter is not None`). Además, tras llamar a `syncOfflineBackfill(profile)`, solo guarda `records.last` y descarta silenciosamente todos los demás registros almacenados en memoria interna; si el pesaje actual no se guardó todavía, devuelve un pesaje viejo anterior como actual.
- **Corrección exacta recomendada:**
  1. Registrar el primer `frameCounter` como línea base sin armar `lastChangeAt`, y disparar `lastChangeAt` solo ante un **cambio real** de `frameCounter` (o detección de trama `0x6E16` con peso > 0).
  2. Tras `syncOfflineBackfill()`, identificar el registro correspondiente al pesaje actual por ventana temporal (`±120 s` respecto a `now`) y exponer/persistir el resto de registros offline mediante `upsertWithDeduplication()` en lugar de descartarlos.

#### [C-02] Modo Invitado en Android BLE real ignora el perfil del invitado y calcula composición con datos del propietario
- **Bloque:** 1 y 2 (BLE / Pesaje Rápido)
- **Archivo y líneas:** `lib/platform/ble_android/android_ble_s400_transport.dart#L616-L629`, `lib/features/weigh_in/quick_weigh_in_screen.dart#L79-L126`
- **Evidencia:** `QuickWeighInScreen._startCapture()` pasa siempre `widget.profile` (propietario) a `startLiveWeighIn()`. Al activar Modo Invitado y pulsar "Ver resultado invitado", llama a `transport.finalizeWeighIn(profile: activeProfile, ...)` con el perfil temporal del invitado, pero `AndroidBleS400Transport.finalizeWeighIn()` **ignora el parámetro `profile`** y devuelve `_lastCapturedMeasurement.copyWith(...)` ya calculado con sexo/altura/edad (o evaluación de slot) del propietario.
- **Corrección exacta recomendada:** En `AndroidBleS400Transport.finalizeWeighIn()`, comprobar `if (profile.isGuest || profile.uuid != captured.userId)` y recalcular todas las métricas con `_calculator.compute(weightKg: captured.weightKg, impedance50khzOhm: imp, profile: profile, at: captured.measuredAtUtc)` usando únicamente peso e impedancias crudas (`impedance50khzOhm ?? impedance250khzOhm`) y `heartRateBpm`.

#### [C-03] Aislamiento BLE Windows incumplido a nivel nativo (`flutter_blue_plus_winrt` y `permission_handler_windows` enlazados en Windows)
- **Bloque:** 3 (Aislamiento Android vs. Windows)
- **Archivo y líneas:** `pubspec.yaml#L47-L48`, `windows/flutter/generated_plugins.cmake#L5-L9`, `windows/flutter/generated_plugin_registrant.cc#L9-L19`, `lib/platform/platform_registry.dart#L8`, `lib/features/weigh_in/quick_weigh_in_screen.dart#L11`, `lib/features/shared/providers.dart#L25,L238`
- **Evidencia:** `flutter_blue_plus: ^2.3.17` arrastra `flutter_blue_plus_winrt` en Windows y `permission_handler` arrastra `permission_handler_windows`, ambos compilados y registrados en `generated_plugin_registrant.cc` (`FlutterBluePlusPluginRegisterWithRegistrar`, `PermissionHandlerWindowsPluginRegisterWithRegistrar`), violando ADR-001 y Regla 1 de `AGENTS.md`. Además, `widget_test.dart` disparó `[FBP] stopScan: already stopped` en ejecución desktop/test, y `simulatorEnabledProvider` arranca en `true` en Windows (instanciando `MockScaleTransport` en lugar de `DesktopNoBleTransport`).
- **Corrección exacta recomendada:**
  1. Sustituir el meta-paquete `flutter_blue_plus` por `flutter_blue_plus_android` (o aislar los plugins Android-only en un paquete local/exclusión de plataforma Windows) y emplear *conditional imports* en `PlatformRegistry` para que Windows no compile ni enlace `flutter_blue_plus_winrt` ni `permission_handler_windows`.
  2. Inicializar `simulatorEnabledProvider` en `false` por defecto en Windows (o persistir la preferencia del usuario).

---

### Severidad ALTA

#### [A-01] Servidor LAN Sync Windows NO anuncia mDNS `_scales400._tcp` y la UI no permite editar IP manual de un peer
- **Bloque:** 4 (LAN Sync)
- **Archivo y líneas:** `lib/sync/lan_wifi/lan_sync_server.dart#L70-L93`, `lib/sync/lan_wifi/lan_sync_client.dart#L163-L207`, `lib/features/sync/lan_sync_screen.dart#L339-L448`
- **Evidencia:** `LanSyncClient._discoverViaMdns()` consulta `_scales400._tcp.local`, pero `LanSyncServer` solo abre HTTP (`41401`) y UDP broadcast (`41400`); jamás anuncia ningún registro mDNS (`multicast_dns` es solo cliente). Además, si UDP broadcast está bloqueado en la red y el router cambia la IP del PC, `LanSyncScreen` no permite editar manualmente la IP de un peer ya emparejado (solo pegar un URI `scales400sync://pair?data=...` completo).
- **Corrección exacta recomendada:** Añadir anunciador mDNS `_scales400._tcp.local` en `LanSyncServer` (vía paquete DNS-SD compatible con Windows o responder multicast UDP 5353) y añadir botón "Editar IP/Puerto" en cada `SyncPeerRecord` listado en `LanSyncScreen`.

#### [A-02] `POST /sync` no es atómico (TOCTOU), resucita tags eliminados, pierde cambios por desfase horario del cursor y puede lanzar `RangeError`
- **Bloque:** 4 (SQLite & LAN Sync)
- **Archivo y líneas:** `lib/sync/lan_wifi/lan_sync_server.dart#L218-L251`, `lib/sync/lan_wifi/lan_sync_client.dart#L293-L315`, `lib/data/repositories/measurement_repository.dart#L430-L493`, `lib/domain/ble_protocol/measurement_deduplicator.dart#L42`
- **Evidencia:**
  1. `getAllProfilesForSync()` y `getAllMeasurementsForSync()` se leen fuera de `_db.transaction(...)`, rompiendo la atomicidad lectura-merge-escritura.
  2. `applySyncMergeTransaction()` (líneas 445–458) hace `insertAllOnConflictUpdate` en `measurement_tags`, pero **no borra** los tags eliminados de una medición actualizada (a diferencia de `upsertMeasurement()` líneas 116–118).
  3. Al reconciliar perfiles primarios (líneas 479–481), reasigna `userId = winner.uuid` sin actualizar `updatedAtUtc`; además, antes de reconciliar, `MeasurementDeduplicator.evaluate()` omite comparar mediciones con distinto `userId`, provocando duplicados tras el re-parenting.
  4. El cliente fija `lastSyncCursorUtc = DateTime.now().toUtc()` (reloj del cliente); si el reloj del servidor Windows va unos segundos atrasado respecto a Android, el filtro `sinceUtc` en el servidor omitirá registros recién creados en PC.
  5. `remoteBundle.deviceId.substring(0, 6)` (`lan_sync_server.dart#L239`) lanza `RangeError` (HTTP 500) si `deviceId.length < 6`, y línea 243 sobreescribe `pairedAtUtc` en cada sync.
- **Corrección exacta recomendada:** Envolver lectura + merge + escritura en una única transacción SQLite; reemplazar tags por `measurementUuid` en `applySyncMergeTransaction()`; actualizar `updatedAtUtc` al re-parentar mediciones y ejecutar reconciliación de perfil primario antes de deduplicar; devolver `serverCursorUtc` desde el servidor (con margen de seguridad de `-5 min`); usar `deviceId.substring(0, math.min(6, deviceId.length))` y preservar `pairedAtUtc` existente.

#### [A-03] `AndroidBleS400Transport`: bypass de permisos Android 12+, `_currentBackoff` muerto, sin escucha de desconexión GATT y Live GATT sin backfill/FC
- **Bloque:** 2 (BLE Android)
- **Archivo y líneas:** `lib/platform/ble_android/android_ble_s400_transport.dart#L108,L125-L151,L188-L195,L400-L550,L645-L670,L698-L706`, `lib/domain/ble_protocol/gatt_session_protocol.dart#L191-L219,L519-L525`
- **Evidencia:**
  1. Líneas 135–143: si en Android 12+ se deniega `BLUETOOTH_SCAN`/`BLUETOOTH_CONNECT` pero está concedida la ubicación, el fallback a `locationWhenInUse` deja continuar y provoca `SecurityException` al escanear.
  2. `_currentBackoff` nunca se lee ni aplica cooldown/reintento.
  3. En `startLiveWeighIn()`, `catch` emite `ScaleConnectionState.error` e inmediatamente `finally` emite `ScaleConnectionState.idle`, ocultando el estado de error.
  4. `_runLiveGattSession()` nunca ejecuta backfill ni captura FC (contradiciendo `BleCaptureMode.liveGatt.description`), ni escucha `device.connectionState` para abortar ante desconexión inesperada.
  5. `S400GattSession.dispose()` y `_findScaleDevice()` no completan/cancelan de inmediato los `Completer` pendientes cuando se llama a `stop()`, quedando colgados hasta agotar timeouts de 6–20 s.
  6. `requestOfflineData()` no reintenta lecturas parciales si `records.length < expected`.
- **Corrección exacta recomendada:** Comprobar nivel de SDK Android antes del fallback de ubicación; implementar reconexión/cooldown real usando `_currentBackoff`; no sobreescribir `ScaleConnectionState.error` con `idle` en `finally`; suscribir `device.connectionState` para abortar `_AsyncQueue` y `_findScaleDevice` inmediatamente; ejecutar `requestOfflineData()` con reintento ante lectura parcial en Live GATT.

#### [A-04] Patrón Outbox (`sync_outbox`) sin worker de reintentos y preferencias críticas no persistidas
- **Bloque:** 1 y 4 (Outbox / Estado)
- **Archivo y líneas:** `lib/features/weigh_in/quick_weigh_in_screen.dart#L175-L196`, `lib/sync/lan_wifi/lan_sync_client.dart#L318-L321`, `lib/features/shared/providers.dart#L115-L123,L157-L185,L236-L246`
- **Evidencia:** Los registros fallidos de `health_connect` en `sync_outbox` jamás se reintentan; `lan_sync` drena `sync_outbox` pero ningún código encola nada en `target: 'lan_sync'`. Además, `healthAutoSyncEnabledProvider`, `dashboardCustomizationProvider` y `simulatorEnabledProvider` viven solo en RAM y se resetean al cerrar la app.
- **Corrección exacta recomendada:** Crear un `OutboxWorker` invocado al iniciar la app y tras capturas/reconexión para reintentar `sync_outbox` respetando `nextRetryAtUtc`; encolar cambios en `lan_sync` al guardar/editar/borrar; persistir las 3 preferencias en SQLite (`app_settings`) o `SharedPreferences`.

#### [A-05] `HealthConnectGateway` omite `BoneMassRecord` (`BONE_MASS`) pese a estar prometido y declarado en el Manifest
- **Bloque:** 1 y 4 (Health Connect)
- **Archivo y líneas:** `lib/platform/health_android/health_connect_gateway.dart#L20-L35,L106-L110,L133`, `android/app/src/main/AndroidManifest.xml#L35-L36,L41-L42`, `lib/features/health/health_connect_screen.dart#L124`
- **Evidencia:** `AndroidManifest.xml` declara `READ_BONE_MASS`/`WRITE_BONE_MASS` y `HealthConnectScreen` línea 124 afirma enviar *"peso, % grasa, masa magra, hueso, agua y FC"*, pero `HealthConnectGateway._writeTypes` solo contiene 5 tipos y jamás escribe `m.boneMassKg`. `readHistoricalMeasurements()` solo lee `WEIGHT` y `BODY_FAT_PERCENTAGE`.
- **Corrección exacta recomendada:** Añadir `BONE_MASS` (si lo expone `health: ^14.0.0`) a `_writeTypes`, `_permissions`, `writeMeasurement()` y `readHistoricalMeasurements()`, o ajustar el texto de UI y los permisos declarados en `AndroidManifest.xml` para no solicitar permisos sin uso.

#### [A-06] Sin restauración ni exportación de copia completa SQLite; fallo de backup previo a importación ignorado silenciosamente
- **Bloque:** 4 (Integridad SQLite)
- **Archivo y líneas:** `lib/data/db/database_backup_service.dart#L24-L115`, `lib/features/settings/settings_screen.dart#L243-L247`, `lib/domain/importers/import_orchestrator.dart#L60-L64`
- **Evidencia:** `DatabaseBackupService` carece de `restoreBackup()` y `SettingsScreen` no permite listar, exportar ni restaurar backups (exigido en `PROMPT_ANTIGRAVITY.md` 5.2). Además, `ImportOrchestrator.commitImport()` captura cualquier error de `createBackup()` con un warning y continúa la importación masiva sin respaldo.
- **Corrección exacta recomendada:** Implementar `restoreBackup(String path)` (validando cabecera SQLite `SQLite format 3\0`, creando backup de seguridad, cerrando `AppDatabase`, reemplazando el archivo + `-wal`/`-shm` e invalidando `appDatabaseProvider`), añadir UI de gestión/restauración en `SettingsScreen`, y abortar `commitImport()` si falla el backup en producción.

#### [A-07] Endurecimiento de seguridad pendiente en `LanSyncServer`, `LanSyncCrypto` y manifiesto Android
- **Bloque:** 4 y 6 (Seguridad y Privacidad)
- **Archivo y líneas:** `lib/sync/lan_wifi/lan_sync_server.dart#L191`, `lib/domain/sync/lan_sync_crypto.dart#L125-L140`, `android/app/src/main/res/xml/network_security_config.xml#L8-L10`, `android/app/src/main/AndroidManifest.xml#L51-L55`
- **Evidencia:**
  1. `LanSyncServer._handleSyncPost()` lee todo el body HTTP sin límite de tamaño (riesgo de DoS/OOM desde la LAN).
  2. `LanSyncCrypto.decryptEnvelope()` no captura `FormatException` ni `ArgumentError` ante Base64 malformado o `nonce.length != 12` (provoca HTTP 500 en lugar de 400/401).
  3. `network_security_config.xml` activa `<base-config cleartextTrafficPermitted="true" />` globalmente para cualquier dominio y su comentario afirma erróneamente que la app no llama a servidores externos (llama a `api.github.com`).
  4. `AndroidManifest.xml` no declara `android:allowBackup="false"`, exponiendo potencialmente la base de datos local de salud a backups de sistema/ADB.
- **Corrección exacta recomendada:** Limitar el tamaño de `POST /sync` (p.ej. 10 MB, devolviendo HTTP 413); validar `nonce.length == 12` y capturar errores de decodificación en `LanSyncCrypto` lanzando `LanSyncCryptoException`; añadir `android:allowBackup="false"` en `AndroidManifest.xml` y corregir la configuración/comentario de `network_security_config.xml`.

#### [A-08] Importadores: falta previsualización de filas y mapeo visual en UI, colisiones en `autoDetectMapping()` y `TypeError` en JSON Xiaomi
- **Bloque:** 4 (Importadores)
- **Archivo y líneas:** `lib/features/import_export/import_export_screen.dart#L82-L120,L307-L367`, `lib/domain/importers/universal_spreadsheet_importer.dart#L151-L192`, `lib/domain/importers/xiaomi_export_importer.dart#L67-L76`
- **Evidencia:**
  1. `ImportExportScreen` nunca muestra las filas parseadas ni el detalle de `_preview!.errors`, ni expone UI para ajustar `ColumnMapping` (`overrideMapping` no se usa en producción).
  2. `autoDetectMapping()` usa `norm.contains(a)` con `'masa'` para `weightColumn` y `'grasa'`/`'fat'` para `fatPercentColumn`, lo que asigna mal las columnas si `"Masa Grasa"` o `"Grasa Visceral"` preceden a `"Peso"` o `"% Grasa"`.
  3. `XiaomiExportImporter._parseJson()` hace cast directo `as List<dynamic>` sobre `decoded['data'] ?? decoded['records'] ?? decoded['items']`, crasheando con `TypeError` si `data` es un `Map`.
- **Corrección exacta recomendada:** Priorizar coincidencia exacta antes de `contains()` y excluir prefijos/subcadenas conflictivas (`masagrasa`, `visceral`, `muscular`) en `autoDetectMapping()`; verificar `is List` antes de castear en `_parseJson()`; añadir tabla de previsualización (5–10 filas), listado de errores y selectores de `ColumnMapping` en `ImportExportScreen`.

#### [A-09] Carencias funcionales y de usabilidad en `ChartsScreen`, `HistoryScreen` y `ComparisonView`
- **Bloque:** 5 (UI/UX y Analítica)
- **Archivo y líneas:** `lib/features/charts/charts_screen.dart#L119-L138,L218-L228,L280,L372-L422`, `lib/features/history/history_screen.dart#L56-L153,L337-L430`, `lib/features/history/comparison_view.dart#L113,L119,L247-L252`
- **Evidencia:**
  1. `ChartsScreen`: omite `CalendarPeriodMode.day` en su selector de calendario; el modo `Sensores 50/250 kHz` no grafica `impedanceRatio` ni `heartRateBpm`; la vista `Año` no muestra `minValue`/`maxValue` ni en el tooltip; carece de zoom/pan interactivo; en modo `Composición`, Peso (~78 kg) y % Grasa (~18 %) comparten un único eje Y con unidad fija `'kg'`.
  2. `HistoryScreen`: no permite editar mediciones existentes, carece de filtro por rango de fechas/mes-año, omite la etiqueta `'Viaje'`, agrupa los 3 orígenes BLE bajo un solo chip y no muestra `measurement.note` en `_HistoryRowCard`.
  3. `ComparisonView`: limita "Dos fechas" a `valid.take(60)` (impide comparar fechas antiguas > 60 pesajes) y colorea en ámbar cualquier delta positivo (penalizando ganar músculo o subir `Body Score`).
- **Corrección exacta recomendada:** Completar `ChartsScreen` (modo Día, selector de series Ratio/FC, tooltip con mín/máx en Año, `TransformationConfig` para zoom/pan y normalización/doble eje en Composición), añadir edición + filtro fecha/mes + tag `'Viaje'` + nota en `HistoryScreen`, y eliminar `.take(60)` añadiendo polaridad semántica por métrica en `ComparisonView`.

#### [A-10] Bugs de lógica en `AnalyticsEngine` (`deltaVsYesterday`, `streakDays`) y desajuste de outliers en `MetricDetailSheet`
- **Bloque:** 5 (Analítica)
- **Archivo y líneas:** `lib/domain/analytics/analytics_engine.dart#L154-L157,L443-L465`, `lib/features/overview/metric_detail_sheet.dart#L80-L85`
- **Evidencia:**
  1. `deltaVsYesterday` resta `valid.last - valid[valid.length - 2]` sin comprobar si el penúltimo registro es del día anterior (dos pesajes hoy o un hueco de 15 días muestran datos engañosos bajo `"vs. ayer"`).
  2. `_computeStreakDays()` cuenta días consecutivos terminando en `days.last` sin comprobar si `days.last` es hoy o ayer; una racha de hace meses sigue figurando activa.
  3. `MetricDetailSheet` toma `widget.measurements.first` (que puede ser un `isOutlier == true`), mientras `OverviewScreen` muestra `summary.latest` (último NO atípico), generando discrepancia al abrir el detalle.
- **Corrección exacta recomendada:** Buscar la medición del día calendario anterior para `deltaVsYesterday` (o etiquetar `"vs. anterior"`); devolver `0` en `_computeStreakDays()` si el último pesaje fue hace más de 1 día local; pasar `latest` desde `OverviewScreen` o filtrar `!m.isOutlier` en `MetricDetailSheet`.

#### [A-11] Falta de atribución Apache-2.0 (`NOTICE`) y revisión de origen de constantes en `BodyCompositionCalculator`
- **Bloque:** 6 (Licencias — Sala Limpia)
- **Archivo y líneas:** `lib/domain/body_composition/body_composition_calculator.dart#L77-L148,L197-L222`, `LICENSE`, `docs/DECISIONS.md#L71-L80`
- **Evidencia:** No se copió ningún código de `ScaleLauncher` (GPL-3.0). Sin embargo, `body_composition_calculator.dart` reproduce las mismas constantes empíricas y ramificaciones (`9.058`, `12.226`, `0.245691014`, `0.18016894`, `864.6`, `-1.1165`, `0.1158`, `0.0826`, saltos `> 63 -> 75`, `>= 84 -> 120`, etc.) presentes en `ha-xiaomi-s400/s400/body.py` (Apache-2.0, portado de `miscale`, el cual carece de archivo `LICENSE` en local) y en `openScale/MiScaleLib.kt` (GPL-3.0, basado en `prototux/MIBCS-reverse-engineering`). Además, el repositorio carece de `THIRD_PARTY_NOTICES.md`/`NOTICE` exigido por la cláusula 4 de Apache-2.0 al adaptar el protocolo/fórmulas de `ha-xiaomi-s400` y `xiaomi-s400-live`.
- **Corrección exacta recomendada:** Añadir `THIRD_PARTY_NOTICES.md` / `NOTICE` con las atribuciones Apache-2.0 correspondientes (`ha-xiaomi-s400`, `xiaomi-s400-live`, `xiaomi-ble`) y documentar o sustituir las constantes heredadas de `miscale` por ecuaciones publicadas en literatura científica (p.ej. Deurenberg / Kyle / Janssen) para blindar la licencia MIT.

---

### Severidad MEDIA

#### [M-01] Desviación sutil en `MiBeaconS400Parser` al clasificar 250 kHz cuando `mass == 0 && hrRaw > 0 && impRaw > 0`
- **Bloque:** 2 (BLE S400)
- **Archivo y líneas:** `lib/domain/ble_protocol/mibeacon_s400_parser.dart#L172-L179`
- **Evidencia:** `miscale/s400_export.py#L237-L241` clasifica `impRaw` como 250 kHz siempre que `mass == 0`. `MiBeaconS400Parser` exige `mass == 0 && hrRaw == 0 && impRaw > 0`; si llega `mass == 0` con `hrRaw > 0` e `impRaw > 0`, lo clasifica erróneamente como `impedance50khzOhm`.
- **Corrección exacta recomendada:** Cambiar la condición a `if (mass == 0 && impRaw > 0)` para asignar `imp250` y `stabilized = true`.

#### [M-02] Riesgo de `RenderFlex overflow` vertical en `QuickWeighInScreen` en pantallas móviles
- **Bloque:** 5 (UI/UX)
- **Archivo y líneas:** `lib/features/weigh_in/quick_weigh_in_screen.dart#L283-L488`
- **Evidencia:** El cuerpo usa un `Column` directo sin scroll. Al activar Modo Invitado (chips + 2 `Slider`) junto con mensaje de error y botón Backfill en Android, supera la altura útil de pantallas móviles estándar.
- **Corrección exacta recomendada:** Envolver el `ConstrainedBox` en `SingleChildScrollView` dentro de un `LayoutBuilder` con `minHeight: constraints.maxHeight`.

#### [M-03] `LogSanitizer` no enmascara URIs LAN ni secretos Base64 y `DiagnosticLogs` crece sin límite
- **Bloque:** 6 (Seguridad y Logs)
- **Archivo y líneas:** `lib/core/logging/log_sanitizer.dart#L5-L38`, `lib/core/logging/diagnostic_logger.dart#L27-L55`, `lib/data/repositories/measurement_repository.dart#L223-L238`
- **Evidencia:** `sanitizeLogMessage()` deja pasar sin redactar URIs `scales400sync://pair?data=<base64>` y claves PSK Base64 de 44 caracteres. `DiagnosticLogger` usa `unawaited(...)` sin `.catchError`, y `diagnostic_logs` nunca purga registros antiguos.
- **Corrección exacta recomendada:** Añadir regex para redactar `scales400sync://pair\?data=\S+` y cadenas Base64 de 43–44 chars; añadir `.catchError((_) {})` en `DiagnosticLogger` y purga automática manteniendo las últimas 1000 entradas.

#### [M-04] `HealthyRangeEvaluator`: `bodyScore > 95` marcado como `"Alto"` (ámbar), faltan rangos para `fatMassKg`/`fatFreeMassKg` y edge case de edad
- **Bloque:** 5 (Analítica / Rangos)
- **Archivo y líneas:** `lib/domain/body_composition/healthy_ranges.dart#L136-L152,L177`
- **Evidencia:** `bodyScore` fija `optimalMax: 95, maxScale: 100`, marcando puntuaciones excelentes (96–100) como `RangeZone.high` (ámbar). `fatMassKg` y `fatFreeMassKg` devuelven `null`. En `metabolicAgeYears`, edades `< 15` o `>= 60` rompen la relación `lowMax <= optimalMax < maxScale`.
- **Corrección exacta recomendada:** Cambiar `optimalMax: 100` en `bodyScore`, añadir evaluación para `fatMassKg` y `fatFreeMassKg`, y asegurar invariantes de escala en `metabolicAgeYears`.

#### [M-05] Código muerto y falta de opción de auto-sync LAN al abrir en Android
- **Bloque:** 1 (Código desconectado)
- **Archivo y líneas:** `lib/features/weigh_in/simulated_weigh_in_dialog.dart#L1-L149`, `lib/features/shared/providers.dart#L225-L234`, `lib/features/shell/app_shell.dart#L208-L212`
- **Evidencia:** `SimulatedWeighInDialog` y `themeModeProvider` no tienen referencias activas. El botón del `AppBar` móvil tiene tooltip fijo `'Pesaje simulado'` incluso en Android BLE real. No existe lógica de auto-sync LAN al abrir Android (`PROMPT_ANTIGRAVITY.md` 4.B.1).
- **Corrección exacta recomendada:** Eliminar `simulated_weigh_in_dialog.dart` y `themeModeProvider`, hacer dinámico el tooltip según `simulatorEnabledProvider`, e implementar preferencia opcional de auto-sync LAN al abrir en Android.

#### [M-06] Imposible borrar objetivos (`targetWeightKg` / `targetFatPercent`) desde `SettingsScreen`
- **Bloque:** 5 (UI/UX)
- **Archivo y líneas:** `lib/features/settings/settings_screen.dart#L525-L539`, `lib/domain/models/user_profile.dart#L52-L77`
- **Evidencia:** `UserProfile.copyWith` usa `targetWeightKg ?? this.targetWeightKg`, por lo que vaciar el campo de texto nunca limpia el objetivo guardado.
- **Corrección exacta recomendada:** Añadir flags `clearTargetWeight` / `clearTargetFat` en `UserProfile.copyWith` y activarlos cuando el campo de texto esté vacío.

#### [M-07] `.github/workflows/release.yml` sin `concurrency` y fallback silencioso a APK `debug-signed` en releases
- **Bloque:** 6 (CI/CD)
- **Archivo y líneas:** `.github/workflows/release.yml#L1-L138`, `android/app/build.gradle.kts#L47-L53`
- **Evidencia:** Falta el bloque `concurrency` requerido por `AGENTS.md` Regla 3. Si faltan los secrets del keystore, publica un APK firmado con clave `debug` como release oficial, impidiendo futuras actualizaciones limpias al añadir un keystore real.
- **Corrección exacta recomendada:** Añadir bloque `concurrency` y fallar (o etiquetar explícitamente como `prerelease` / sufijo `-debug-signed`) cuando `ANDROID_KEYSTORE_BASE64` esté vacío.

#### [M-08] Calidad real de la suite de tests: cobertura insuficiente de vectores externos, payloads corruptos y casos límite
- **Bloque:** 7 (Calidad de Tests)
- **Archivo y líneas:** `test/**` (18 archivos, 43 tests)
- **Evidencia:**
  - `mibeacon_s400_parser_test.dart`: solo prueba self-roundtrip contra `encryptAdvertisementForTest()`; no usa capturas reales/externas, ni prueba `macIncluded=1`, `capabilityIncluded=1` (con y sin bit `0x20`), centinela `0x7FF`, paquetes truncados/corruptos ni `mass==0 && hr>0 && imp>0`.
  - `s400_crypto_test.dart`: no valida `HKDF-SHA256` contra un vector conocido externo generado con `ha-xiaomi-s400`.
  - Sin tests para `CmtpParcelAssembler` con tramas corruptas/desordenadas ni `MiotProtocol.parseMessage` truncado.
  - Sin tests para `DatabaseBackupService` (creación `VACUUM INTO`, rotación de 6 backups, verificación WAL).
  - Sin tests para `ImportOrchestrator`, ni filas malformadas/fechas inválidas/JSON con `data` como `Map` en importadores.
  - `deterministic_merge_test.dart` (solo 2 tests): no prueba deduplicación multi-UUID en merge, borrado de tags ni conflictos con perfiles distintos; `lan_sync_loopback_test.dart` no prueba HTTP 401/400, Base64 corrupto ni desfase horario de cursor.
  - `analytics_engine_test.dart`: sin edge cases de cambio de año (31 dic → 1 ene), año bisiesto, DST, dos pesajes en el mismo día ni racha rota.
- **Corrección exacta recomendada:** Añadir vectores externos verificados con Python (`ha-xiaomi-s400`), tests de fuzzing/payloads truncados, tests de `DatabaseBackupService` y `ImportOrchestrator`, tests HTTP 400/401/413 en `LanSyncServer` y tests de edge cases temporales en `AnalyticsEngine`.

---

### Severidad BAJA

#### [B-01] Documentación y textos de UI desfasados
- **Archivo y líneas:** `HANDOFF.md#L26-L37`, `lib/features/onboarding_ble/ble_onboarding_screen.dart#L125`, `lib/core/updates/release_update_checker.dart#L71`
- **Evidencia:** `HANDOFF.md` reporta 39 tests (hay 43) y mantiene pasos para publicar `v1.0.0` pese a estar en `v1.0.2`. `BleOnboardingScreen` dice *"para importarla después en Fase 3"*. `ReleaseUpdateChecker` menciona *"Crea el tag v1.0.0..."* estando en `1.0.2`.
- **Corrección exacta recomendada:** Sincronizar textos y métricas con la versión real actual.

#### [B-02] Cifras tabulares (`tabularFigures`) omitidas en chips secundarios y diálogo de invitado
- **Archivo y líneas:** `lib/features/history/history_screen.dart#L389-L400`, `lib/features/weigh_in/quick_weigh_in_screen.dart#L139-L151`
- **Evidencia:** Los `Chip` de grasa/músculo/score en `_HistoryRowCard` y el diálogo de resultado del Modo Invitado usan `Text` sin `AppTextStyles.numeric(...)`.
- **Corrección exacta recomendada:** Aplicar `AppTextStyles.numeric(...)` a esos textos numéricos.

#### [B-03] Sin *skeleton loaders* ni modo de tema `Sistema`
- **Archivo y líneas:** `lib/core/theme/app_theme.dart#L34-L227`, `lib/features/overview/overview_screen.dart#L28-L32`
- **Evidencia:** Solo hay 8 presets fijos (4 oscuros, 4 claros) sin seguimiento automático del tema del SO y se usan spinners genéricos en lugar de *skeleton loaders*.
- **Corrección exacta recomendada:** Añadir opción opcional "Seguir tema del sistema" (par oscuro/claro preferido) y *skeleton cards* en la carga inicial de `OverviewScreen`.

#### [B-04] Warning repetido de Drift en `test/sync/lan_sync_loopback_test.dart`
- **Archivo y líneas:** `test/sync/lan_sync_loopback_test.dart#L19,L120`
- **Evidencia:** Abrir dos instancias `AppDatabase.forTesting` emite el aviso `WARNING (drift): It looks like you've created the database class AppDatabase multiple times.`
- **Corrección exacta recomendada:** Configurar `driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;` en `setUpAll()` de dicho archivo de test.

---

## 4. Plan de Remediación Priorizado (Pendiente de Aprobación)

1. **Ola 1 — Bloqueantes de producción (BLE real, aislamiento Windows y atomicidad/seguridad Sync):**
   - **C-01** (*After-Weigh-In* + múltiples registros offline), **C-02** (Modo Invitado BLE), **C-03** (aislamiento nativo Windows sin `flutter_blue_plus_winrt`), **A-02** (atomicidad `POST /sync`, zombie tags, cursor del servidor, `RangeError`), **A-03** (permisos Android 12+, backoff real, desconexión GATT, Live backfill), **A-07** (límites HTTP, validación Base64/nonce, `allowBackup="false"`).
2. **Ola 2 — Integridad, Sync completo y cumplimiento funcional/legal:**
   - **A-01** (mDNS servidor + IP manual en UI), **A-04** (`OutboxWorker` + persistencia de preferencias), **A-05** (`BoneMassRecord` en Health Connect), **A-06** (restauración de backups + manejo de fallo en importación), **A-08** (mapeo visual/previsualización + fix `autoDetectMapping`/`_parseJson`), **A-11** (`THIRD_PARTY_NOTICES.md` y revisión de constantes).
3. **Ola 3 — Analítica, UI/UX, Hardening y Tests:**
   - **A-09**, **A-10**, **M-01** a **M-08**, **B-01** a **B-04**.
