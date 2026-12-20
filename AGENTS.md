# AGENTS.md — Guía Operativa para Agentes (ScaleS400 Local)

> **Estado:** Actualizado tras completar la Fase 0 (Auditoría, Arquitectura, Propuesta de Sync y Gobernanza).
> **Documentación maestra:** [ARCHITECTURE.md](docs/ARCHITECTURE.md) · [DECISIONS.md](docs/DECISIONS.md) · [GITHUB_ACTIONS.md](docs/GITHUB_ACTIONS.md) · [ROADMAP.md](docs/ROADMAP.md) · [project-rules.md](.agent/rules/project-rules.md)

## 1. Propósito y División de Plataformas
Aplicación local-first, estable y visualmente pulida multiplataforma para la báscula **Xiaomi Body Composition Scale S400** (`MJTZC01YM` / `yunmai.scales.ms104`, fw verificado `2.1.1_0006`):
- **Android:** Única plataforma con captura BLE real (Nivel 1 Pasivo `0xFE95 / 0x6E16` + Nivel 2 GATT Mi Home v2 en modo recomendado **After-Weigh-In + Pasivo** y modo **Live** opcional), Modo Pesaje Rápido, Android Health Connect (puente a Huawei Health vía Health Sync), cliente de sincronización hacia el PC y visualización diaria.
- **Windows PC:** Centro de análisis multipanel, gráficas interactivas (Día/Semana/Mes/Año/Calendario), inspector de sensores crudos (`50 kHz` / `250 kHz` / ratio / FC), gestión de histórico, importación/exportación `.xlsx`/`.csv` y servidor local de sincronización — **sin pila ni dependencias BLE nativas**.

## 2. Reglas Innegociables
1. **Separación BLE Android-only:** Toda la comunicación Bluetooth real vive detrás de `ScaleTransport` (`lib/platform/ble_android/`) y se registra exclusivamente en Android. Nunca introducir dependencias BLE que rompan o compliquen la compilación de Windows (`DesktopNoBleTransport` / `MockScaleTransport`).
2. **Protocolo S400 y Nomenclatura (ADR-003 y ADR-004):**
   - Nombrar siempre las impedancias por frecuencia: **`impedance_50khz_ohm`** (baja frecuencia, mayor resistencia Ω, `f[31]`) e **`impedance_250khz_ohm`** (alta frecuencia, menor resistencia Ω, `f[32]`). Prohibidos `impedance_low` / `impedance_high`.
   - No enviar `end-of-reception` (`siid=9, aiid=2`) por defecto para no borrar registros offline de la báscula sin consentimiento explícito.
   - Criptografía y parsers BLE en **Dart puro** con tests unitarios en verde **antes** de conectarlos a UI.
3. **Local-First e Integridad (ADR-002):** Toda medición se persiste primero en SQLite (`drift` en modo WAL) con `uuid` (v4), `measured_at_utc` (ISO-8601 UTC), `updated_at_utc` y `deleted_at_utc` (soft delete). Usar patrón **Outbox** (`sync_outbox`) + `SyncProvider` desacoplado con merge determinista y backups locales rotativos (5–7 copias) antes de migraciones o importaciones masivas.
4. **Sincronización y Confirmación Previa (ADR-005):** La preferencia inicial es **LAN Sync por Wi-Fi**, sobre la cual se propuso en Fase 0 **LAN Sync Wi-Fi "Plus"** (puerto fijo `41401`, triple descubrimiento mDNS + UDP `41400` + IP cacheada/QR, cifrado AEAD `AES-256-GCM` en capa de aplicación + anti-replay, sync incremental por cursor). **No implementar ningún código de sincronización hasta recibir confirmación explícita del usuario sobre ADR-005.**
5. **Privacidad, `.gitignore` y Secretos (ADR-008):** Prohibido commitear o registrar en logs `ble_key`, `login_token`, direcciones MAC reales, secretos de emparejamiento LAN, GitHub PATs, tokens OAuth, archivos `.env`, `credentials.json`, `google-services.json`, `key.properties`, `*.jks`/`*.keystore`, `exports/` o bases de datos personales (`*.db`/`*.sqlite*`). Guardar secretos solo en `flutter_secure_storage` y sanitizar automáticamente todos los logs.
6. **Respeto de Licencias — Sala Limpia (ADR-006):** Licencias auditadas en `repos_referencia/`:
   - *Apache-2.0:* `ha-xiaomi-s400`, `xiaomi-s400-live`, `xiaomi-ble`, `mi-scale-exporter`.
   - *MIT:* `Xiaomi-cloud-tokens-extractor`.
   - *GPL-3.0 (estrictamente solo estudio, prohibido copiar código):* `ScaleLauncher`, `openScale`, `ble-scale-sync`.
   - *Sin archivo `LICENSE` (no copiar código literalmente):* `miscale`.
