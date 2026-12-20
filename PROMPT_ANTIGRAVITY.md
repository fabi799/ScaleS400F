# Prompt Maestro para Google Antigravity — Proyecto ScaleS400 Local (Android BLE + Windows Analytics + LAN Wi-Fi Sync) [v5]

> **Instrucciones de uso:** Este es el documento de especificación maestra del proyecto. Para arrancarlo cómodamente en Antigravity, pega el texto corto de `PROMPT_LANZADOR.md` en el chat tras abrir la carpeta `ScaleS400Local` y ejecutar `instalar_repos.bat`.

---

Actúa como un **Arquitecto de Software Senior, Ingeniero BLE/IoT (Android), Especialista en CI/CD (GitHub Actions) y Diseñador/Desarrollador UI/UX Multiplataforma**. Vamos a construir desde cero una aplicación profesional, **local-first**, ultraestable, intuitiva, visualmente cuidada y multiplataforma (**Android + Windows PC**) para leer, descifrar, importar, analizar, graficar y sincronizar todos los datos de mi báscula **Xiaomi Body Composition Scale S400** (`MJTZC01YM` / `yunmai.scales.ms104`), sin depender de la nube de Xiaomi.

Antes de escribir código de producción, lee cuidadosamente todos los requisitos, audita los repositorios de referencia que ya tengo descargados en `./repos_referencia/` y establece primero la estructura de gobernanza, `.gitignore`, especificaciones de **GitHub Actions** y registro del proyecto.

---

## 1. Arquitectura de Plataformas y Alcance (División Inteligente)

Para maximizar la estabilidad y evitar cuellos de botella innecesarios con la pila Bluetooth de escritorio, el proyecto adopta una **separación clara de responsabilidades por plataforma** compartiendo el 100 % del núcleo de dominio, base de datos, gráficas y sincronización:

1. **Android (Móvil — Capturador Principal + App Diaria):**
   - **Única plataforma con pila BLE real** (`flutter_blue_plus`) para conectarse a la Xiaomi S400 en el baño sin fricción.
   - Incluye el **Modo Pesaje Rápido**, **Onboarding BLE**, **Android Health Connect** (puente automático hacia Huawei Health vía Health Sync), visualización móvil ergonómica para una mano, importación/exportación y botón de sincronización directa hacia el PC.
2. **Windows PC (Escritorio — Centro de Visualización, Analítica y Servidor Local de Sync):**
   - **Sin código ni dependencias BLE nativas en Windows** (la capa BLE se abstrae tras una interfaz `ScaleTransport` cuya implementación real solo se registra en Android, mientras Windows usa `DesktopReadOnlyTransport` / `MockScaleTransport` para pruebas).
   - Diseñada como un **dashboard analítico de escritorio**: layout multipanel ancho, gráficas comparativas detalladas (Día / Semana / Mes / Año / Calendario), inspector profundo de sensores crudos (impedancias 50 kHz / 250 kHz, ratio y FC), comparador de fechas/meses, gestión cómoda de notas/etiquetas, importación de históricos antiguos y exportación en 1 clic a **Excel (`.xlsx`) / `.csv`**.
   - Permite registrar pesajes manuales si se desea, dejando claro que la captura Bluetooth directa se realiza desde Android.
3. **Núcleo Común (Compartido al 100 %):**
   - Base de datos SQLite local (`drift` en modo WAL), motor de composición corporal, agregaciones temporales, importadores, motor de sincronización desacoplado (`SyncProvider`) con merge determinista y sistema de diseño Material 3.
4. **Enfoque MVP Incremental:** Priorizamos llegar rápido a una app 100 % funcional con datos reales (Fases 1–3) antes de añadir funciones secundarias de pulido (Fase 4).

---

## 2. Repositorios de Referencia en Local (`./repos_referencia/`)

En la carpeta `./repos_referencia/` tienes clonados repositorios open-source que ya han resuelto partes críticas del protocolo de la Xiaomi S400. **Audítalos en la Fase 0 antes de diseñar la capa BLE y de cálculo:**

