@echo off
setlocal
title Chauri Tune - Autoprueba

rem --- Comprobar permisos de administrador ---
rem     (fltmc no depende del servicio "Servidor", que Chauri Tune puede desactivar)
fltmc >nul 2>&1
if %errorlevel% neq 0 (
    if /i "%~1"=="elevado" (
        echo No se pudieron obtener permisos de administrador.
        echo Hace clic derecho sobre este archivo y elegi "Ejecutar como administrador".
        pause
        exit /b 1
    )
    rem La ruta va por una variable de entorno: asi funciona aunque tenga comillas, espacios o "&".
    rem Se eleva cmd.exe (firmado por Windows) y no el .bat: asi el .bat descargado no vuelve a mostrar
    rem el aviso "Advertencia de seguridad" por segunda vez.
    set "OPT_ARG=/c ""%~f0" elevado""
    powershell.exe -NoProfile -Command "Start-Process -FilePath cmd.exe -ArgumentList $env:OPT_ARG -Verb RunAs"
    exit /b
)

rem --- Verificar que el script este en la misma carpeta ---
if not exist "%~dp0ChauriTune.ps1" (
    echo No encuentro ChauriTune.ps1 en la misma carpeta que este archivo.
    echo Ponelos juntos y volve a ejecutar.
    pause
    exit /b 1
)

cd /d "%~dp0"
echo Autoprueba de Chauri Tune: recorre toda la herramienta en modo simulacion.
echo No cambia nada en tu sistema. Al terminar deja un informe en el Escritorio.
echo.
powershell.exe -NoProfile -ExecutionPolicy Bypass -STA -File "%~dp0ChauriTune.ps1" -Relanzado -Autoprueba
if %errorlevel% neq 0 pause
