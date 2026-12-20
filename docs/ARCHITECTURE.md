# ARCHITECTURE.md — Arquitectura de ScaleS400 Local

> **Estado:** Fase 0 (Diseño verificado tras auditoría de `./repos_referencia/`)
> **Stack:** Flutter (Dart) — Android (BLE real + Health Connect + App diaria) + Windows PC (Centro de análisis + Servidor LAN Sync, sin pila BLE)

---

## 1. Visión General y Separación de Plataformas

`ScaleS400 Local` sigue una arquitectura **local-first**, modular y con separación estricta de responsabilidades por plataforma. Ambas aplicaciones comparten el **100 % del núcleo de dominio, persistencia SQLite (`drift` WAL), motor de composición corporal, agregaciones temporales, importadores/exportadores y sistema de diseño Material 3**, mientras que la pila Bluetooth Low Energy (BLE) real queda aislada exclusivamente en **Android**.

```mermaid
flowchart LR
    subgraph Scale["Xiaomi Scale S400 (MJTZC01YM)"]
        ADV["MiBeacon 0xFE95 (Pasivo AES-CCM)"]
        GATT["GATT Mi Home v2 (Live + Offline siid=9)"]
    end

    subgraph Android["Android (Capturador + App Diaria)"]
        BLE["AndroidBleS400Transport (flutter_blue_plus)"]
        HC["HealthConnectGateway (Puente Huawei Health)"]
        ADB["SQLite drift (WAL) + Outbox"]
        ASYNC["SyncProvider (Cliente LAN Sync)"]
        AUI["UI Móvil + Modo Pesaje Rápido"]
    end

    subgraph Windows["Windows PC (Centro Analítico — SIN BLE)"]
        NOBLE["DesktopNoBleTransport / MockScaleTransport"]
        WDB["SQLite drift (WAL) + Outbox"]
        WSYNC["Servidor HTTP Local (LAN Sync)"]
        WUI["Dashboard Multipanel + Gráficas + Excel/CSV"]
    end

    ADV --> BLE
    GATT <--> BLE
    BLE --> ADB
    ADB --> HC
    ADB <--> AUI
    ADB <--> ASYNC
    ASYNC <-->|"POST /sync (AEAD AES-256-GCM)"| WSYNC
    WSYNC <--> WDB
    NOBLE --> WDB
    WDB <--> WUI
```

### Principios de Aislamiento por Plataforma
1. **Android (única plataforma con BLE real):**
   - Registra `AndroidBleS400Transport` implementando la interfaz abstracta `ScaleTransport`.
   - Gestiona permisos Android 12+ (`BLUETOOTH_SCAN`, `BLUETOOTH_CONNECT`), Modo Pesaje Rápido, Onboarding BLE y escritura opcional en **Android Health Connect** (puente a Huawei Health vía Health Sync).
   - Actúa como **cliente** de sincronización hacia el PC (sin requerir servicios en segundo plano frágiles para servir peticiones HTTP).
2. **Windows PC (sin pila ni dependencias BLE nativas):**
   - Registra `DesktopNoBleTransport` en producción y `MockScaleTransport` en modo simulador/desarrollo.
   - **Nunca** importa ni inicializa `flutter_blue_plus` ni APIs WinRT Bluetooth, garantizando builds de Windows rápidos, limpios y reproducibles en local y CI.
   - Actúa como **centro analítico de escritorio** (gráficas multipanel, inspector de sensores 50 kHz / 250 kHz, comparador, importación/exportación `.xlsx`/`.csv`) y como **servidor local de sincronización** mientras la app está abierta.
3. **Núcleo Común (100 % Dart puro y Flutter multiplataforma):**
   - Criptografía BLE (`HKDF-SHA256`, `HMAC-SHA256`, `AES-128-CCM`) y parsers binarios viven en Dart puro (`lib/domain/ble_protocol/`), 100 % testeables con `flutter test` en Linux/Windows sin hardware BLE.