- `repos_referencia/ha-xiaomi-s400` (*Apache-2.0*): **Referencia clave.** Documenta tanto el **modo Live** (peso en tiempo real cada ~0.3 s + doble impedancia) como el **modo After-Weigh-In / Backfill**, donde se leen las mediciones almacenadas en la memoria interna de la S400 incluyendo la **evaluación propia de la báscula** (grasa, músculo, agua, proteína, hueso, grasa visceral, TMB, edad metabólica, body type, body score y frecuencia cardíaca).
- `repos_referencia/xiaomi-s400-live`: Referencia limpia en Python (`bleak`) del handshake BLE GATT autenticado Mi Home v2 (`UPNP 0x10`, `AVDTP 0x19`, `CMTP 0x1b`, `VEND1A 0x1a`, derivación `HKDF-SHA256` con `mible-login-info`, `HMAC-SHA256` y descifrado `AES-CCM`).
- `repos_referencia/miscale` (*MIT*): Decodificador de anuncios pasivos BLE (MiBeacon `0xFE95` + AES-128-CCM con `ble_key` de 32 hex) y fórmulas fallback de composición corporal a partir de peso, impedancia, sexo, edad y altura.
- `repos_referencia/ScaleLauncher` (*GPL-3.0*): Referencia arquitectónica en Android para conexión BLE GATT autenticado con S400, escritura en Health Connect y gestión de cola/deduplicación. *(Atención a licencia GPL-3.0: úsalo únicamente para estudiar el protocolo y flujo; no copies código fuente literalmente si el proyecto usará licencia MIT o privada).*
- `repos_referencia/Xiaomi-cloud-tokens-extractor`: Herramienta de referencia para extraer inicialmente la dirección MAC, el `login_token` (24 caracteres hex / 12 bytes) y la `ble_key` (32 caracteres hex / 16 bytes) desde Xiaomi Cloud (con soporte 2FA/captcha).
- `repos_referencia/xiaomi-ble`: Referencia de parseo de tramas MiBeacon (`0xFE95`).
- `repos_referencia/openScale` (*GPL-3.0*): Referencia de UX, métricas derivadas, objetivos, tendencias y formato CSV. *(Misma regla de licencia: estudiar fórmulas públicas y diseño, sin copiar código GPL).*
- `repos_referencia/mi-scale-exporter`: Referencia en C#/.NET MAUI de soporte S400 y notas prácticas sobre convivencia con Xiaomi Home.
- `repos_referencia/ble-scale-sync`: Referencia de arquitectura de adaptadores multi-báscula y sincronización externa.

---

## 3. Stack Técnico Recomendado

### Stack Principal: **Flutter (Dart)** — Android + Windows
- **UI & Gráficas:** Material 3 en modo oscuro profesional (con selector Claro/Oscuro/Sistema y layout responsivo móvil/escritorio) + `fl_chart` (100 % open source) para gráficas interactivas con tooltips y múltiples series.
- **Gestión de Estado:** `flutter_riverpod`.
- **Base de Datos Local:** SQLite vía `drift` en **modo WAL** (tipado fuerte, transacciones atómicas, migraciones versionadas y queries reactivas).
- **BLE (Solo Android):** `flutter_blue_plus` aislado tras una interfaz de plataforma (`ScaleTransport`), sin inicializar ni compilar lógica BLE en Windows.
- **Criptografía (Núcleo Dart puro, 100 % testeable en unit tests):** `cryptography` / `pointycastle` para `HKDF-SHA256`, `HMAC-SHA256` y `AES-128-CCM`.
- **Red Local (LAN Sync):** Servidor HTTP ligero en Windows (`shelf` / `dart:io`), descubrimiento mDNS (`bonsoir` / `multicast_dns`) y escaneo/generación de QR para emparejamiento inicial.
- **Exportación / Importación:** `excel` (`.xlsx`) y `csv` (`.csv`).
- **Salud Android:** Paquete `health` (Android Health Connect) con permisos de lectura y escritura.
- **Almacenamiento seguro de secretos:** `flutter_secure_storage` (Keystore en Android / Credential Manager en Windows) para guardar `MAC`, `login_token`, `ble_key` y secretos de emparejamiento LAN.

