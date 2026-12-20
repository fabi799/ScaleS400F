# Prompt Lanzador para Google Antigravity (v5)

Copia y pega este texto corto directamente en el chat de **Google Antigravity** una vez hayas abierto la carpeta `ScaleS400Local` (y hayas ejecutado `instalar_repos.bat`):

---

Lee íntegramente los archivos de este workspace en el siguiente orden antes de responder o modificar nada:
1. `PROMPT_ANTIGRAVITY.md` (especificación maestra v5: BLE solo en Android, Windows como centro de análisis, LAN Sync por Wi-Fi como sincronización preferida por defecto y plan MVP).
2. `AGENTS.md` (reglas operativas, seguridad, licencias y CI/CD).
3. `HANDOFF.md` (estado actual y puntos pendientes).
4. `REPOSITORIOS_REFERENCIA.md` (guía de los repos clonados en `./repos_referencia/`).
5. `.gitignore` y las plantillas en `templates/github_workflows/`.

Una vez leídos todos esos documentos, **ejecuta estrictamente la Fase 0 definida en `PROMPT_ANTIGRAVITY.md`**:
- Comprueba que `./repos_referencia/` contiene los repositorios descargados y audítalos para documentar el protocolo BLE de la Xiaomi S400 (`Pasivo 0xFE95`, `Live` y `After-Weigh-In / Backfill`).
- Diseña la arquitectura respetando la separación de plataformas (**Android = captura BLE + Health Connect + app móvil**; **Windows = centro de visualización, analítica avanzada, importación/exportación y servidor local de sincronización sin pila BLE**).
- En cuanto a la **sincronización Móvil ↔ PC**, mi opción elegida por defecto es **LAN Sync por Wi-Fi** (PC como servidor HTTP local + descubrimiento mDNS + emparejamiento inicial por QR con token compartido + merge bidireccional en un `POST /sync`). **Si consideras que existe una idea mejor, una arquitectura de red más fiable o un método alternativo claramente más conveniente para este caso, propónmelo con pros/contras y pregúntame antes de implementar nada.**
- Crea y actualiza toda la documentación y archivos de gobernanza solicitados para la Fase 0 (`AGENTS.md`, `HANDOFF.md`, `.agent/rules/project-rules.md`, `docs/ARCHITECTURE.md`, `docs/GITHUB_ACTIONS.md`, `docs/DECISIONS.md`, `docs/ROADMAP.md`, `CHANGELOG.md`).
- **NO generes todavía código de producción de la Fase 1:** al terminar la Fase 0, preséntame el resumen de hallazgos, tu propuesta de arquitectura/sincronización (incluyendo cualquier idea mejor si la tienes) y pregúntame confirmación explícita + la URL de mi repositorio de GitHub antes de implementar nada.
