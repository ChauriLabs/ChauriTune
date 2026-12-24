@echo off
setlocal EnableExtensions DisableDelayedExpansion
title Chauri Tune - Rescate (deshacer todo)

rem --- Las herramientas de Windows se llaman con su ruta completa: cmd.exe busca primero en la carpeta actual, y un
rem     "powershell.exe" que alguien haya dejado en Descargas se ejecutaria con permisos de administrador ---
set "AQUI=%~dp0"
set "YO=%~f0"
set "SIS=%SystemRoot%\System32"
rem     (desde un programa de 32 bits, la verdadera System32 se llama "Sysnative")
if exist "%SystemRoot%\Sysnative\cmd.exe" set "SIS=%SystemRoot%\Sysnative"
set "PS51=%SIS%\WindowsPowerShell\v1.0\powershell.exe"

rem --- Comprobar permisos de administrador ---
rem     (ninguna de las dos formas depende del servicio "Servidor", que Chauri Tune puede desactivar)
"%SIS%\fltmc.exe" >nul 2>&1 && goto admin
"%SIS%\reg.exe" query "HKU\S-1-5-19" >nul 2>&1 && goto admin
if /i "%~1"=="elevado" (
    echo No se pudieron obtener permisos de administrador.
    echo Hace clic derecho sobre este archivo y elegi "Ejecutar como administrador".
    pause
    exit /b 1
)
rem La ruta va por una variable de entorno: asi funciona aunque tenga comillas, espacios o "&".
rem Se eleva cmd.exe (firmado por Windows) y no el .bat: asi el .bat descargado no vuelve a mostrar
rem el aviso "Advertencia de seguridad" por segunda vez.
set "OPT_ARG=/c ""%YO%" elevado""
"%PS51%" -NoProfile -Command "Start-Process -FilePath ($env:SystemRoot + '\System32\cmd.exe') -ArgumentList $env:OPT_ARG -Verb RunAs -ErrorAction Stop" 2>nul
if not "%errorlevel%"=="0" (
    echo No se dieron los permisos de administrador, asi que no se hizo nada.
    pause
    exit /b 1
)
exit /b 0

:admin
rem --- Trabajar desde la carpeta de Windows y no desde Descargas (tambien sirve si esto esta en una carpeta de red) ---
cd /d "%SystemRoot%\System32"

rem --- Verificar que el script este en la misma carpeta ---
if not exist "%AQUI%ChauriTune.ps1" (
    echo No encuentro ChauriTune.ps1 en la misma carpeta que este archivo.
    echo Si lo abriste desde adentro del .zip, primero extrae todo. Si esta en una carpeta de red,
    echo copia la carpeta entera a un disco de esta PC y volve a ejecutar.
    pause
    exit /b 1
)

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
"%PS51%" -NoProfile -ExecutionPolicy Bypass -STA -File "%AQUI%ChauriTune.ps1" -Relanzado -DeshacerTodo
set "COD=%errorlevel%"
if not "%COD%"=="0" echo El rescate termino con avisos (codigo %COD%): lee lo que dice arriba.
pause
exit /b %COD%