---

## 4. Requisitos Funcionales Detallados

### A. Protocolo BLE Xiaomi S400 (SOLO ANDROID + Simulador Multiplataforma)
1. **Desacoplamiento por plataforma:**
   - Definir `ScaleTransport` con tres implementaciones: `AndroidBleS400Transport` (real, solo Android), `MockScaleTransport` (simulador disponible en Android y Windows para desarrollo/pruebas) y `DesktopNoBleTransport` (Windows producción).
2. **Implementación incremental de captura S400 (Android):**
   - **Nivel 1 (Captura rápida y estable — Modo Pasivo `0xFE95`):** Escucha de anuncios BLE cifrados con `ble_key` (32 hex) + AES-128-CCM para capturar peso, impedancia 50 kHz, impedancia 250 kHz y FC, aplicando fórmulas fallback locales de composición corporal.
   - **Nivel 2 (Fidelidad completa — Modo GATT Autenticado Mi Home v2):** Autenticación con `MAC` + `login_token` (24 hex) para **Lectura Live** (~0.3 s) y **After-Weigh-In / Backfill** de la memoria interna de la báscula con su **evaluación nativa oficial** (grasa, músculo, agua, proteína, hueso, grasa visceral, TMB, edad metabólica, body type, body score y FC).
   - **Regla de validación:** Toda la capa criptográfica y de parseo binario debe construirse en Dart puro con tests unitarios en verde (usando fixtures reales/sintéticos) **antes** de conectarla a la UI de Android.
3. **Deduplicación inteligente:** Evitar duplicados por `frame_counter`, timestamp del dispositivo y ventana de tolerancia (±2 min y peso coincidente).
4. **Onboarding BLE en Android:** Guía paso a paso para obtener MAC, `login_token` y `ble_key`, recordando exportar primero el historial de Xiaomi Smart Home y eliminar el dispositivo de Xiaomi Home **sin hacer factory reset**.
5. **Modo Simulador / Mock (OBLIGATORIO desde Fase 1 en Android y Windows):**
   - Sesiones simuladas en vivo (3–5 s hasta estabilizar) + generador de **12 meses de histórico sintético** con tendencia realista de recomposición corporal y fluctuación diaria de agua.

### B. Sincronización Móvil ↔ PC — **LAN Sync por Wi-Fi (Preferencia Principal)** + Regla de Propuesta Previa

Todo se guarda primero en SQLite local con `uuid` (v4), `measured_at` (UTC ISO-8601), `updated_at`, `deleted_at` (soft delete) y `source_device`. La sincronización se diseña tras una interfaz desacoplada **`SyncProvider`** que intercambia un paquete estándar versionado (`sync_bundle.json`) aplicando un algoritmo de **merge determinista** (por `uuid` + `updated_at`, preservando *soft deletes* y sin sobrescribir ciegamente registros de otro dispositivo).

#### Diseño Base Preferido por Defecto: **LAN Sync por Wi-Fi Local**
1. **Roles claros (PC servidor, Android cliente):**
   - La app de **Windows** levanta un servidor HTTP local mientras está abierta (o mediante un interruptor/botón de escucha), evitando depender de procesos en segundo plano en Android.
   - La app de **Android** inicia la sincronización con un botón **"Sincronizar con PC"** (y opción de auto-sincronizar al abrir si detecta el PC en el Wi-Fi de casa).
2. **Emparejamiento seguro en 1 paso (QR + token compartido):**
   - La primera vez, Windows genera un código QR con su IP local, puerto y un **token secreto aleatorio de alta entropía** (almacenado en `flutter_secure_storage` en ambos dispositivos).
   - Todas las peticiones se autentican con dicho token (y preferiblemente payload cifrado o HMAC-SHA256) para que ningún otro dispositivo de la red pueda leer ni modificar datos de salud.
3. **Descubrimiento automático sin sufrir cambios de IP:**
   - Publicar el servicio de Windows vía **mDNS** (`_scales400._tcp`) para que Android descubra el PC automáticamente aunque el router cambie la IP local, manteniendo la introducción manual de IP y el re-escaneo de QR como respaldo fiable.
