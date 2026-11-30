@echo off
setlocal
title Chauri Tune - Rescate (deshacer todo)

rem --- Comprobar permisos de administrador (sin depender del servicio "Servidor") ---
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

if not exist "%~dp0ChauriTune.ps1" (
    echo No encuentro ChauriTune.ps1 en la misma carpeta que este archivo.
    pause
    exit /b 1
)

echo.
echo  RESCATE: se van a deshacer TODOS los cambios que Chauri Tune registro.
echo  Cerra esta ventana si no queres continuar.
echo.
pause
cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -STA -File "%~dp0ChauriTune.ps1" -Relanzado -DeshacerTodo
pause
