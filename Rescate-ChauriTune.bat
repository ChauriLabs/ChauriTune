@echo off
title Chauri Tune - Rescate (deshacer todo)

rem Deshace todo lo que cambio Chauri Tune, sin abrir la ventana.
rem El permiso de administrador lo pide el propio programa al abrir.
rem PowerShell se llama con su ruta completa: asi nunca corre otro "powershell.exe" que alguien haya dejado en esta carpeta.

if not exist "%~dp0ChauriTune.ps1" (
    echo No encuentro ChauriTune.ps1 en la misma carpeta que este archivo.
    echo Si lo abriste desde adentro del .zip, primero extrae todo.
    pause
    exit /b 1
)
cd /d "%SystemRoot%\System32"

echo.
echo  RESCATE: se van a deshacer TODOS los cambios que Chauri Tune registro.
echo  Cerra esta ventana si no queres continuar.
if defined SAFEBOOT_OPTION (
    echo.
    echo  ATENCION: estas en Modo seguro. Ahi no funciona el Programador de tareas de Windows: lo que dependa
    echo  de el queda pendiente. Despues reinicia en modo normal y volve a ejecutar este archivo.
)
echo.
pause
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -File "%~dp0ChauriTune.ps1" -DeshacerTodo
set "COD=%errorlevel%"
if not "%COD%"=="0" echo El rescate termino con avisos (codigo %COD%): lee lo que dice arriba.
if not "%COD%"=="0" pause
exit /b %COD%