4. **Merge bidireccional atómico en una sola petición (`POST /sync`):**
   - Android envía su `sync_bundle.json` (o delta desde la última marca de tiempo); Windows ejecuta el merge determinista dentro de una transacción SQLite y devuelve el bundle unificado en la misma respuesta para que ambos dispositivos queden idénticos en menos de 1 segundo.
5. **Experiencia clara con el Firewall de Windows:**
   - Incluir una nota breve en la UI de Windows recordando permitir el acceso **solo en redes privadas** cuando salga el aviso del Firewall de Windows.

#### Regla Crítica — Propón Mejoras y Pregúntame Antes de Implementar Nada
> **IMPORTANTE:** Aunque **LAN Sync por Wi-Fi** es la opción que más me convence ahora mismo por privacidad, velocidad y cero cuentas externas, **evalúa críticamente este diseño en la Fase 0**.
> - Si tienes **una idea mejor para el propio LAN Sync** (por ejemplo: protocolo de descubrimiento más fiable en redes domésticas donde mDNS a veces falla, cifrado en tránsito tipo TLS autofirmado/Noise/AES-GCM, sincronización incremental por cursores, o manejo de puertos/firewall en Windows), **propónmela**.
> - Si consideras que existe **otro método de sincronización claramente más conveniente** para mi flujo (por ejemplo: Carpeta compartida con Syncthing-Fork, Repositorio privado de GitHub con PAT, WebDAV/Cloudflare R2, o un híbrido LAN + respaldo), **preséntame tu comparativa honesta con pros y contras**.
> - **NO implementes ningún código de sincronización (ni de Fase 1) sin presentarme primero tus propuestas y recibir mi confirmación explícita.**

#### Exportación Complementaria
- Independientemente del `SyncProvider` elegido, incluir siempre exportación en 1 clic a **Excel (`.xlsx`)** (con formato limpio y pestaña resumen mensual) y a **`.csv`**.

### C. Dashboard, Gráficas, Vistas Semana / Mes / Año y Todas las Métricas
1. **Pantalla Principal (Overview / Hoy):**
   - Tarjeta hero con último peso, fecha/hora, estado de sincronización y **tendencia real (Media Móvil de 7 días — SMA/EMA 7d)**.
   - Deltas rápidos (`vs. ayer`, `vs. media 7d`, `vs. hace 30d`), racha de registros y ritmo estimado (`kg/semana`).
   - Progreso visual hacia **peso objetivo** y **% grasa objetivo**.
   - **Todas las métricas de la S400 en tarjetas interactivas:**
     - **Principales:** Peso (kg), % Grasa Corporal, Masa Grasa (kg), Masa Muscular (kg), Masa Magra (kg), Agua Corporal (%), Grasa Visceral, Masa Ósea (kg), Proteína (%), TMB (kcal), IMC y Frecuencia Cardíaca (bpm).
     - **Evaluación nativa S400:** **Edad Metabólica**, **Tipo Corporal (*Body Type*)** y **Puntuación Corporal (*Body Score*)**.
     - **Sensores Crudos:** Impedancia de Baja Frecuencia (**50 kHz**), Impedancia de Alta Frecuencia (**250 kHz**) y ratio entre ambas (proxy de balance hídrico intra/extracelular).
   - **Detalle individual de cada característica:** Al pulsar cualquier métrica, abrir su panel de detalle con barra de **rangos saludables (*Bajo / Óptimo / Alto* según edad, altura y sexo)**, explicación breve y su propia gráfica filtrable por **Día / Semana / Mes / Año**.
