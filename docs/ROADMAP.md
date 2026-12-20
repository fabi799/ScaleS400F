# ROADMAP.md — Plan de Ejecución por Fases (ScaleS400 Local)

Hoja de ruta incremental orientada a **MVP realista primero**: llegar rápidamente a una aplicación estable y verificada con datos reales (Fases 1–3) antes de añadir pulido avanzado y automatización de releases (Fase 4).

---

## Prerrequisitos de Entorno Local (Detectados en Fase 0)

Antes de ejecutar builds locales en **Fase 1**, verificar en este PC Windows:
- [x] **Git instalado:** `git version 2.56.1.windows.2` detectado.
- [ ] **Configuración Git + Remoto:** configurar `git config --global user.name`, `user.email`, inicializar repositorio (`git init -b main`) y conectar `origin` con la URL de GitHub del usuario.
- [ ] **Flutter SDK (stable):** **no detectado en `PATH`** ni rutas estándar (`C:\src\flutter`, `C:\flutter`, `%USERPROFILE%\flutter`). Necesario para `flutter pub get`, `flutter test`, `flutter analyze` y builds locales.
- [ ] **Visual Studio 2022 (Desktop development with C++):** requerido por Flutter para compilar la app nativa de Windows (`flutter build windows --release`).
- [ ] **Android SDK + JDK 17:** requerido para compilar/instalar localmente el APK de Android (GitHub Actions compila ambos objetivos en la nube en cualquier caso).

---

## Fase 0 — Auditoría, Arquitectura, Propuesta de Sync y Gobernanza *(COMPLETADA)*
- [x] Verificar los 9 repositorios clonados en `repos_referencia/` y auditar sus licencias reales.
- [x] Documentar el contrato BLE completo de la Xiaomi S400 (`Pasivo 0xFE95 / 0x6E16`, `GATT Mi Home v2`, `Live`, `After-Weigh-In / Backfill` de 33 campos, nomenclatura `50 kHz / 250 kHz`).
- [x] Diseñar arquitectura desacoplada Android BLE vs Windows Analytics sin pila BLE (`docs/ARCHITECTURE.md`).
- [x] Evaluar críticamente LAN Sync por Wi-Fi y proponer mejoras (**LAN Sync Wi-Fi "Plus"**) + comparativa frente a alternativas (`docs/DECISIONS.md` ADR-005).
- [x] Auditar `.gitignore` y plantillas `templates/github_workflows/` (`docs/GITHUB_ACTIONS.md`).
- [x] Completar gobernanza: `AGENTS.md`, `HANDOFF.md`, `.agent/rules/project-rules.md`, `docs/ROADMAP.md`, `CHANGELOG.md`.
- **Puerta de salida (Gate):** Confirmación explícita del usuario sobre arquitectura/sync (ADR-005), URL de GitHub y disponibilidad de Flutter SDK antes de escribir código de Fase 1.

---

## Fase 1 — MVP Base: Núcleo Local, Simulador 12M, UI Profesional (Android + Windows) y CI
**Objetivo:** App compilando y pasando tests en Android y Windows con 12 meses de datos sintéticos realistas y analítica completa.
- **Entregables:**
  1. Inicializar Git + remoto GitHub + crear esqueleto Flutter (`android`, `windows`) con `ScaleTransport` desacoplado (`DesktopNoBleTransport` + `MockScaleTransport`, sin BLE en Windows).
  2. Activar `.github/workflows/ci.yml` (con versión de Flutter fijada) y validar pipeline en verde.
  3. Base de datos SQLite (`drift` WAL), tablas principales, índices y backups rotativos automáticos.
  4. Motor de composición corporal (fórmulas fallback + soporte de evaluación nativa S400 + rangos saludables según edad, altura y sexo).
  5. Simulador de 12 meses + sesiones simuladas en vivo (3–5 s) operativo en Android y Windows.
  6. UI Material 3 (Dark/Light, `tabularFigures`, responsivo móvil + sidebar multipanel en Windows):
     - Dashboard Hoy con todas las métricas S400 (incluidas Edad Metabólica, Body Type y Body Score), media móvil 7d, deltas y progreso a objetivos.
     - Gráficas interactivas (`fl_chart`): ventanas `7D / 30D / 90D / 6M / 1A / Todo`, navegación por calendario **Semana / Mes / Año**, Peso + SMA 7d, Composición Corporal y Sensores Crudos (`50 kHz / 250 kHz / ratio / FC`).
     - Detalle individual por métrica con barra de rangos saludables.
  7. Tests unitarios de dominio, composición corporal, agregaciones y BD.