---

## 2. Estructura de Carpetas Propuesta (Fase 1+)

```text
lib/
├── core/
│   ├── theme/                 # Material 3 Dark/Light, WCAG AA, tabularFigures
│   ├── logging/               # Logger global + sanitizador automático de secretos
│   ├── security/              # Wrapper flutter_secure_storage (Keystore / Credential Manager)
│   └── utils/                 # Fechas UTC, formateadores, validadores
├── domain/
│   ├── models/                # Measurement, UserProfile, BodyComposition, SyncBundle
│   ├── ble_protocol/          # Dart puro: MiBeacon 0xFE95, GATT Mi Home v2, MIoT siid=9, AES-CCM
│   ├── body_composition/      # Fórmulas fallback + rangos saludables + Body Type S400
│   ├── analytics/             # SMA/EMA 7d, agrupaciones Día/Semana/Mes/Año, downsampling
│   ├── sync/                  # SyncProvider interface, merge determinista, deduplicación
│   ├── transport/             # ScaleTransport interface + MockScaleTransport (12M + Live)
│   ├── health/                # ExternalHealthGateway interface
│   └── importers/             # HistoryImporter interface (Xiaomi RGPD, CSV/XLSX, HC)
├── data/
│   ├── db/                    # drift SQLite (WAL), tablas, índices, migraciones, backups rotativos
│   ├── repositories/          # MeasurementRepository, ProfileRepository, OutboxRepository
│   └── export/                # Exportación 1-clic a .xlsx (con resumen mensual) y .csv
├── platform/
│   ├── platform_registry.dart # Selección condicional por plataforma (sin BLE en Windows)
│   ├── ble_android/           # Solo Android: AndroidBleS400Transport, máquina de estados BLE
│   ├── health_android/        # Solo Android: HealthConnectGateway
│   └── desktop/               # Solo Windows: DesktopNoBleTransport, servidor HTTP LAN Sync
├── sync/
│   └── lan_wifi/              # Cliente/Servidor LAN Sync Wi-Fi "Plus" (pendiente ADR-005)
└── features/
    ├── overview/              # Dashboard Hoy, tarjeta hero, métricas S400, detalle individual
    ├── charts/                # Gráficas avanzadas (Peso, Composición, Sensores crudos)
    ├── history/               # Historial, filtros, calendario mensual, comparador
    ├── weigh_in/              # Modo Pesaje Rápido (Android) y entrada manual
    ├── onboarding_ble/        # Guía extracción claves + configuración MAC/token/ble_key
    └── settings/              # Perfil, objetivos, Sync, Import/Export, Health Connect, Logs
test/
├── fixtures/                  # Tramas BLE sintéticas/anonimizadas, CSVs de prueba
├── ble_protocol/              # Tests unitarios Dart puro (criptografía, MiBeacon, MIoT, 33 campos)
├── body_composition/          # Tests fórmulas y rangos saludables
├── analytics/                 # Tests ventanas móviles y calendario Semana/Mes/Año
├── sync/                      # Tests merge determinista, dedup, AEAD LAN Sync
└── importers/                 # Tests parsers Xiaomi/CSV/XLSX
```

---

## 3. Contrato Técnico del Protocolo BLE Xiaomi S400

Auditado a partir de `ha-xiaomi-s400` (*Apache-2.0*), `xiaomi-s400-live` (*Apache-2.0*), `xiaomi-ble` (*Apache-2.0*) y `miscale` (modelo `MJTZC01YM` / `yunmai.scales.ms104`, firmware verificado `2.1.1_0006`).

