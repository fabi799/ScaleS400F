# Starter Pack v5 — Proyecto Xiaomi Scale S400 Local (Android BLE + Windows Analytics + LAN Wi-Fi Sync)

Todo viene ya organizado dentro de la carpeta `ScaleS400Local/`.

## Qué cambia en la v5
- **LAN Sync por Wi-Fi fijado como opción preferida por defecto:** Windows actúa como servidor HTTP local + descubrimiento mDNS (`_scales400._tcp`) + emparejamiento inicial por QR con token secreto compartido + merge bidireccional en un único `POST /sync` iniciado desde Android.
- **Regla de propuesta y confirmación previa:** El prompt instruye explícitamente a Antigravity para que, si tiene una idea mejor para la sincronización (o una mejora técnica sobre LAN Sync), la proponga con pros y contras y **pregunte antes de implementar nada**.
- Mantiene intactas todas las mejoras previas: BLE solo en Android, Windows como centro de análisis sin pila BLE, 9 repositorios clonables con `instalar_repos.bat`, `.gitignore` estricto, GitHub Actions (`ci.yml` y `release.yml`), importador de Xiaomi Smart Home y plan MVP realista.

## Contenido de `ScaleS400Local/`
1. `PROMPT_LANZADOR.md` — Prompt corto para pegar en Antigravity y arrancar automáticamente la Fase 0.
2. `PROMPT_ANTIGRAVITY.md` — Especificación maestra completa (v5).
3. `.gitignore` — Excluye `repos_referencia/`, `exports/`, claves BLE, secretos, keystores, DBs locales y builds.
4. `templates/github_workflows/ci.yml` y `release.yml` — Plantillas de GitHub Actions.
5. `instalar_repos.bat` — Clona/actualiza en 1 clic los 9 repositorios de referencia en `repos_referencia/`.
6. `REPOSITORIOS_REFERENCIA.md`, `AGENTS.md`, `HANDOFF.md` y carpeta `exports/`.

## Cómo empezar en 3 pasos
1. Descomprime el ZIP en tu carpeta de proyectos (por ejemplo, `E:\Projectos\`) para obtener `ScaleS400Local\`.
2. Ejecuta `instalar_repos.bat` dentro de `ScaleS400Local\` para clonar los 9 repositorios en `repos_referencia\`.
3. Abre `ScaleS400Local\` en **Google Antigravity**, copia el texto de `PROMPT_LANZADOR.md` y pégalo en el chat.
