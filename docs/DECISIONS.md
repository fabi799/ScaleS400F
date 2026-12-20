# DECISIONS.md — Architecture Decision Records (ADRs)

Registro de decisiones técnicas relevantes de **ScaleS400 Local**. Cada cambio de arquitectura, sincronización, licencias o CI/CD debe añadir o actualizar un ADR aquí.

---

## ADR-001: Stack Multiplataforma Flutter con Separación BLE Android-Only
- **Estado:** Aceptado
- **Fecha:** 2026-12-20
- **Contexto:** Se requiere una app local-first para Android (captura diaria junto a la báscula) y Windows PC (dashboard analítico ancho, gestión de histórico y exportación). Las pilas BLE en Windows/Flutter suelen ser fuente de inestabilidad, errores de compilación nativa y problemas con adaptadores Bluetooth de escritorio.
- **Decisión:** Utilizar **Flutter (Dart)** compartiendo el 100 % del dominio, persistencia (`drift`), cálculos, gráficas (`fl_chart`) y sincronización, pero aislando la comunicación BLE real tras la interfaz `ScaleTransport`:
  - **Android:** `AndroidBleS400Transport` (`flutter_blue_plus`) + `MockScaleTransport`.
  - **Windows:** `DesktopNoBleTransport` + `MockScaleTransport` (cero dependencias BLE nativas).
- **Consecuencias:** Builds de Windows limpios y rápidos en local y CI; 100 % de la criptografía y parsers BLE viven en Dart puro y se testean en cualquier SO sin hardware.

---

## ADR-002: Persistencia Local-First con SQLite (`drift` WAL), Soft Delete y Outbox
- **Estado:** Aceptado
- **Fecha:** 2026-12-20
- **Contexto:** Los datos de salud deben persistirse instantáneamente sin depender de conectividad, soportar sincronización bidireccional sin conflictos silenciosos y protegerse frente a migraciones o importaciones masivas.
- **Decisión:** Usar SQLite mediante `drift` con `PRAGMA journal_mode = WAL`, claves `uuid` (v4), marcas `measured_at_utc` y `updated_at_utc` (ISO-8601 UTC), borrado lógico (`deleted_at_utc`), cola persistente `sync_outbox` (para Sync y Health Connect) y backups locales rotativos automáticos (5–7 snapshots) antes de migraciones e importaciones.
- **Consecuencias:** Integridad transaccional, cero bloqueo del guardado local cuando el PC o Health Connect no están disponibles, y recuperación segura ante errores de importación.

---

## ADR-003: Estrategia BLE S400 Dual — `After-Weigh-In + Pasivo` como Modo Recomendado
- **Estado:** Aceptado
- **Fecha:** 2026-12-20
- **Contexto:** La auditoría de `ha-xiaomi-s400` y `xiaomi-s400-live` revela un comportamiento clave del firmware `2.1.1_0006` de la S400 (`yunmai.scales.ms104`): si un cliente permanece conectado por GATT durante el pesaje (modo *Live*), la báscula no identifica usuario (`profile_id = 0`), no calcula/guarda su evaluación nativa (sin `body_score` ni `body_type` oficial) y suprime el broadcast de FC. En cambio, si ningún cliente está conectado durante el pesaje, la báscula evalúa las 25+ métricas nativas, emite `0xFE95` y almacena hasta 160 registros en memoria interna (MIoT `siid=9`).
- **Decisión:** Implementar en Fase 2 la criptografía y parsers completos en Dart puro y ofrecer 3 modos en Android:
  1. **After-Weigh-In + Pasivo `0xFE95` (por defecto):** escucha anuncios pasivos para mostrar peso en vivo y detectar fin del pesaje; ~10–12 s después conecta por GATT autenticado y descarga el registro nativo completo (`siid=9, aiid=1`) sin enviar `end-of-reception` (`siid=9, aiid=2`) por defecto.
  2. **Live GATT Continuo + Backfill:** streaming cada ~0.3 s + fórmulas fallback locales + backfill al conectar.
  3. **Solo Pasivo `0xFE95`:** funciona únicamente con `ble_key` + MAC y fórmulas fallback.
- **Consecuencias:** Se obtiene a la vez feedback visual durante el pesaje y la evaluación oficial de la S400, sin depender de Xiaomi Home.

---