### 3.1 Identificadores y Credenciales
- **Modelos / Product IDs MiBeacon (bytes 2..3 LE):** `0x30D9` (`MJTZC01YM`), `0x3BD5`, `0x48CF`, `0x4B05`.
- **Tres datos de configuración (extraídos una sola vez vía `Xiaomi-cloud-tokens-extractor`, con soporte de login QR):**
  1. **MAC BLE:** `AA:BB:CC:DD:EE:FF` (6 bytes; se invierte en el nonce MiBeacon).
  2. **`ble_key` (`bindkey`):** 32 caracteres hex (16 bytes) — descifra anuncios pasivos MiBeacon `0xFE95`.
  3. **`login_token`:** 24 caracteres hex (12 bytes) — autentica sesiones activas BLE GATT Mi Home v2.
- **Convivencia con Xiaomi Home:** La S400 admite **un único cliente BLE autenticado a la vez**. Flujo obligatorio documentado en el Onboarding:
  1. Exportar primero el historial RGPD desde Xiaomi Smart Home (`account.xiaomi.com`).
  2. Extraer `MAC`, `ble_key` y `login_token` con `Xiaomi-cloud-tokens-extractor`.
  3. Eliminar la báscula de Xiaomi Home **sin hacer reset de fábrica** (un factory reset o re-emparejamiento rota las claves).

### 3.2 Nivel 1 — Anuncios Pasivos MiBeacon (`0xFE95`, objeto `0x6E16`)
- **Service UUID:** `0000fe95-0000-1000-8000-00805f9b34fb`.
- **Cabecera `frctrl` (bytes 0..1 LE):**
  - `version = frctrl >> 12` (debe ser `>= 4`, MiBeacon v4/v5).
  - `is_encrypted = (frctrl >> 3) & 1`.
  - `mac_included = (frctrl >> 4) & 1` (si `1`, 6 bytes de MAC invertida en `data[5..11]`).
  - `capability_included = (frctrl >> 5) & 1` (+1 byte; +1 byte adicional si `cap & 0x20`).
  - `object_included = (frctrl >> 6) & 1` (si `0`, paquete idle: usuario bajó de la báscula).
- **Contador de trama (`frame_counter`):** byte `4` (`0..255`).
- **Descifrado AES-128-CCM** (`key = ble_key`, `tag_length = 4`, `AAD = 0x11`):
  - `nonce (12 B) = MAC_invertida(6 B) || service_data[2..5](3 B: product_id + counter) || service_data[-7..-4](3 B: ext_counter)`
  - `ciphertext = service_data[payload_start .. -7]`, `MIC = service_data[-4:]`.
- **Objetos TLV descifrados:** `<u16 obj_type_LE><u8 obj_len><obj_bytes>`.
- **Objeto S400 (`0x6E16`, 9 bytes, `<BII`):**
  - `profile_id` (`u8`), `packed` (`u32`), `device_timestamp` (`u32`).
  - `mass = packed & 0x7FF` (si `mass == 0x7FF`, centinela "sin peso" en variante Pro → tratar como `0`; si no, `weight_kg = mass / 10.0`).
  - `hr_raw = (packed >> 11) & 0x7F` (válido si `0 < hr_raw < 127` → `heart_rate_bpm = hr_raw + 50`).
  - `imp = packed >> 18` (`imp / 10.0` Ω).
- **Convención Dual-Frecuencia (Regla Crítica de Nomenclatura):**
  - `mass == 0 && hr_raw == 0 && imp == 0`: la persona bajó de la báscula (reset de estabilización).
  - `mass != 0 && imp != 0`: impedancia de **baja frecuencia 50 kHz** (resistencia más alta, ej. ~489.5 Ω) → **`impedance_50khz_ohm`**.
  - `mass == 0 && hr_raw == 0 && imp != 0`: paquete final con impedancia de **alta frecuencia 250 kHz** (resistencia más baja, ej. ~444.7 Ω) y señal de estabilización → **`impedance_250khz_ohm`**.
  - **Nota:** En el dominio y BD se prohíben nombres ambiguos como `impedance_low` / `impedance_high` porque `miscale`/`ha-xiaomi-s400` los nombran por valor óhmico mientras `xiaomi-ble` los nombra por frecuencia.