7. **Resiliencia BLE (Android):** Máquina de estados explícita (`idle` → `checkingPermissions` → `scanning` → `connecting` → `authenticating` → `liveStreaming` / `backfilling` → `disconnecting` / `error`), timeouts, *backoff* exponencial (`5 s .. 120 s`) y liberación garantizada de conexiones GATT en `finally`.
8. **Simulador Siempre Funcional:** El modo Mock/Simulador (sesiones live + 12 meses de histórico) debe funcionar tanto en Android como en Windows desde Fase 1.
9. **Trazabilidad Obligatoria:** Al cerrar cada sesión o hito, actualizar `HANDOFF.md`, `CHANGELOG.md` y, si hubo cambios de arquitectura, sync o CI/CD, actualizar `docs/ARCHITECTURE.md`, `docs/GITHUB_ACTIONS.md` y `docs/DECISIONS.md`.

## 3. Reglas de Git y GitHub Actions (CI/CD)
- **Commits:** **Conventional Commits** (`feat:`, `fix:`, `docs:`, `refactor:`, `test:`, `chore:`, `ci:`).
- **Exclusiones:** `repos_referencia/` y `exports/` nunca deben ser rastreados por Git.
- **Activación ordenada de workflows (ADR-007):** Las plantillas viven en `templates/github_workflows/`. Activar `.github/workflows/ci.yml` en Fase 1 y `.github/workflows/release.yml` en Fase 4 (aplicando los 3 ajustes de auditoría documentados en `docs/GITHUB_ACTIONS.md`).
- **Cuota y seguridad en Actions:** Mantener `concurrency` (`cancel-in-progress: true`), `paths-ignore` para documentación, cachés de Flutter/Gradle y mínimo privilegio (`permissions: contents: read` en raíz; `write` solo en el job `publish-release`).
- **Secretos de CI/Release:** Usar exclusivamente **GitHub Repository Secrets** (`ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`).

## 4. Entorno Local y Comandos del Proyecto
- **Estado actual:** Git `2.56.1`, Flutter `3.50.3` (Dart `3.14.3`) instalado en `C:\src\flutter` y `Visual Studio Build Tools 2022 17.14.45` verificados. Repositorio remoto: `https://github.com/fabi799/ScaleS400F` (Público, MIT).
- **Comandos de verificación (Fase 1+):**
  - Instalar dependencias: `flutter pub get`
  - Generación de código (`drift`): `dart run build_runner build --delete-conflicting-outputs`
  - Formato: `dart format --output=none --set-exit-if-changed .`
  - Análisis estático: `flutter analyze --fatal-infos`
  - Tests unitarios: `flutter test --coverage`
  - Build Android Debug: `flutter build apk --debug`
  - Build Windows Release: `flutter build windows --release`

## 5. Definition of Done (DoD)
Una tarea se considera terminada únicamente cuando:
- Compila sin errores en Windows y Android (a partir de Fase 1).
- Los tests unitarios de dominio/criptografía/parser/merge/importadores, `dart format` y `flutter analyze --fatal-infos` pasan en verde.
- No se introducen secretos, DBs locales, `exports/` ni `repos_referencia/` en `git status`.
- `HANDOFF.md` y `CHANGELOG.md` reflejan el nuevo estado y el siguiente paso concreto.
