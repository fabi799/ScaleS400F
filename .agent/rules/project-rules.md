# Reglas del Proyecto — ScaleS400 Local (`.agent/rules/project-rules.md`)

Reglas operativas permanentes para cualquier agente que trabaje en este repositorio. Complementan y refuerzan `AGENTS.md` y `docs/DECISIONS.md`.

## 1. Frontera de Plataformas (BLE Android-Only)
- Toda la lógica Bluetooth Low Energy real (`flutter_blue_plus`) vive exclusivamente en `lib/platform/ble_android/` detrás de la interfaz `ScaleTransport`.
- **Prohibido** importar, registrar o inicializar librerías BLE nativas en código compartido o en Windows (`lib/platform/desktop/` usa `DesktopNoBleTransport` y `MockScaleTransport`).
- Toda la criptografía BLE (`HKDF-SHA256`, `HMAC-SHA256`, `AES-128-CCM`) y los parsers (`0xFE95` / `0x6E16`, GATT Mi Home v2, MIoT `siid=9`) deben implementarse en **Dart puro** dentro de `lib/domain/ble_protocol/` con tests unitarios en verde **antes** de conectarlos a UI.

## 2. Convenciones de Dominio y Datos
- **Nomenclatura obligatoria de impedancia (ADR-004):** usar siempre `impedance_50khz_ohm` (baja frecuencia, mayor resistencia Ω, `f[31]`, paquete pasivo con peso) e `impedance_250khz_ohm` (alta frecuencia, menor resistencia Ω, `f[32]`, paquete pasivo final sin peso). **Nunca** usar nombres ambiguos como `impedance_low` / `impedance_high`.
- **Protocolo S400 offline:** **no** enviar el comando de borrado `end-of-reception` (`siid=9, aiid=2`) por defecto.
- **Local-first (ADR-002):** SQLite vía `drift` en modo `WAL`, claves `uuid` (v4), fechas en UTC ISO-8601 (`measured_at_utc`, `updated_at_utc`), borrado lógico (`deleted_at_utc`), cola `sync_outbox` y backups rotativos automáticos (5–7 copias) antes de migraciones o importaciones masivas.
- **Simulador siempre operativo:** `MockScaleTransport` (sesiones en vivo + 12 meses de histórico) debe funcionar en Android y Windows en todo momento.

## 3. Sincronización Móvil ↔ PC
- Mantener la sincronización detrás de `SyncProvider` con merge determinista (`uuid` + `(updated_at_utc, source_device_id)` + preservación de *soft deletes*).
- **No implementar código de sincronización** sin que el usuario haya confirmado explícitamente **ADR-005** en `docs/DECISIONS.md`.

## 4. Seguridad, Privacidad y Licencias
- **Cero secretos en Git ni en logs:** prohibido commitear o registrar sin enmascarar `ble_key`, `login_token`, direcciones MAC reales, secretos de emparejamiento LAN, GitHub PATs, keystores (`*.jks`/`*.keystore`), `key.properties`, `.env*`, `exports/` o bases de datos (`*.db`/`*.sqlite*`).
- Guardar credenciales exclusivamente en `flutter_secure_storage` (nunca en SQLite).
- **Sala limpia frente a licencias GPL-3.0 (ADR-006):** `repos_referencia/` está excluido de Git. **Prohibido copiar código fuente literalmente** de `ScaleLauncher` (GPL-3.0), `openScale` (GPL-3.0), `ble-scale-sync` (GPL-3.0) ni `miscale` (sin archivo `LICENSE`). Usarlos únicamente para documentar protocolos, flujos y fórmulas públicas.

## 5. Calidad, Git y Trazabilidad
- Usar **Conventional Commits** (`feat:`, `fix:`, `docs:`, `refactor:`, `test:`, `chore:`, `ci:`).
- Antes de cerrar cualquier tarea de código (Fase 1+), ejecutar y verificar en verde: `dart format --output=none --set-exit-if-changed .`, `flutter analyze --fatal-infos` y `flutter test --coverage`.
- Respetar el calendario de GitHub Actions (`ci.yml` en Fase 1, `release.yml` con las correcciones de `docs/GITHUB_ACTIONS.md` en Fase 4).
- Al cerrar cada hito o sesión, actualizar `HANDOFF.md`, `CHANGELOG.md` y los documentos afectados en `docs/`.
