# ScaleS400F — Xiaomi Scale S400 Local (Android BLE + Windows Analytics)

Aplicación **local-first** multiplataforma en **Flutter (Dart)** para leer, analizar, graficar y sincronizar las mediciones de la báscula **Xiaomi Body Composition Scale S400** (`MJTZC01YM` / `yunmai.scales.ms104`) sin depender de la nube de Xiaomi.

## División de Plataformas
- **Android:** Captura BLE real (Pasivo `0xFE95` + GATT Mi Home v2 en Fase 2), Modo Pesaje Rápido, Health Connect (puente a Huawei Health vía Health Sync en Fase 3) y cliente LAN Sync Wi-Fi "Plus".
- **Windows PC:** Centro de análisis multipanel, gráficas interactivas (Día / Semana / Mes / Año), inspector de sensores crudos (`50 kHz` / `250 kHz` / ratio / FC), gestión de histórico, importación/exportación y servidor local LAN Sync — **sin dependencias BLE nativas**.

## Estado del Roadmap
- [x] **Fase 0:** Auditoría BLE S400, arquitectura, ADRs y gobernanza ([docs/ARCHITECTURE.md](docs/ARCHITECTURE.md), [docs/DECISIONS.md](docs/DECISIONS.md)).
- [x] **Fase 1 (MVP Base):** Núcleo local SQLite (`drift` WAL + backups rotativos), motor de composición corporal + rangos saludables, simulador de 12 meses + pesaje en vivo, Dashboard completo S400, gráficas interactivas y CI en GitHub Actions.
- [x] **Fase 2 (BLE Xiaomi S400):** Protocolo S400 en Dart puro (Pasivo `0xFE95 / 0x6E16` + GATT Mi Home v2 + MIoT `siid=9` de 33 campos), `AndroidBleS400Transport` aislado en Android, Modo Pesaje Rápido, Onboarding BLE y visor de logs sanitizados.
- [x] **Fase 3 (Migración, Sync y Salud):** Importadores Xiaomi/CSV/XLSX con backup automático previo, **LAN Sync Wi-Fi "Plus"** (ADR-005: HTTP `41401`, UDP `41400`, mDNS, QR y AEAD `AES-256-GCM`), exportación `.xlsx`/`.csv` y Android Health Connect (puente a Huawei Health).
- [x] **Fase 4 (v1.0.0):** Calendario mensual, comparador fecha/mes, modo invitado, personalización del Dashboard, atajos de teclado en Windows (`Ctrl+R`, `Ctrl+E`, `Ctrl+I`, `Ctrl+N`), comprobador manual de actualizaciones en GitHub Releases y `.github/workflows/release.yml`.

## Desarrollo Local
```powershell
flutter pub get
dart run build_runner build --delete-conflicting-outputs
dart format --output=none --set-exit-if-changed .
flutter analyze --fatal-infos
flutter test --coverage
flutter build windows --release
```

## Licencia
MIT — ver [LICENSE](LICENSE).