## ADR-004: Nomenclatura Explícita de Impedancia Dual (`50 kHz` vs `250 kHz`)
- **Estado:** Aceptado
- **Fecha:** 2026-12-20
- **Contexto:** Durante la auditoría se detectó una inversión peligrosa de nombres entre repositorios de referencia: `miscale` y `ha-xiaomi-s400` llaman `impedance_ohm` al valor más alto en ohmios (**50 kHz**, ej. ~489.5 Ω, `f[31]`) e `impedance_low_ohm` al valor más bajo en ohmios (**250 kHz**, ej. ~444.7 Ω, `f[32]`), mientras `xiaomi-ble` nombra por frecuencia (`IMPEDANCE_LOW` = 50 kHz, `IMPEDANCE_HIGH` = 250 kHz).
- **Decisión:** Prohibir los nombres ambiguos `impedance_low` / `impedance_high` en todo el código, BD y exportación. Utilizar siempre **`impedance_50khz_ohm`** (baja frecuencia, resistencia mayor, paquete pasivo con `mass != 0`, campo `f[31]`) e **`impedance_250khz_ohm`** (alta frecuencia, resistencia menor, paquete pasivo final con `mass == 0`, campo `f[32]`), además de `impedance_ratio = impedance_250khz_ohm / impedance_50khz_ohm`.
- **Consecuencias:** Elimina una fuente clásica de bugs al calcular ratios intra/extracelulares y al comparar datos pasivos vs GATT.

---

## ADR-005: Sincronización Móvil ↔ PC (Evaluación Crítica y Propuesta)
- **Estado:** **Aceptado — Opción A (LAN Sync Wi-Fi "Plus")** *(confirmado por el usuario; implementación planificada en Fase 3)*
- **Fecha:** 2026-12-20
- **Contexto:** La preferencia inicial del usuario es **LAN Sync por Wi-Fi** (PC servidor HTTP + mDNS `_scales400._tcp` + emparejamiento por QR + `POST /sync`). Se solicitó evaluar críticamente el diseño y proponer mejoras o alternativas superiores antes de implementar nada.
- **Análisis de puntos frágiles en un LAN Sync básico:**
  1. **mDNS en Windows/routers domésticos:** Windows carece de anunciador Bonjour nativo fiable y muchos routers ISP o redes 2.4/5 GHz bloquean multicast UDP 5353.
  2. **HTTP plano + token Bearer en Wi-Fi:** expone datos de salud y el token a captura pasiva en la red local, y Android 9+ restringe tráfico cleartext.
  3. **Puerto aleatorio:** dispararía avisos repetidos del Firewall de Windows en cada apertura.
  4. **Volcado completo repetido:** ineficiente cuando el histórico crece a miles de mediciones.

### Comparativa de Opciones

| Opción | Descripción | Pros | Contras | Recomendación |
| :--- | :--- | :--- | :--- | :--- |
| **A. LAN Sync Wi-Fi "Plus"** *(Mejora sobre preferencia inicial)* | Servidor HTTP Windows en **puerto fijo `41401`** + **triple descubrimiento** (mDNS + **UDP broadcast `41400`** + IP cacheada/QR) + **cifrado AEAD `AES-256-GCM` en capa de aplicación** (clave 256-bit del QR + anti-replay, 100 % Dart puro sin certificados X.509) + `POST /sync` incremental por cursor. | 100 % local y privado; cero cuentas ni apps de terceros; sync <1 s; inmune a fallos de mDNS y a problemas de certificados en Windows; 1 solo aviso de Firewall; compatible con IP manual / Tailscale. | Requiere abrir la app en Windows al sincronizar (no es asíncrono si el PC está apagado). | **Recomendada como opción principal (Fase 3)** |
| **B. Carpeta Compartida / Syncthing-Fork** | Intercambio de archivos `sync_bundle_<device>.json` en una carpeta sincronizada por Syncthing-Fork (o nube personal). | **Asíncrono** (el PC puede estar apagado al pesarte y sincroniza al encenderlo); cero firewall ni descubrimiento de red. | Obliga a instalar y mantener una segunda app (Syncthing-Fork) en Android y Windows; permisos SAF en Android añaden fricción. | Buena alternativa si priorizas asincronía total sin abrir el PC |
| **C. Remoto Cifrado Zero-Knowledge (GitHub PAT / WebDAV / R2)** | Subida/bajada de `sync_bundle.enc` cifrado en cliente hacia repo privado de GitHub, WebDAV o Cloudflare R2. | Asíncrono desde cualquier lugar del mundo; actúa como copia de seguridad offsite cifrada. | Dependencia de internet, servicio externo y gestión de credenciales/tokens; se aleja del ideal 100 % LAN. | Solo como respaldo opcional futuro |
| **D. Híbrido (Opción A + Bundle cifrado / Carpeta opcional)** | **LAN Sync Wi-Fi "Plus"** para el día a día + exportación/importación de paquete cifrado `.scales400sync` (manual o vía carpeta Syncthing) sobre la misma interfaz `SyncProvider`. | Combina inmediatez local cero-dependencias con respaldo portátil/asíncrono opcional sin duplicar lógica de merge. | Pequeño esfuerzo extra en Fase 4 para el adaptador secundario. | **Excelente evolución natural sobre A** |