### 3.3 Nivel 2 — GATT Autenticado Mi Home v2 (`Live` + `After-Weigh-In / Backfill`)

#### Características GATT del servicio `0xFE95`
| Alias | UUID | Dirección / Uso |
| :--- | :--- | :--- |
| `UPNP` | `00000010-0000-1000-8000-00805f9b34fb` | Opcodes cliente→báscula y resultado auth báscula→cliente |
| `AVCTP` | `00000017-0000-1000-8000-00805f9b34fb` | Notificaciones auxiliares (suscripción opcional) |
| `AVDTP` | `00000019-0000-1000-8000-00805f9b34fb` | Intercambio bidireccional multipaquete de autenticación |
| `VEND1A` | `0000001a-0000-1000-8000-00805f9b34fb` | Canal cifrado app→báscula (comandos MIoT) |
| `CMTP` | `0000001b-0000-1000-8000-00805f9b34fb` | Canal cifrado báscula→app (tramas Live, Final y eventos MIoT) |
| `VEND1C` | `0000001c-0000-1000-8000-00805f9b34fb` | Notificaciones auxiliares (suscripción opcional) |

#### Framing Multipaquete (chunks seguros de 18 bytes)
1. Emisor envía cabecera de 6 bytes: `00 00 00 <parcel_type> <frame_count_LE_2B>`.
2. Receptor responde `RCV_RDY` (`00 00 01 01`).
3. Emisor envía tramas `1..N` con formato `<seq_LE_2B><payload <= 18 B>` (espaciado 20–50 ms).
4. Receptor confirma con `RCV_OK` (`00 00 01 00`).

#### Handshake de Autenticación (Mi Home v2 Login)
1. Suscribir notificaciones en `UPNP`, `AVDTP`, `AVCTP`, `VEND1A`, `CMTP`, `VEND1C` y esperar ~300 ms.
2. Generar `app_rand` (16 bytes aleatorios CSPRNG).
3. Escribir `CMD_LOGIN` (`24 00 00 00`) en `UPNP`.
4. Escribir `CMD_SEND_KEY` (`00 00 00 0b 01 00`) en `AVDTP`, esperar `RCV_RDY`, enviar `app_rand` en parcela, esperar `RCV_OK`.
5. Recibir por `AVDTP` las parcelas `dev_rand` (16 B) y `remote_info` (32 B HMAC).
6. Derivar 64 bytes mediante **HKDF-SHA256**:
   - `IKM = login_token` (12 B), `salt = app_rand || dev_rand` (32 B), `info = "mible-login-info"`.
   - `dev_key = OKM[0..16]`, `app_key = OKM[16..32]`, `dev_iv = OKM[32..36]`, `app_iv = OKM[36..40]`.
7. Verificar `remote_info == HMAC-SHA256(dev_key, dev_rand || app_rand)`. Si no coincide → `BadTokenError`.
8. Calcular `our_info = HMAC-SHA256(app_key, app_rand || dev_rand)`.
9. Escribir `CMD_SEND_INFO` (`00 00 00 0a 02 00`) en `AVDTP`, esperar `RCV_RDY`, enviar `our_info`, esperar `RCV_OK`.
10. Esperar en `UPNP` confirmación `CFM_LOGIN_OK` (`21 00 00 00`). Errores: `23 00 00 00`, `e0..e3 00 00 00`.

#### Canal Cifrado Post-Login (`CMTP` / `VEND1A`)
- Estructura: `[iter_LE_2B][ciphertext + tag_4B]`.
- Algoritmo: **AES-128-CCM**, `tag_length = 4`, sin AAD.
- Nonce (12 B): `iv(4 B) || 00 00 00 00 || iter_LE(2 B) || 00 00` (`dev_iv`/`dev_key` en recepción `CMTP`; `app_iv`/`app_key` en envío `VEND1A`).

