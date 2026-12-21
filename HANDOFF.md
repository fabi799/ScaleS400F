# HANDOFF.md — Estado de Sesión y Continuidad

> Actualiza este documento al finalizar cada sesión de trabajo en Antigravity para que cualquier agente o nueva conversación retome el proyecto sin fricción.

## Estado Actual
- **Fase activa:** **Fase 4 / v1.0.2 PUBLICADA** — Reconciliación de perfil Android ↔ PC + 8 temas originales en menú de Ajustes
- **Stack seleccionado:** Flutter `3.50.3` (Dart `3.14.3`) — Android (BLE real S400 + Health Connect + cliente LAN Sync) + Windows (Centro de Análisis + Servidor LAN Sync sin pila BLE)
- **Repositorio Git remoto:** `https://github.com/fabi799/ScaleS400F` (Público, licencia MIT, rama `main`)
- **Sincronización Móvil ↔ PC (ADR-005):** **Implementada Opción A — LAN Sync Wi-Fi "Plus"** (puerto fijo `41401`, triple descubrimiento IP cacheada + UDP `41400` + mDNS, QR de emparejamiento, cifrado AEAD `AES-256-GCM` + anti-replay, merge determinista atómico con reconciliación automática de perfil primario).
- **GitHub Actions CI/CD:** `.github/workflows/ci.yml` y `.github/workflows/release.yml` activos y fijados a Flutter `3.50.3`. Releases `v1.0.0`, `v1.0.1` y `v1.0.2` publicados.
- **Última actualización:** 2026-12-21 — `v1.0.2` (fix sincronización de perfil de usuario PC ↔ Android + 8 temas visuales originales con menú selector en Ajustes)

## Completado Hasta Ahora
- [x] **Fase 0:** Auditoría de los 9 repositorios, especificación BLE S400, arquitectura, ADRs y gobernanza.
- [x] **Fase 1 (MVP Base):** SQLite `drift` WAL + backups rotativos, composición corporal + rangos saludables, analítica temporal, simulador de 12 meses, Dashboard S400, gráficas interactivas y CI verde.
- [x] **Fase 2 (Motor BLE S400):** Protocolo S400 en Dart puro (Pasivo `0xFE95 / 0x6E16` + GATT Mi Home v2 + MIoT `siid=9` de 33 campos), `AndroidBleS400Transport`, Modo Pesaje Rápido, Onboarding BLE y visor de logs sanitizados.
- [x] **Fase 3 (Migración, LAN Sync Wi-Fi "Plus", Exportación y Health Connect):** LAN Sync Wi-Fi "Plus" (`AES-256-GCM` + triple descubrimiento + QR), importadores Xiaomi/CSV/XLSX con backup automático previo, exportación `.xlsx` (2 hojas) / `.csv` y Android Health Connect (puente a Huawei Health).
- [x] **Fase 4 (Pulido Pro, Calendario, Comparador, Modo Invitado y Release Workflow):**
  - **Vista Calendario mensual (`CalendarHistoryView`):** cuadrícula mensual de 7 columnas con peso por día e inspector de detalle diario integrada en `HistoryScreen` (`Lista | Calendario | Comparador`).
  - **Comparador lado a lado (`ComparisonView` + `ComparisonEngine`):** comparación fecha vs fecha y mes vs mes (promedios excluyendo atípicos y eliminados) con deltas por métrica.
  - **Modo Invitado (`QuickWeighInScreen`):** pesaje puntual para terceros configurando sexo, altura y edad sin guardar datos en SQLite ni enviarlos a Health Connect.
  - **Personalización del Dashboard (`OverviewScreen` + `DashboardCustomizationNotifier`):** selector para ocultar/mostrar métricas y barra de progreso de objetivos.
  - **Atajos de teclado en Windows (`AppShell`):** `Ctrl+R` (LAN Sync), `Ctrl+E` (Exportación rápida Excel `.xlsx`), `Ctrl+I` (Importar/Exportar) y `Ctrl+N` (Pesaje rápido) con leyenda en `NavigationRail`.
  - **Comprobador manual de actualizaciones (`ReleaseUpdateChecker`):** consulta bajo demanda a GitHub Releases sin telemetría ni polling en segundo plano.
  - **Release Workflow (`.github/workflows/release.yml`) + firma condicional Android (`android/app/build.gradle.kts`):** genera APK firmado (o debug-signed si faltan secrets), ZIP portable Windows y `SHA256SUMS.txt`.
  - **39 tests en verde** (`dart format`, `flutter analyze --fatal-infos`, `flutter test --coverage`).

## Próximos Pasos Exactos (Publicación de `v1.0.0`)
1. *(Opcional, recomendado para APK firmado en Release)* Añadir los 4 GitHub Repository Secrets en `Settings → Secrets and variables → Actions` del repositorio `fabi799/ScaleS400F` siguiendo `docs/GITHUB_ACTIONS.md`:
   - `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`.
   - *(Si no se configuran todavía, `release.yml` compila el APK usando firma debug fallback sin fallar).*
2. Publicar el primer GitHub Release ejecutando:
   ```powershell
   git tag v1.0.0
   git push origin v1.0.0
   ```
3. *(En dispositivo físico Android con la báscula S400)* Configurar `MAC`, `ble_key` y `login_token` en **Ajustes → Onboarding BLE S400** y realizar la primera captura real + sincronización LAN con el PC Windows.
