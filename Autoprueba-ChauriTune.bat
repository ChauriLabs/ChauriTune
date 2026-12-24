@echo off
title Chauri Tune - Autoprueba

rem Abre Chauri Tune y lo recorre entero en modo simulacion.
rem El permiso de administrador lo pide el propio programa al abrir.
rem PowerShell se llama con su ruta completa: asi nunca corre otro "powershell.exe" que alguien haya dejado en esta carpeta.

if not exist "%~dp0ChauriTune.ps1" (
    echo No encuentro ChauriTune.ps1 en la misma carpeta que este archivo.
    echo Si lo abriste desde adentro del .zip, primero extrae todo.
    pause
    exit /b 1
)
cd /d "%SystemRoot%\System32"

echo Autoprueba de Chauri Tune: recorre toda la herramienta en modo simulacion.
echo No cambia nada en tu sistema. Al terminar deja un informe en el Escritorio.
echo.
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -File "%~dp0ChauriTune.ps1" -Autoprueba
set "COD=%errorlevel%"
if not "%COD%"=="0" pause
exit /b %COD%
