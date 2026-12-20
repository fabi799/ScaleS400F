# GITHUB_ACTIONS.md — Guía de CI/CD, Secretos y Auditoría de Workflows

Documentación operativa de los flujos de **GitHub Actions** y política de seguridad/cuotas para **ScaleS400 Local**.

---

## 1. Calendario de Activación de Workflows

Las plantillas oficiales residen inicialmente en `templates/github_workflows/` para evitar falsos rojos mientras no exista `pubspec.yaml`:

| Plantilla | Destino al activar | Fase de activación | Disparadores |
| :--- | :--- | :---: | :--- |
| `templates/github_workflows/ci.yml` | `.github/workflows/ci.yml` | **Fase 1** (al crear proyecto Flutter) | `push` / `pull_request` a `main` (con `paths-ignore`) + `workflow_dispatch` |
| `templates/github_workflows/release.yml` | `.github/workflows/release.yml` | **Fase 4** (al preparar entregas) | `push` de tags `v*.*.*` + `workflow_dispatch` (`tag_name`) |

---

## 2. Resumen de Pipelines

### 2.1 `ci.yml` — Analyze, Test & Build
- **Permisos:** `contents: read` (mínimo privilegio).
- **Concurrencia:** `cancel-in-progress: true` por rama/workflow.
- **`paths-ignore`:** `**.md`, `docs/**`, `LICENSE`, `instalar_repos.bat` (evita gastar minutos en cambios de documentación).
- **Jobs:**
  1. `analyze-and-test` (`ubuntu-latest`): `flutter pub get`, `dart format --output=none --set-exit-if-changed .`, `flutter analyze --fatal-infos`, `flutter test --coverage`.
  2. `build-android` (`ubuntu-latest`, `needs: analyze-and-test`): Java 17 (Temurin) con caché de Gradle + `flutter build apk --debug` + artefacto `android-debug-apk` (retención 7 días).
  3. `build-windows` (`windows-latest`, `needs: analyze-and-test`): `flutter build windows --release` + empaquetado `ScaleS400Local-windows-x64-ci.zip` + artefacto `windows-release-zip` (retención 7 días).

### 2.2 `release.yml` — Android APK & Windows Portable
- **Jobs:**
  1. `verify` (`ubuntu-latest`): `flutter pub get`, `flutter analyze`, `flutter test`.
  2. `build-android-release` (`ubuntu-latest`, `needs: verify`): decodifica keystore desde GitHub Secrets si está configurado, genera `android/key.properties` temporalmente en el runner, compila `flutter build apk --release` y sube el APK.
  3. `build-windows-release` (`windows-latest`, `needs: verify`): compila `flutter build windows --release` y empaqueta el ZIP portable.
  4. `publish-release` (`ubuntu-latest`, `needs: [build-android-release, build-windows-release]`): descarga artefactos, genera `SHA256SUMS.txt` y publica el **GitHub Release** con `softprops/action-gh-release@v2`.

---

## 3. Hallazgos de Auditoría en Plantillas (Ajustes Obligatorios al Activar)

Durante la revisión de Fase 0 se detectaron **4 mejoras concretas** que deben aplicarse al copiar las plantillas a `.github/workflows/`:

1. **`release.yml` — Bug en nombre de versión con `workflow_dispatch` (líneas 78 y 104):**
   - *Problema:* Actualmente usa `GITHUB_REF_NAME`, que al lanzar `workflow_dispatch` vale `main` en lugar de `inputs.tag_name`, generando ficheros `ScaleS400Local-android-main.apk` en vez de `v0.1.0-beta`.
   - *Corrección:* Definir a nivel de workflow/job `RELEASE_VERSION: ${{ inputs.tag_name || github.ref_name }}` y usar `$RELEASE_VERSION` / `$env:RELEASE_VERSION` al renombrar APK y ZIP.
2. **`release.yml` — Principio de mínimo privilegio en `permissions` (líneas 19–20):**
   - *Problema:* Declara `permissions: contents: write` a nivel raíz, otorgando permisos de escritura a los 4 jobs (incluidos `verify` y builds).
   - *Corrección:* Declarar `permissions: contents: read` a nivel raíz y añadir `permissions: contents: write` **exclusivamente** en el job `publish-release`.