2. **Módulo de Gráficas Avanzadas (El punto fuerte en Windows PC y accesible en Android):**
   - **Ventanas móviles continuas:** `7D`, `30D`, `90D`, `6M`, `1A`, `Todo`.
   - **Agrupación real por calendario (Semana / Mes / Año):** Navegable con `< Anterior | Siguiente >` para ver cada semana (L–D), cada mes concreto (*Octubre vs. Noviembre*) y el año completo mes a mes (media, mínimo y máximo mensual).
   - **Gráfica de Peso:** Puntos diarios semitransparentes + línea suave de **media móvil de 7 días** + línea discontinua de objetivo.
   - **Gráfica de Composición Corporal:** Comparativa configurable (ej. Peso vs. % Grasa o Masa Muscular vs. Masa Grasa).
   - **Vista de Sensores Crudos (Modo Técnico):** Evolución de Impedancia 50 kHz, 250 kHz, ratio 250/50 kHz y Frecuencia Cardíaca.
   - **Interactividad completa:** Crosshair/tooltip exacto, zoom/pan suave y resumen estadístico del periodo (mínimo, máximo, media, mediana, desviación estándar y cambio neto).
3. **Historial, Calendario y Comparador:**
   - **Vista Calendario mensual** marcando días con pesaje.
   - Lista cronológica filtrable por rango, mes/año, origen (`BLE Pasivo`, `BLE GATT`, `Backfill S400`, `Importado`, `Manual`) y etiquetas (`Ayunas`, `Post-entreno`, `Post-comida`, `Viaje`).
   - Notas, marca de pesaje **atípico** (excluible de la tendencia sin borrarlo), edición manual y borrado con **Deshacer (Undo)** + *soft delete*.
   - **Comparador lado a lado:** Comparar dos fechas concretas o dos meses con deltas exactos en todas las métricas.

### D. Experiencia de Usuario (UI/UX Intuitiva, Agradable y Pulida)
- **Sistema de diseño cuidado:** Modo oscuro profundo con superficies elevadas sutiles y modo claro limpio (contraste **WCAG AA**), cifras tabulares (`tabularFigures`) en todos los valores numéricos y código de color semántico calmado.
- **Modo Pesaje Rápido (Android):** Botón principal siempre accesible en 1 toque, pantalla con números gigantes legibles de pie, animación de estabilización, feedback háptico suave al fijar peso y etiquetado rápido en 1 toque (`Ayunas`, `Normal`, `Post-entreno`).
- **Experiencia Escritorio (Windows PC):** Barra lateral fija (`NavigationRail`/Sidebar), vista multipanel (gráfica principal amplia + panel lateral de métricas/sensores + tabla filtrable), hover tooltips precisos y atajos de teclado (`Ctrl+R` sincronizar, `Ctrl+E` exportar Excel, `Ctrl+I` importar).
- **Detalles de calidad:** *Skeleton loaders*, estados vacíos accionables, mensajes de error claros y humanos, modo invitado y personalización del Dashboard (en Fase 4).

### E. Importación de Históricos Antiguos (Migración Inicial)
Sección **Importar Datos** en Ajustes con arquitectura por adaptadores (`HistoryImporter`):
1. **Importador Xiaomi (Smart Home / Mi Fitness / Zepp Life):** Lectura de archivos `.csv` y `.json` de la exportación oficial RGPD de Xiaomi (`account.xiaomi.com` → Smart Home), con detección automática y ajuste manual de columnas si hiciera falta.
2. **Importador Universal `.csv` / `.xlsx`:** Previsualización de filas, mapeo visual de columnas, soporte de decimales europeos (`,` / `.`) y plantilla `.csv` descargable.
3. **Importador desde Health Connect (Android):** Lectura puntual (*one-time import*) de registros históricos ya presentes en el teléfono.
4. **Seguridad al importar:** Resumen previo ("X nuevos, Y duplicados omitidos, Z errores"), **backup automático de SQLite** antes de confirmar, deduplicación por timestamp/peso y **sin** re-subir masivamente registros antiguos a Health Connect por defecto.

### F. Integración con Health Connect (Solo Android — Puente a Huawei Health)
- Opción activable en Ajustes de Android para escribir automáticamente cada medición confirmada (`WeightRecord`, `BodyFatRecord`, `LeanBodyMassRecord`, `BoneMassRecord`, `BodyWaterMassRecord`, `HeartRateRecord`).
- Guía integrada sobre la configuración con **Health Sync** (`Health Connect → Huawei Health`) y botón de prueba de permisos/escritura.
- Interfaz `ExternalHealthGateway` desacoplada para futura integración opcional con Huawei Health Kit REST API.

