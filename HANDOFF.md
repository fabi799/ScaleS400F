# HANDOFF.md — Estado de Sesión y Continuidad

> Actualiza este documento al finalizar cada sesión de trabajo en Antigravity para que cualquier agente o nueva conversación retome el proyecto sin fricción.

## Estado Actual
- **Fase activa:** Fase 0 **COMPLETADA** — En espera de confirmación explícita del usuario para iniciar la **Fase 1**
- **Stack seleccionado:** Flutter (Dart) — Android (BLE + Health Connect + App móvil) + Windows (Centro de Análisis + Servidor LAN Sync sin pila BLE)
- **Repositorio Git remoto:** `[PENDIENTE DE CONFIRMAR URL Y EJECUTAR git init]`
- **Sincronización Móvil ↔ PC:** Propuesta **LAN Sync Wi-Fi "Plus"** documentada en `docs/DECISIONS.md` (ADR-005) junto a comparativa con Syncthing-Fork, Cloud cifrado e Híbrido — **pendiente de confirmación explícita del usuario**.
- **GitHub Actions CI/CD:** Plantillas auditadas en `templates/github_workflows/` (`ci.yml` y `release.yml`), con 4 hallazgos/mejoras documentadas en `docs/GITHUB_ACTIONS.md`, pendientes de activar en Fase 1 (`ci.yml`) y Fase 4 (`release.yml`).
- **Entorno local detectado (Windows):** Git `2.56.1` instalado; **Flutter SDK**, **Android SDK** y **Visual Studio C++ Desktop** no detectados aún en `PATH` ni rutas estándar; `git config user.name` / `user.email` aún sin configurar.
- **Última actualización:** 2026-12-20 — Cierre de Fase 0

## Completado Hasta Ahora
- [x] Lectura íntegra de `PROMPT_ANTIGRAVITY.md`, `AGENTS.md`, `HANDOFF.md`, `REPOSITORIOS_REFERENCIA.md`, `.gitignore` y `templates/github_workflows/`.
- [x] Verificación de los **9 repositorios clonados** en `repos_referencia/` y auditoría real de sus archivos `LICENSE` (corrigiendo discrepancias en `REPOSITORIOS_REFERENCIA.md`: `xiaomi-ble`, `xiaomi-s400-live` y `mi-scale-exporter` son Apache-2.0; `ble-scale-sync` es GPL-3.0; `miscale` no tiene archivo `LICENSE`).
- [x] Auditoría técnica completa del protocolo BLE Xiaomi S400 (`MJTZC01YM` / `yunmai.scales.ms104`, fw `2.1.1_0006`):
  - Nivel 1 Pasivo MiBeacon `0xFE95` / objeto `0x6E16` (AES-128-CCM + dual impedancia 50 kHz / 250 kHz).
  - Nivel 2 GATT autenticado Mi Home v2 (`UPNP`/`AVDTP`/`VEND1A`/`CMTP`, `HKDF-SHA256`, `HMAC-SHA256`, `AES-128-CCM`, MIoT `siid=9` y mapa de 33 campos nativos).
  - Identificación del hallazgo clave **After-Weigh-In + Pasivo vs Live** y estandarización de nombres `impedance_50khz_ohm` / `impedance_250khz_ohm`.
- [x] Evaluación crítica de LAN Sync por Wi-Fi y propuesta **LAN Sync Wi-Fi "Plus"** + comparativa frente a alternativas (ADR-005).
- [x] Auditoría de `.gitignore` y de las plantillas `ci.yml` / `release.yml` (detectando 3 bugs/mejoras en `release.yml` antes de Fase 4).
- [x] Creación y actualización de toda la documentación de Fase 0 sin escribir todavía código de producción de Fase 1:
  - `docs/ARCHITECTURE.md`
  - `docs/DECISIONS.md`
  - `docs/GITHUB_ACTIONS.md`
  - `docs/ROADMAP.md`
  - `.agent/rules/project-rules.md`
  - `AGENTS.md`
  - `HANDOFF.md`
  - `CHANGELOG.md`
  - `REPOSITORIOS_REFERENCIA.md`

## Bloqueos o Decisiones Pendientes (Antes de Fase 1)
1. **Confirmar arquitectura y estrategia de sincronización (ADR-005):** confirmar si adoptamos **LAN Sync Wi-Fi "Plus"** como principal (y si se desea opción híbrida con bundle cifrado `.scales400sync` / carpeta en Fase 4) o alguna alternativa.
2. **Confirmar URL del repositorio remoto de GitHub** (y licencia del proyecto: Privado vs MIT) para inicializar Git (`git init -b main`), configurar `origin` y hacer el primer commit convencional de Fase 0.
3. **Confirmar disponibilidad de Flutter SDK en este PC:** indicar si Flutter está instalado en una ruta personalizada o si debe instalarse (junto con Visual Studio C++ Desktop para build local Windows) antes de arrancar la Fase 1.
4. *(No bloquea Fases 1–2)* Recibir el archivo histórico exportado desde Xiaomi Smart Home en `exports/` para ajustar el parser en Fase 3.
5. *(No bloquea Fase 1)* Extraer MAC, `login_token` (24 hex) y `ble_key` (32 hex) con `Xiaomi-cloud-tokens-extractor` antes de probar BLE real en Fase 2.
6. *(No bloquea Fases 1–3)* Configurar los 4 GitHub Repository Secrets para firma de APK Release en Fase 4.

## Próximos Pasos Exactos (Siguiente Sesión — Arranque de Fase 1)
1. Registrar la decisión final del usuario en `docs/DECISIONS.md` (ADR-005), inicializar Git, conectar `origin` y crear el commit inicial de Fase 0 (`docs: complete phase 0 architecture, ble audit and governance`).
2. Verificar/instalar Flutter SDK y crear el esqueleto multiplataforma Flutter (`android` + `windows`) con `ScaleTransport` desacoplado (cero BLE en Windows).
3. Activar `.github/workflows/ci.yml` (con versión de Flutter fijada) y validar el primer pipeline verde.
4. Implementar el núcleo de Fase 1: SQLite `drift` WAL + backups, motor de composición corporal, simulador de 12 meses, Dashboard completo S400, gráficas interactivas (Día/Semana/Mes/Año) y tests unitarios.