- **Decisión Aceptada:** Adoptar **Opción A (LAN Sync Wi-Fi "Plus")** en Fase 3 sobre la interfaz `SyncProvider` (confirmado explícitamente por el usuario el 2026-12-20). No se implementa código de red/sync en Fases 1–2.

---

## ADR-006: Política de Licencias y Sala Limpia para `repos_referencia/`
- **Estado:** Aceptado
- **Fecha:** 2026-12-20
- **Contexto:** Los 9 repositorios clonados en `repos_referencia/` tienen licencias mixtas verificadas mediante inspección de sus archivos `LICENSE`:
  - **Apache-2.0:** `ha-xiaomi-s400`, `xiaomi-s400-live`, `xiaomi-ble`, `mi-scale-exporter`.
  - **MIT:** `Xiaomi-cloud-tokens-extractor`.
  - **GPL-3.0 (copyleft fuerte):** `ScaleLauncher`, `openScale`, `ble-scale-sync`.
  - **Sin archivo `LICENSE`:** `miscale`.
- **Decisión:** Mantener `repos_referencia/` excluido de Git (`.gitignore`). Todo código de `ScaleS400 Local` se implementará desde cero en Dart siguiendo especificaciones de protocolo y fórmulas públicas. **Prohibido copiar código fuente literalmente** de repositorios GPL-3.0 o sin licencia explícita (`ScaleLauncher`, `openScale`, `ble-scale-sync`, `miscale`).
- **Consecuencias:** Permite licenciar `ScaleS400 Local` como repositorio público bajo **licencia MIT** (`https://github.com/fabi799/ScaleS400F`) sin contaminación GPL.

---

## ADR-007: Activación Escalonada de GitHub Actions (CI/CD)
- **Estado:** Aceptado
- **Fecha:** 2026-12-20
- **Contexto:** Activar `ci.yml` en Fase 0 antes de crear `pubspec.yaml` produciría falsos fallos en cada push de documentación. Además, la auditoría de `templates/github_workflows/release.yml` detectó 3 ajustes necesarios antes de su activación.
- **Decisión:** Mantener las plantillas en `templates/github_workflows/` durante Fase 0; activar `.github/workflows/ci.yml` al crear el esqueleto Flutter en **Fase 1** y `.github/workflows/release.yml` (con las 3 correcciones documentadas en `docs/GITHUB_ACTIONS.md`) en **Fase 4**.
- **Consecuencias:** Cero ruido en CI durante Fase 0 y cumplimiento estricto de mínimo privilegio y versionado limpio en releases.

---

## ADR-008: Almacenamiento Seguro de Secretos y Sanitización de Logs
- **Estado:** Aceptado
- **Fecha:** 2026-12-20
- **Contexto:** El proyecto maneja credenciales sensibles (`ble_key`, `login_token`, MAC real, secreto de emparejamiento LAN) y datos personales de salud.
- **Decisión:** Almacenar todas las credenciales exclusivamente en `flutter_secure_storage` (Keystore Android / Credential Manager Windows), nunca en SQLite ni archivos planos, e implementar sanitización automática en el logger de diagnóstico.
- **Consecuencias:** El visor de logs en Ajustes puede compartirse para depuración sin filtrar claves ni direcciones MAC reales.

---

## ADR-009: Estrategia de Generación de Código `drift` (`*.g.dart`) en Local y CI
- **Estado:** Propuesto (para confirmar al iniciar Fase 1)
- **Fecha:** 2026-12-20
- **Contexto:** `drift` genera archivos `*.g.dart` mediante `dart run build_runner build`. En CI, ejecutar `build_runner` en cada job añade ~45–60 s y aumenta el consumo de minutos de GitHub Actions (especialmente en `windows-latest`).
- **Decisión Propuesta:** Generar y validar `*.g.dart` localmente con `dart run build_runner build --delete-conflicting-outputs` y versionarlos en Git (manteniendo `dart format` y `flutter analyze --fatal-infos` en `ci.yml`), evitando pasos redundantes de codegen en CI.
- **Consecuencias:** CI más rápido y predecible; requiere que cualquier cambio en tablas `drift` incluya su regeneración antes del commit.
