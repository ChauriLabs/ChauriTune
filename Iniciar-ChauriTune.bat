@echo off
title Chauri Tune

rem Abre Chauri Tune.
rem El permiso de administrador lo pide el propio programa al abrir.
rem PowerShell se llama con su ruta completa: asi nunca corre otro "powershell.exe" que alguien haya dejado en esta carpeta.

if not exist "%~dp0ChauriTune.ps1" (
    echo No encuentro ChauriTune.ps1 en la misma carpeta que este archivo.
    echo Si lo abriste desde adentro del .zip, primero extrae todo.
    pause
    exit /b 1
)
cd /d "%SystemRoot%\System32"

echo Abriendo Chauri Tune. Si Windows pide permiso de administrador, acepta.
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -File "%~dp0ChauriTune.ps1"
set "COD=%errorlevel%"
if not "%COD%"=="0" pause
exit /b %COD%