3. **`release.yml` — Comprobación de secreto en `if:` de paso (línea 56):**
   - *Problema:* `if: ${{ secrets.ANDROID_KEYSTORE_BASE64 != '' }}` puede fallar o quedar restringido según contexto de evaluación en pasos de Actions.
   - *Corrección:* Quitar el `if:` del paso, pasar las variables en `env:` y comprobar `if [ -n "$ANDROID_KEYSTORE_BASE64" ]; then ... fi` dentro del script `bash`.
4. **`ci.yml` — Fijación de versión de Flutter (recomendado en Fase 1):**
   - *Observación:* Usar solo `channel: stable` hace que el runner actualice silenciosamente a nuevas versiones de Flutter, pudiendo introducir nuevos avisos que rompan `--fatal-infos`.
   - *Recomendación:* Fijar `flutter-version` exacta (ej. `'3.29.x'`) al crear el proyecto en Fase 1 y actualizarla de forma controlada.

---

## 4. Política de Secretos (GitHub Repository Secrets)

**Nunca** commitear keystores, `key.properties`, PATs ni claves BLE en el repositorio. Configurar estos 4 secretos en **GitHub → Settings → Secrets and variables → Actions → Repository secrets** antes de la Fase 4:

| Nombre del Secreto | Descripción | Obligatorio |
| :--- | :--- | :---: |
| `ANDROID_KEYSTORE_BASE64` | Archivo `.jks` de firma codificado en Base64 en una sola línea | Para APK firmado en Release |
| `ANDROID_KEYSTORE_PASSWORD` | Contraseña del keystore (`storePassword`) | Para APK firmado en Release |
| `ANDROID_KEY_ALIAS` | Alias de la clave dentro del keystore (`keyAlias`) | Para APK firmado en Release |
| `ANDROID_KEY_PASSWORD` | Contraseña de la clave privada (`keyPassword`) | Para APK firmado en Release |

### Cómo generar el Keystore y su Base64 en Windows PowerShell (local, fuera del repo)
```powershell
# 1. Generar keystore en una carpeta privada FUERA del repositorio (ej. $env:USERPROFILE\secrets)
New-Item -ItemType Directory -Force "$env:USERPROFILE\secrets" | Out-Null
keytool -genkey -v -keystore "$env:USERPROFILE\secrets\scales400-upload.jks" `
  -keyalg RSA -keysize 2048 -validity 10000 -alias scales400

# 2. Copiar el Base64 directamente al portapapeles (sin dejar archivos en el workspace)
[Convert]::ToBase64String([IO.File]::ReadAllBytes("$env:USERPROFILE\secrets\scales400-upload.jks")) | Set-Clipboard
```

---

## 5. Auditoría de `.gitignore` y Control de Cuotas

### Verificación de `.gitignore`
El archivo `.gitignore` raíz excluye correctamente:
- `repos_referencia/`, `exports/`, `backups/`, `logs/`
- Bases de datos locales (`*.db`, `*.db-wal`, `*.db-shm`, `*.sqlite*`)
- Secretos y firma (`.env*`, `key.properties`, `*.jks`, `*.keystore`, `*ble_key*`, `*login_token*`, `*github_pat*`, `secrets/`)
- Datos exportados (`*.csv`, `*.xlsx`), permitiendo únicamente `!test/fixtures/**` para fixtures sintéticos.

> **Sugerencia menor para Fase 1:** añadir `*sync_secret*`, `*lan_token*` y `*.scales400sync` a la sección de secretos/datos locales de `.gitignore`.

### Higiene de Cuota en GitHub Actions
- En repositorios privados de GitHub, los runners `windows-latest` consumen el **doble de minutos (2x)** respecto a `ubuntu-latest`.
- Mantener `paths-ignore` activo, `concurrency` con cancelación automática, caché de Flutter y Gradle, y generar `*.g.dart` (`drift`) en local (ADR-009) mantiene los tiempos de CI bajos y predecibles.