---

## 5. Estabilidad, Fiabilidad, Rendimiento y Diagnóstico

1. **Máquina de Estados BLE Explícita (Android):** Estados (`idle`, `checkingPermissions`, `scanning`, `connecting`, `authenticating`, `liveStreaming`, `backfilling`, `disconnecting`, `error`), timeouts explícitos, *backoff* exponencial y limpieza garantizada de conexiones GATT en `finally`. Gestión completa de permisos Android 12+ (`BLUETOOTH_SCAN`, `BLUETOOTH_CONNECT`).
2. **Integridad de Datos y Backups Locales Automáticos:** SQLite en **modo WAL**, transacciones atómicas, migraciones testeadas y copias locales rotativas (5–7 backups) antes de migraciones o importaciones masivas, más botón manual de **Exportar / Restaurar copia completa**.
3. **Patrón Outbox (Cola Offline Idempotente):** Las operaciones de sincronización (`SyncProvider`) y Health Connect nunca bloquean el guardado local; se encolan en `sync_outbox` y se reintentan limpiamente cuando el PC o el servicio esté disponible.
4. **Captura Global de Errores y Logs Sanitizados:** Manejo global de excepciones + visor de logs en Ajustes (filtrable por `BLE`, `Sync`, `Import`, `HealthConnect`) que **enmascara automáticamente** MACs, `ble_key`, `login_token` y tokens de emparejamiento.
5. **Fluidez 60 FPS y Tests:** Consultas indexadas, agregaciones optimizadas y *downsampling* inteligente en rangos largos (`1A`/`Todo`). Tests unitarios obligatorios para criptografía/parser BLE, composición corporal, agregaciones semana/mes/año, merge determinista, protocolo LAN Sync e importadores.

---

## 6. Control de Versiones (Mi GitHub), `.gitignore`, GitHub Actions y Gobernanza

### A. Repositorio Git y `.gitignore` Estricto
- Inicializar Git si no existe, dejar preparado el remoto (`git remote add origin <MI_URL_GITHUB>`) y usar **Conventional Commits** (`feat:`, `fix:`, `docs:`, `refactor:`, `test:`, `chore:`, `ci:`).
- Mantener el `.gitignore` de la raíz excluyendo siempre `repos_referencia/`, `exports/`, `backups/`, `logs/`, bases de datos locales (`*.db`, `*.sqlite`), `.env*`, credenciales/PATs/OAuth, keystores (`*.jks`, `*.keystore`) y compilados.

### B. Especificaciones Obligatorias de GitHub Actions (CI/CD)
Usar las plantillas de `templates/github_workflows/` y activarlas en `.github/workflows/` de forma ordenada (en Fase 1 para `ci.yml` y Fase 4 para `release.yml`):
1. **`ci.yml` (`push` a `main` y `pull_request`):**
   - `concurrency` (`cancel-in-progress: true`), `paths-ignore` para documentación (`**.md`, `docs/**`, `LICENSE`, `instalar_repos.bat`), cachés de Flutter y Gradle, `permissions: contents: read`.
   - Jobs: `analyze-and-test` (`ubuntu-latest`: formato, `flutter analyze --fatal-infos`, `flutter test --coverage`), `build-android` (`ubuntu-latest`: APK debug) y `build-windows` (`windows-latest`: Release ZIP portable).
2. **`release.yml` (tags `v*.*.*` y `workflow_dispatch`):**
   - Re-ejecuta tests, compila en paralelo **Android Release APK** (firma desde GitHub Repository Secrets: `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`) y **Windows Portable ZIP**, genera `SHA256SUMS.txt` y publica el **GitHub Release** (`permissions: contents: write`).
3. **Política de Secretos:** Nunca subir secretos al repo; documentar todos los GitHub Secrets necesarios en `docs/GITHUB_ACTIONS.md`.