#### Payloads Descifrados
1. **Tramas CSV en vivo / final** (tras delimitador `0xA0`):
   - **Live (2 campos, ~0.3 s):** `<weight_x10>,<stable_0_1>`
   - **Final (32 campos):** `0,<profile_id>,1,<weight_x10>,<stable>,2,<unix_ts>,0..0,<imp_50khz_x10>,<imp_250khz_x10>`
2. **Mensajes MIoT-over-BLE** (`u16 (0x2<<12 | total_len)`, `u16 tid`, `u8 op`, `body` en little-endian):
   - **Solicitar registros offline (`siid=9, aiid=1`, `piid=4, uint8=0`):** `0e20 <tid_LE> 05 09 0100 01 0400 0110 00`.
   - Respuestas: `op=0x06` (`code=0`), evento conteo `siid=9, eiid=2 (piid=3)` y eventos de registros `siid=9, eiid=1 (piid=1)` separados por `_` (la báscula almacena hasta **160 pesajes**).
   - **Política de no-borrado por defecto:** **NO** enviar `end-of-reception` (`siid=9, aiid=2`) por defecto para evitar pérdida accidental de mediciones en la memoria interna de la S400.

#### Mapa de Campos del Registro Nativo Almacenado (33 enteros CSV, `fw 2.1.1_0006`)
| Índice | Campo | Transformación / Notas |
| :---: | :--- | :--- |
| `f[0]` | `record_index` | Índice interno del registro |
| `f[1]` | `account_id` | ID cuenta Xiaomi |
| `f[2]` | `profile_slot` | Slot usuario (`0` = no reconocido → sin evaluación nativa) |
| `f[4]` | `weight_kg` | `f[4] / 10.0` |
| `f[5]` | `heart_rate_bpm` | Válido si `30 <= f[5] <= 230` (`0` = no medido) |
| `f[7]` | `device_timestamp` | Unix timestamp (segundos) |
| `f[8]` | `fat_percent` | `f[8] / 10.0` (%) |
| `f[9]` | `muscle_mass_kg` | `f[9] / 10.0` (kg) |
| `f[10]` | `water_percent` | `f[10] / 10.0` (%) |
| `f[11]` | `bone_mass_kg` | `f[11] / 10.0` (kg) |
| `f[12]` | `visceral_fat` | Entero |
| `f[13]` | `protein_percent` | `f[13] / 10.0` (%) |
| `f[15]` | `bmi` | `f[15] / 10.0` |
| `f[16]` | `ideal_weight_kg` | `f[16] / 10.0` (kg) |
| `f[21]` | `bmr_kcal_day` | Entero (kcal/día) |
| `f[22]` | `body_type_code` | `-5..4` (ver tabla de tipos Xiaomi Home v31 abajo) |
| `f[23]` | `metabolic_age_years` | Entero (años) |
| `f[24]` | `body_score` | Entero (`0..100`) |
| `f[25]` | `muscle_percent` | `f[25] / 10.0` (%) |
| `f[26]` | `bone_percent` | `f[26] / 10.0` (%) |
| `f[27]` | `fat_mass_kg` | `f[27] / 10.0` (kg) |
| `f[28]` | `fat_free_mass_kg` | `f[28] / 10.0` (kg) |
| `f[29]` | `water_mass_kg` | `f[29] / 10.0` (kg) |
| `f[30]` | `protein_mass_kg` | `f[30] / 10.0` (kg) |
| `f[31]` | `impedance_50khz_ohm` | `f[31] / 10.0` (Ω, baja frecuencia, mayor resistencia) |
| `f[32]` | `impedance_250khz_ohm` | `f[32] / 10.0` (Ω, alta frecuencia, menor resistencia) |
| `f[3,6,14,17..20]` | *No identificados* | Preservados íntegramente en `raw_payload` para futuro análisis |

