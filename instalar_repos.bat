@echo off
setlocal EnableDelayedExpansion
chcp 65001 >nul

echo ============================================================================
echo   INSTALADOR DE REPOSITORIOS DE REFERENCIA - PROYECTO XIAOMI S400 LOCAL
echo ============================================================================
echo.

:: Comprobar si Git esta instalado
where git >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Git no esta instalado o no esta en el PATH del sistema.
    echo Descargalo desde: https://git-scm.com/download/win
    pause
    exit /b 1
)

:: Carpeta destino (puedes pasar una ruta como argumento o usar ./repos_referencia)
set "TARGET_DIR=%~1"
if "%TARGET_DIR%"=="" set "TARGET_DIR=%~dp0repos_referencia"

if not exist "%TARGET_DIR%" (
    echo [INFO] Creando carpeta: "%TARGET_DIR%"
    mkdir "%TARGET_DIR%"
)

pushd "%TARGET_DIR%"
echo [INFO] Directorio de trabajo: %CD%
echo.

call :clone_or_update "ha-xiaomi-s400" "https://github.com/snelstim/ha-xiaomi-s400.git" "Protocolo S400 Live + After-Weigh-In (evaluacion nativa de la bascula) [Apache-2.0]"
call :clone_or_update "xiaomi-s400-live" "https://github.com/nokistin/xiaomi-s400-live.git" "Handshake BLE GATT Mi Home v2 (HKDF-SHA256 + AES-CCM) en Python"
call :clone_or_update "miscale" "https://github.com/mnm-matin/miscale.git" "Decodificador pasivo BLE S400 + formulas fallback de composicion [MIT]"
call :clone_or_update "ScaleLauncher" "https://github.com/1260er/ScaleLauncher.git" "Puente Android S400 GATT + Health Connect + arquitectura outbox [GPL-3.0 - solo referencia]"
call :clone_or_update "Xiaomi-cloud-tokens-extractor" "https://github.com/PiotrMachowski/Xiaomi-cloud-tokens-extractor.git" "Extractor de MAC, login_token (24 hex) y ble_key (32 hex) con soporte 2FA"
call :clone_or_update "xiaomi-ble" "https://github.com/Bluetooth-Devices/xiaomi-ble.git" "Parseo estandar de anuncios MiBeacon 0xFE95"
call :clone_or_update "openScale" "https://github.com/oliexdev/openScale.git" "Referencia de UX, tendencias, metas y exportacion CSV [GPL-3.0 - solo referencia]"
call :clone_or_update "mi-scale-exporter" "https://github.com/lswiderski/mi-scale-exporter.git" "Referencia C#/.NET MAUI con soporte S400 y notas de convivencia Mi Home"
call :clone_or_update "ble-scale-sync" "https://github.com/KristianP26/ble-scale-sync.git" "Referencia multi-bascula y adaptadores de sincronizacion externa"

popd

echo.
echo ============================================================================
echo   PROCESO COMPLETADO
echo ============================================================================
echo.
echo IMPORTANTE:
echo  1. El archivo .gitignore incluido ya excluye "repos_referencia/" para que
echo     nunca subas repositorios de terceros a tu propio GitHub.
echo  2. Ahora abre esta carpeta en Google Antigravity y pega el prompt corto
echo     de PROMPT_LANZADOR.md para ejecutar PROMPT_ANTIGRAVITY.md.
echo.
pause
exit /b 0

:clone_or_update
set "REPO_NAME=%~1"
set "REPO_URL=%~2"
set "REPO_DESC=%~3"

echo ----------------------------------------------------------------------------
echo [REPO] %REPO_NAME%
echo        %REPO_DESC%
echo        URL: %REPO_URL%
if exist "%REPO_NAME%\.git" (
    echo [INFO] Ya existe. Actualizando con git pull...
    git -C "%REPO_NAME%" pull --ff-only
) else (
    echo [INFO] Clonando - shallow clone...
    git clone --depth 1 "%REPO_URL%" "%REPO_NAME%"
)
if errorlevel 1 (
    echo [AVISO] Hubo un problema al clonar/actualizar %REPO_NAME%. Continuando...
) else (
    echo [OK] %REPO_NAME% listo.
)
echo.
goto :eof