- **Criterio de salida (DoD):** `dart format`, `flutter analyze --fatal-infos`, `flutter test --coverage`, build Android Debug y Windows Release en verde.

---

## Fase 2 — MVP Real en Android: Motor BLE Xiaomi S400
**Objetivo:** Sustituir a Xiaomi Home en el día a día capturando pesajes reales de la S400 desde Android.
- **Prerrequisito del usuario:** Extraer `MAC`, `ble_key` (32 hex) y `login_token` (24 hex) con `Xiaomi-cloud-tokens-extractor` (tras exportar el histórico de Xiaomi Smart Home) y quitar la báscula de Xiaomi Home sin factory reset.
- **Entregables:**
  1. Capa criptográfica y parsers en **Dart puro** con tests unitarios en verde **antes de tocar UI**:
     - Nivel 1: MiBeacon `0xFE95` + AES-128-CCM + `0x6E16` (`50 kHz` y `250 kHz`).
     - Nivel 2: GATT Mi Home v2 (`HKDF-SHA256`, `HMAC-SHA256`, `AES-128-CCM`), ensamblador multipaquete CMTP/VEND1A, tramas Live/Final y MIoT `siid=9` (33 campos nativos).
  2. `AndroidBleS400Transport` (solo Android) con máquina de estados explícita, permisos Android 12+, timeouts, backoff exponencial y cierre GATT garantizado en `finally`.
  3. Soporte de modos **After-Weigh-In + Pasivo `0xFE95` (recomendado)**, **Live GATT** y **Solo Pasivo**, más deduplicación inteligente.
  4. **Modo Pesaje Rápido** (1 toque, números grandes, estabilización, hápticos, etiquetas rápidas), **Onboarding BLE** y **Visor de logs sanitizados**.
- **Criterio de salida (DoD):** Captura real verificada en Android + Windows sigue compilando sin ninguna dependencia BLE + tests en verde.

---

## Fase 3 — Migración de Histórico, Sincronización Móvil ↔ PC y Puente Huawei Health
**Objetivo:** Importar todo el histórico antiguo, sincronizar Android ↔ Windows de forma fiable y publicar en Health Connect.
- **Prerrequisito del usuario:** Archivo histórico exportado de Xiaomi Smart Home en `exports/` (local, ignorado por Git).
- **Entregables:**
  1. Arquitectura `HistoryImporter`: importador Xiaomi Smart Home / Mi Fitness / Zepp Life (`.csv`/`.json`), importador universal `.csv`/`.xlsx` (decimales `,`/`.`), importación puntual desde Health Connect (Android), vista previa + backup SQLite automático previo.
  2. Motor de **merge determinista** + `sync_outbox` + implementación del `SyncProvider` confirmado tras Fase 0 (por defecto **LAN Sync Wi-Fi "Plus"** con QR, triple descubrimiento, AEAD `AES-256-GCM` y merge atómico en `POST /sync`).
  3. Exportación en 1 clic a **Excel (`.xlsx`)** (con hoja resumen mensual) y **`.csv`**.
  4. Integración **Android Health Connect** (`ExternalHealthGateway`) con guía de puente a **Huawei Health** vía Health Sync y test de permisos/escritura.
  5. Tests unitarios de importadores, merge determinista, deduplicación y protocolo de sincronización.
- **Criterio de salida (DoD):** Histórico importado sin duplicados, sincronización bidireccional Android ↔ Windows verificada, escritura en Health Connect operativa y CI en verde.

---

## Fase 4 — Pulido Pro, Conectores Secundarios y Release Workflow
**Objetivo:** Experiencia de escritorio/móvil de nivel producto y entregas automatizadas firmadas.
- **Entregables:**
  1. Vista **Calendario mensual**, **Comparador lado a lado** (fechas o meses), notas/atípicos, deshacer borrado (Undo), **Modo Invitado**, atajos de teclado en Windows (`Ctrl+R`, `Ctrl+E`, `Ctrl+I`) y personalización del Dashboard.
  2. Adaptador secundario opcional sobre `SyncProvider` (ej. paquete cifrado `.scales400sync` / carpeta Syncthing si se acuerda en ADR-005).
  3. QA de estabilidad, fluidez 60 FPS en históricos grandes y revisión de accesibilidad WCAG AA.
  4. Activación de `.github/workflows/release.yml` (con las 3 correcciones de auditoría aplicadas) y configuración de GitHub Repository Secrets para firma de APK y generación de `SHA256SUMS.txt`.
- **Criterio de salida (DoD):** Tag `v1.0.0` publicado con APK firmado, ZIP portable Windows y checksums verificados.