- **Tabla `body_type_code` nativa S400 (Xiaomi Home plugin v31):**
  `-5: lean`, `-4: underweight`, `-3: invisibly-obese`, `-2: slim-muscular`, `-1: slim`, `0: fit`, `1: muscular`, `2: overweight`, `3: athletic`, `4: obese`.
- **Casos borde:** Si `f[2] == 0` (usuario no reconocido) o `f[31] == 0 && f[32] == 0` (pesaje con calcetines), la báscula no evalúa composición corporal (solo peso y opcionalmente IMC); se aplica fallback local si hay impedancia.

### 3.4 Hallazgo Crítico: Estrategia de Captura `After-Weigh-In + Pasivo` vs `Live`
La auditoría de `ha-xiaomi-s400` demuestra que cuando un cliente mantiene una **conexión GATT activa durante el pesaje (modo Live)**, la S400:
- no identifica al perfil del usuario (`profile_id = 0`),
- **no** guarda su evaluación nativa (sin `body_score`, `body_type` nativo ni composición oficial de la báscula), y
- suprime el anuncio de frecuencia cardíaca hasta que se desconecta.

Por ello, `AndroidBleS400Transport` soportará **3 modos configurables**:
1. **After-Weigh-In + Pasivo `0xFE95` (Modo Recomendado por defecto):** permanece desconectado mientras el usuario se pesa; muestra el peso en pantalla descifrando anuncios pasivos `0xFE95` (y FC), detecta el fin del pesaje por cambio de `frame_counter`, espera ~10–12 s (o confirmación del usuario), conecta vía GATT autenticado, ejecuta `request-offline-data` (`siid=9, aiid=1`), importa la **evaluación nativa exacta de la S400** y desconecta.
2. **Live GATT Continuo + Backfill:** conecta antes de subirse para streaming de peso cada ~0.3 s + impedancia 50/250 kHz, calcula composición con fórmulas fallback locales y hace backfill de pesajes previos al iniciar sesión.
3. **Solo Pasivo `0xFE95` (Nivel 1 / Fallback sin `login_token`):** escucha anuncios cifrados con `ble_key` para peso, FC e impedancias 50/250 kHz y calcula composición con fórmulas fallback.

### 3.5 Máquina de Estados BLE (Solo Android)

```mermaid
stateDiagram-v2
    [*] --> idle
    idle --> checkingPermissions : startCapture()
    checkingPermissions --> scanning : permisos OK
    checkingPermissions --> error : permiso denegado / BT apagado
    scanning --> connecting : S400 detectada (GATT / After-Weigh-In)
    scanning --> idle : stopCapture()
    connecting --> authenticating : GATT conectado
    connecting --> error : timeout / fallo conexión
    authenticating --> liveStreaming : login OK (modo Live)
    authenticating --> backfilling : login OK (modo After-Weigh-In / Backfill)
    authenticating --> error : BadTokenError / timeout
    liveStreaming --> backfilling : trama final recibida
    liveStreaming --> disconnecting : stopCapture()
    backfilling --> disconnecting : registros leídos y persistidos
    backfilling --> error : timeout MIoT
    disconnecting --> idle : GATT cerrado en finally
    error --> scanning : backoff exponencial (5s..120s)
    error --> idle : error fatal (BadToken / sin permisos)
```

---

## 4. Modelo de Datos Local-First (SQLite `drift` en modo WAL)

Todas las operaciones de escritura se ejecutan primero en local dentro de transacciones atómicas SQLite con `PRAGMA journal_mode = WAL` y `PRAGMA foreign_keys = ON`.