### C. Sistema de Registro y Handoff para Agentes (OBLIGATORIO)
Crear y mantener actualizados en cada hito:
- `AGENTS.md`, `HANDOFF.md`, `.agent/rules/project-rules.md`, `docs/ARCHITECTURE.md`, `docs/GITHUB_ACTIONS.md`, `docs/DECISIONS.md` (ADRs), `docs/ROADMAP.md` y `CHANGELOG.md`.

---

## 7. Plan de Ejecución por Fases (MVP Realista Primero)

Trabaja de forma incremental, verificable y dejando todo compilando en cada fase:

- **Fase 0 — Auditoría, Arquitectura, Propuesta de Sync y Gobernanza (EMPEZAR AQUÍ — SIN CÓDIGO DE PRODUCCIÓN TODAVÍA):**
  1. Inspecciona `./repos_referencia/` y resume los hallazgos clave del protocolo BLE de la S400 (paquetes pasivos `0xFE95`, handshake GATT Mi Home v2, formato de credenciales y campos de evaluación nativa).
  2. Revisa `.gitignore` y `templates/github_workflows/`, y crea/completa `AGENTS.md`, `HANDOFF.md`, `.agent/rules/project-rules.md`, `docs/ARCHITECTURE.md`, `docs/GITHUB_ACTIONS.md`, `docs/DECISIONS.md`, `docs/ROADMAP.md` y `CHANGELOG.md`.
  3. **Revisión crítica de sincronización:** Evalúa mi preferencia inicial (**LAN Sync por Wi-Fi**: PC servidor HTTP + mDNS + emparejamiento por QR + `POST /sync`). Si tienes una idea mejor (tanto para mejorar el propio LAN Sync como una alternativa superior), preséntamela con pros y contras claros.
  4. **Detente antes de escribir código de la Fase 1** y pregúntame confirmación explícita sobre: (a) la arquitectura y sincronización definitiva (LAN Wi-Fi vs. tu propuesta si planteas una mejora) y (b) la URL de mi repositorio de GitHub.
- **Fase 1 — MVP Base: Núcleo Local, Simulador 12M, UI Profesional (Android + Windows) y CI:**
  - Crear proyecto Flutter (Android + Windows) con `ScaleTransport` desacoplado (sin BLE en Windows), activar `.github/workflows/ci.yml` y validar build verde en ambas plataformas.
  - Implementar SQLite (`drift` WAL + backups), motor de composición corporal, simulador de 12 meses, Dashboard con todas las métricas S400 (incluyendo Edad Metabólica, Body Type y Body Score), gráficas interactivas (Día / Semana / Mes / Año), detalle individual con rangos saludables y tests unitarios.
- **Fase 2 — MVP Real en Android: Motor BLE Xiaomi S400:**
  - Implementar primero la criptografía y parsers en Dart puro con tests unitarios en verde (Nivel 1: Pasivo `0xFE95`; Nivel 2: GATT autenticado Live + After-Weigh-In/Backfill).
  - Conectar `AndroidBleS400Transport` (máquina de estados, permisos Android 12+, limpieza GATT), Modo Pesaje Rápido, Onboarding BLE y visor de logs sanitizados. *(Al cerrar Fase 2 la app ya reemplaza a Xiaomi Home en el día a día).*
- **Fase 3 — Migración de Histórico, Sincronización Móvil ↔ PC (Confirmada) y Puente Huawei Health:**
  - Importador de históricos antiguos (Xiaomi Smart Home / Mi Fitness / Zepp Life + universal `.csv`/`.xlsx` + lectura puntual Health Connect).
  - Motor de merge determinista + `sync_outbox` + implementación del mecanismo de sincronización aprobado tras la Fase 0 (por defecto LAN Sync por Wi-Fi) + exportación en 1 clic a `.xlsx` / `.csv`.
  - Escritura automática en Android Health Connect (puente a Huawei Health vía Health Sync).
- **Fase 4 — Pulido Pro, Conectores Secundarios y Release Workflow:**
  - Vista Calendario mensual, comparador lado a lado, modo invitado, personalización del Dashboard, conectores opcionales adicionales si se desean, QA de estabilidad y activación de `.github/workflows/release.yml`.

**Empieza ahora por la Fase 0.**
