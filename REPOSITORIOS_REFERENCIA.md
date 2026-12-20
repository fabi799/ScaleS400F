# Repositorios de Referencia — Proyecto Xiaomi Scale S400 Local

Este documento resume los repositorios descargados por `instalar_repos.bat` dentro de `repos_referencia/`, qué parte específica aporta cada uno y qué precauciones de licencia debes mantener.

> **Importante:** `.gitignore` ya excluye `repos_referencia/` para no mezclar código de terceros en tu repositorio personal de GitHub.

| Carpeta local | Repositorio GitHub | Para qué sirve en este proyecto | Licencia / Uso |
| :--- | :--- | :--- | :--- |
| `ha-xiaomi-s400` | `https://github.com/snelstim/ha-xiaomi-s400` | **El más completo para la S400 (`yunmai.scales.ms104`).** Muestra cómo leer tanto el modo *Live* como las mediciones guardadas (*After-Weigh-In / Backfill*), recuperando la **evaluación nativa de la báscula** (grasa, músculo, agua, proteína, hueso, grasa visceral, TMB, edad metabólica, tipo corporal, body score y frecuencia cardíaca). | Apache-2.0 |
| `xiaomi-s400-live` | `https://github.com/nokistin/xiaomi-s400-live` | Implementación muy clara del handshake **BLE GATT Mi Home v2** (`UPNP 0x10`, `AVDTP 0x19`, `CMTP 0x1b`, `VEND1A 0x1a`, `HKDF-SHA256`, `HMAC-SHA256`, `AES-CCM`) y streaming de peso cada ~0.3 s. | Apache-2.0 |
| `miscale` | `https://github.com/mnm-matin/miscale` | Decodificación de anuncios BLE pasivos (AES-128-CCM con `ble_key` de 32 hex), fórmulas fallback de composición corporal y ejemplo de servidor/app Android local. | Sin archivo `LICENSE` en el repo *(usar fórmulas públicas documentadas, no copiar código literalmente)* |
| `ScaleLauncher` | `https://github.com/1260er/ScaleLauncher` | Referencia Android de puente BLE GATT autenticado para S400, escritura en **Health Connect** y patrón de cola persistente/deduplicación. | **GPL-3.0** *(solo estudio de protocolo/arquitectura si tu app no será GPL)* |
| `Xiaomi-cloud-tokens-extractor` | `https://github.com/PiotrMachowski/Xiaomi-cloud-tokens-extractor` | Herramienta práctica que ejecutarás **una sola vez** para extraer de tu cuenta de Xiaomi la MAC de la báscula, el `login_token` (24 hex) y la `ble_key` (32 hex), incluso con 2FA y captcha. | MIT |
| `xiaomi-ble` | `https://github.com/Bluetooth-Devices/xiaomi-ble` | Parseo estándar de tramas MiBeacon (`0xFE95`) de dispositivos Bluetooth Xiaomi. | Apache-2.0 |
| `openScale` | `https://github.com/oliexdev/openScale` | Referencia de métricas derivadas, UX de seguimiento, objetivos y formatos de exportación/importación CSV. | **GPL-3.0** *(solo referencia conceptual)* |
| `mi-scale-exporter` | `https://github.com/lswiderski/mi-scale-exporter` | Referencia en C#/.NET MAUI con soporte S400 y documentación práctica sobre la convivencia entre apps locales y Xiaomi Home. | Apache-2.0 |
| `ble-scale-sync` | `https://github.com/KristianP26/ble-scale-sync` | Referencia de arquitectura extensible para múltiples básculas y conectores de sincronización externa. | **GPL-3.0** *(solo estudio conceptual/arquitectónico)* |

## Nota técnica clave sobre la Xiaomi S400 (`MJTZC01YM` / `yunmai.scales.ms104`)

1. **Dos credenciales distintas:**
   - `ble_key` (32 caracteres hex / 16 bytes): sirve para descifrar *advertisements* pasivos BLE (`0xFE95`).
   - `login_token` (24 caracteres hex / 12 bytes): sirve para autenticarse por BLE GATT (Mi Home v2) y leer streaming en vivo o descargar mediciones completas almacenadas en la memoria interna de la báscula.
2. **Convivencia con Xiaomi Home:**
   - La S400 solo admite un cliente autenticado activo a la vez. El flujo recomendado por la comunidad es **exportar primero el histórico de Xiaomi Smart Home**, extraer MAC + `login_token` + `ble_key` con `Xiaomi-cloud-tokens-extractor`, y después eliminar el dispositivo de Xiaomi Home (**sin hacer reset de fábrica**) para que tu app local tenga acceso limpio y exclusivo.
3. **Evaluación nativa vs. fórmulas fallback:**
   - Si capturas en modo *After-Weigh-In* (dejando que la báscula finalice su medición sin conexión activa y leyendo luego su registro almacenado), obtienes la evaluación oficial que calcula la propia S400 y la frecuencia cardíaca. En modo *Live* o *Pasivo*, obtienes peso + impedancias y tu app calcula las estimaciones en local con fórmulas fallback.