### Tablas Principales
1. **`user_profiles`:** `uuid` (PK), `name`, `sex`, `birth_date`, `height_cm`, `scale_profile_slot`, `target_weight_kg`, `target_fat_percent`, `is_guest`, `updated_at_utc`, `deleted_at_utc`.
2. **`measurements`:**
   - Identidad y sincronización: `uuid` (PK, UUIDv4), `user_id` (FK), `measured_at_utc` (ISO-8601 UTC), `updated_at_utc`, `deleted_at_utc` (soft delete), `source_device_id`, `capture_source` (`ble_gatt_offline` | `ble_gatt_live` | `ble_passive` | `imported` | `manual` | `mock`), `evaluation_source` (`scale_native` | `formula_fallback` | `imported` | `manual`).
   - Métricas principales: `weight_kg`, `bmi`, `fat_percent`, `fat_mass_kg`, `muscle_mass_kg`, `muscle_percent`, `fat_free_mass_kg`, `water_percent`, `water_mass_kg`, `bone_mass_kg`, `bone_percent`, `visceral_fat`, `protein_percent`, `protein_mass_kg`, `bmr_kcal_day`, `ideal_weight_kg`, `heart_rate_bpm`.
   - Evaluación nativa S400: `metabolic_age_years`, `body_type_code`, `body_type_name`, `body_score`.
   - Sensores crudos: `impedance_50khz_ohm`, `impedance_250khz_ohm`, `impedance_ratio` (`250kHz / 50kHz`).
   - Metadatos y dedup: `is_outlier`, `note`, `frame_counter`, `device_timestamp`, `raw_payload`.
3. **`measurement_tags`:** `measurement_uuid` (FK), `tag` (`Ayunas`, `Post-entreno`, `Post-comida`, `Viaje`, etc.), `updated_at_utc`, `deleted_at_utc`.
4. **`sync_peers`:** `peer_device_id` (PK), `display_name`, `last_known_ip`, `port`, `last_sync_cursor_utc`, `paired_at_utc` (el secreto compartido de 256 bits se guarda exclusivamente en `flutter_secure_storage`, nunca en SQLite).
5. **`sync_outbox`:** `id` (PK), `target` (`lan_sync` | `health_connect`), `entity_type`, `entity_uuid`, `operation` (`upsert` | `delete`), `status` (`pending` | `in_progress` | `failed` | `done`), `retry_count`, `next_retry_at_utc`, `last_error`.
6. **`diagnostic_logs`:** `id` (PK), `timestamp_utc`, `category` (`BLE` | `Sync` | `Import` | `HealthConnect` | `DB`), `level`, `message_sanitized`.

### Índices y Backups Locales
- Índices obligatorios: `(user_id, measured_at_utc DESC)`, `(updated_at_utc)`, `(deleted_at_utc)`, `(user_id, device_timestamp)`.
- **Backups rotativos automáticos (5–7 copias):** antes de cada migración de esquema `drift` y antes de cada importación masiva (`HistoryImporter`), copiando el snapshot consistente (`VACUUM INTO`) en el directorio local privado de backups (excluido de Git).

---

## 5. Arquitectura de Sincronización (`SyncProvider` y Merge Determinista)

> **Estado:** Diseño propuesto en **ADR-005** — **pendiente de confirmación explícita del usuario** antes de implementar ningún código en Fase 3.

### 5.1 Contrato `SyncProvider` y Merge Determinista
- Intercambio de un `sync_bundle.json` versionado (`schema_version: 1`, `device_id`, `cursor_since_utc`, `generated_at_utc`, `profiles[]`, `measurements[]`, `tags[]`).
- **Resolución determinista por `uuid`:**
  - Si el `uuid` no existe localmente → insertar.
  - Si existe → gana el registro con mayor `updated_at_utc`; en empate exacto, desempate determinista por orden lexicográfico de `source_device_id`.
  - Los *soft deletes* (`deleted_at_utc != null`) se propagan como tombstones y no resucitan registros borrados.
- **Deduplicación semántica entre fuentes:** si dos registros distintos (distinto `uuid`) del mismo usuario caen dentro de `±120 s` y `±0.15 kg`, se fusionan priorizando la fuente de mayor riqueza (`ble_gatt_offline` > `ble_gatt_live` > `ble_passive` > `imported` > `manual`), conservando notas/etiquetas del usuario.

### 5.2 Propuesta Mejorada: LAN Sync Wi-Fi "Plus"
Sobre el diseño base solicitado por el usuario (PC servidor HTTP + mDNS + QR + `POST /sync`), se proponen cuatro mejoras clave para eliminar puntos frágiles reales en redes domésticas Windows/Android:
1. **Triple capa de descubrimiento:** mDNS (`_scales400._tcp`) + sonda **UDP Broadcast** en puerto `41400` (evita la fragilidad de Bonjour/mDNS en Windows y routers ISP) + **IP cacheada** con probe rápido `/health` + respaldo manual/QR (compatible también con Tailscale/WireGuard).
2. **Cifrado AEAD extremo a extremo en capa de aplicación (`AES-256-GCM` + anti-replay):** el QR entrega una clave PSK de 256 bits (`flutter_secure_storage`). Cada `POST /sync` cifra el bundle con `AES-256-GCM` (subclaves derivadas vía `HKDF-SHA256`, `nonce` de 12 B, `AAD = device_id|timestamp_utc|version`) y rechaza replays fuera de ventana `±5 min` o nonces repetidos. Cero dependencias de certificados X.509/OpenSSL en Windows, 100 % Dart puro y testeable en CI.
3. **Puerto TCP fijo configurable (por defecto `41401`):** evita que el Firewall de Windows solicite permiso en cada reinicio; el aviso aparece una sola vez (restringido a **Redes Privadas**).
4. **Sincronización incremental por cursor (`since_updated_at`):** transfiere solo deltas en <200 ms, manteniendo botón de "Sincronización completa" como rescate.

---

## 6. Importadores, Exportadores y Health Connect

- **Importadores (`HistoryImporter`):**
  1. `XiaomiExportImporter`: lectura de `.csv` / `.json` de exportación oficial RGPD de Xiaomi Smart Home / Mi Fitness / Zepp Life, con autodetección y mapeo manual de columnas.
  2. `UniversalSpreadsheetImporter`: `.csv` / `.xlsx` con previsualización, soporte de separador decimal europeo (`,` / `.`) y plantilla descargable.
  3. `HealthConnectOneTimeImporter` (solo Android): importación puntual histórica.
  - Siempre muestran resumen previo (`X nuevos, Y duplicados omitidos, Z errores`), ejecutan backup automático SQLite previo y **no** re-suben masivamente histórico antiguo a Health Connect por defecto.
- **Exportadores:** generación en 1 clic de `.xlsx` (hoja de mediciones + hoja resumen mensual) y `.csv`.
- **Health Connect (`ExternalHealthGateway`, solo Android):** escritura idempotente vía `sync_outbox` de `WeightRecord`, `BodyFatRecord`, `LeanBodyMassRecord`, `BoneMassRecord`, `BodyWaterMassRecord` y `HeartRateRecord`, dejando lista la interfaz para un futuro conector directo a Huawei Health Kit REST API.

---

## 7. Seguridad, Privacidad y Sanitización

- **Almacenamiento seguro:** `MAC`, `ble_key`, `login_token` y `lan_sync_secret` viven exclusivamente en `flutter_secure_storage` (Android Keystore / Windows Credential Manager).
- **Sanitización automática de logs:** el logger central aplica filtros regex/estructurados antes de escribir en `diagnostic_logs` o consola, enmascarando direcciones MAC (`AA:BB:**:**:**:FF`), claves hexadecimales `>= 16` chars (`ble_key`, `login_token`), tokens Bearer/PSK y payloads cifrados.
- **Red en Android:** en caso de confirmarse LAN Sync Wi-Fi "Plus", `network_security_config.xml` restringirá cualquier tráfico HTTP únicamente a rangos privados RFC1918 (mientras el payload viaja cifrado con `AES-256-GCM`).
