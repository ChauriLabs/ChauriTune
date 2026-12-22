# Corre toda la batería de pruebas de Chauri Tune, en español y en inglés, y deja un resumen.
# Nada roba el foco: las pruebas corren ocultas y las copias de la app se abren en simulación, con datos aparte, fuera de
# la pantalla y sin botón en la barra de tareas; al terminar se cierran.
# Las pruebas no dependen unas de otras: corren varias a la vez y la salida de cada una se muestra cuando termina.
# Uso (desde la carpeta de Chauri Tune):
#   powershell -NoProfile -ExecutionPolicy Bypass -File suite-tests\Correr-Suite.ps1               todo, en español e inglés
#   powershell -NoProfile -ExecutionPolicy Bypass -File suite-tests\Correr-Suite.ps1 -SoloEspanol  las copias de la app solo en español
#   powershell -NoProfile -ExecutionPolicy Bypass -File suite-tests\Correr-Suite.ps1 -Paralelo 1   de a una (en una PC modesta)
# Devuelve 0 si todo da bien y 1 si algo falla. El resumen también queda en suite-tests\ultimo-resultado.txt.
param([switch]$SoloEspanol, [int]$Paralelo = 0)
$ErrorActionPreference = 'Continue'
$aqui = $PSScriptRoot
. (Join-Path $aqui 'Comun-Suite.ps1')
$raiz = Raiz-Proyecto
$es = Join-Path $raiz 'ChauriTune.ps1'
$ps = Join-Path $env:windir 'System32\WindowsPowerShell\v1.0\powershell.exe'
if ($Paralelo -lt 1) { $Paralelo = [math]::Max(1, [math]::Min(4, [math]::Floor([Environment]::ProcessorCount / 2))) }
$tmp = Join-Path $env:TEMP ('ChauriTune-suite-salida-{0}' -f $PID)
[void](New-Item -ItemType Directory -Force $tmp)
$total = [Diagnostics.Stopwatch]::StartNew()
# El script en inglés: el que está al lado o, si no está (como en el repositorio), uno armado en una carpeta temporal
$en = Script-Ingles -Raiz $raiz -Carpeta $tmp
if (-not $en) { Write-Host 'No está ChauriTune-en.ps1 y no se pudo armar (hace falta Python): se prueba solo el español.' -ForegroundColor Yellow }

$pasos = [System.Collections.ArrayList]::new()
function Sumar-Paso([string]$Nombre, [string]$Idioma, [string]$Archivo, [string[]]$Argumentos) {
    [void]$pasos.Add(@{ N = $Nombre; I = $Idioma; A = $Archivo; Arg = $Argumentos; Otra = ($Nombre -in 'Test-Paridad', 'Test-SeguridadTarjetas'); Vez = 0; Seg = 0.0; Nota = ''; Res = ''; Proc = $null })
}
$idiomas = @(, @('ES', $es))
if ($en) { $idiomas += , @('EN', $en) }
# Primero las largas: así ninguna queda sola para el final
foreach ($p in $idiomas) {
    if ($SoloEspanol -and $p[0] -eq 'EN') { continue }
    Sumar-Paso 'Test-SeguridadTarjetas' $p[0] (Join-Path $aqui 'Test-SeguridadTarjetas.ps1') @('-Script', $p[1])
    Sumar-Paso 'Test-Paridad' $p[0] (Join-Path $aqui 'Test-Paridad.ps1') @('-Script', $p[1])
}
foreach ($p in $idiomas) {
    Sumar-Paso 'Test-Reversion' $p[0] (Join-Path $aqui 'Test-Reversion.ps1') @('-Script', $p[1])
    Sumar-Paso 'Verificar.ps1' $p[0] (Join-Path $raiz 'tests\Verificar.ps1') @('-Script', $p[1])
}
Sumar-Paso 'Test-Idiomas' 'ES y EN' (Join-Path $aqui 'Test-Idiomas.ps1') @('-Carpeta', $raiz, '-Ingles', $en)
Sumar-Paso 'Test-CSharp5' 'ES y EN' (Join-Path $aqui 'Test-CSharp5.ps1') @('-Carpeta', $raiz, '-Ingles', $en)
foreach ($p in $idiomas) { Sumar-Paso 'Test-ContrasteAA' $p[0] (Join-Path $aqui 'Test-ContrasteAA.ps1') @('-Script', $p[1]) }

$pids = [System.Collections.ArrayList]::new()
function Lanzar-Paso($P) {
    $P.Vez++
    $P.Salida = Join-Path $tmp ('{0:000}-{1}.txt' -f $pids.Count, $P.Vez)
    $P.Reloj = [Diagnostics.Stopwatch]::StartNew()
    # Con -Command (y no -File) para que la salida quede en UTF-8. El 99 delata a una prueba que no llegó a su "exit".
    $lleva = (@($P.Arg | ForEach-Object { if ($_ -like '-*') { $_ } else { "'" + ([string]$_).Replace("'", "''") + "'" } }) -join ' ')
    $orden = "[Console]::OutputEncoding = [Text.UTF8Encoding]::new(); `$global:LASTEXITCODE = 99; try { & '{0}' {1} } catch { Write-Host ('  ERROR: ' + `$_) ; exit 1 }; exit `$LASTEXITCODE" -replace '\{0\}', $P.A.Replace("'", "''").Replace('$', '$$') -replace '\{1\}', $lleva.Replace('$', '$$')
    $P.Proc = Start-Process -FilePath $ps -ArgumentList ('-NoProfile -ExecutionPolicy Bypass -Command "{0}"' -f $orden) -WindowStyle Hidden -PassThru -RedirectStandardOutput $P.Salida -RedirectStandardError ($P.Salida + '.err')
    [void]$P.Proc.Handle      # sin esto, PowerShell 5.1 no guarda el código de salida
    [void]$pids.Add($P.Proc.Id)
}
function Mostrar-Salida($P, [int]$Codigo) {
    Write-Host ''
    Write-Host ('=== {0} ({1}) · {2:0} s{3}' -f $P.N, $P.I, $P.Reloj.Elapsed.TotalSeconds, $(if ($Codigo -ne 0) { ' · código ' + $Codigo })) -ForegroundColor Cyan
    foreach ($a in $P.Salida, ($P.Salida + '.err')) {
        if (-not (Test-Path -LiteralPath $a)) { continue }
        foreach ($l in [IO.File]::ReadAllLines($a, [Text.Encoding]::UTF8)) {
            if (-not $l.Trim()) { continue }
            Write-Host $l -ForegroundColor $(if ($l -match '^\s*(FALLA|ERROR)|falla\(s\)') { 'Red' } elseif ($l -match '^\s*ok:|^Todo en orden') { 'Green' } else { 'Gray' })
        }
    }
}
Write-Host ('{0} pruebas, de a {1} a la vez. La salida de cada una aparece cuando termina.' -f $pasos.Count, $Paralelo)
$cola = [System.Collections.Queue]::new($pasos)
$corren = [System.Collections.ArrayList]::new()
try {
    while ($cola.Count -or $corren.Count) {
        while ($cola.Count -and $corren.Count -lt $Paralelo) { $p = $cola.Dequeue(); Lanzar-Paso $p; [void]$corren.Add($p) }
        foreach ($p in @($corren | Where-Object { $_.Proc.HasExited })) {
            $p.Proc.WaitForExit()
            $cod = $p.Proc.ExitCode
            $p.Seg += $p.Reloj.Elapsed.TotalSeconds
            [void]$corren.Remove($p)
            Mostrar-Salida $p $cod
            if ($cod -ne 0 -and $p.Otra -and $p.Vez -eq 1) {
                # Estas pruebas leen el estado real de Windows: si algo cambió en la PC justo durante la corrida (una tarea
                # de Windows, una actualización), se repiten una vez y el resumen lo dice.
                Write-Host '  (se repite una vez: el estado real de la PC pudo cambiar durante la prueba)' -ForegroundColor Yellow
                Lanzar-Paso $p; [void]$corren.Add($p)
                continue
            }
            if ($cod -eq 0 -and $p.Vez -gt 1) { $p.Nota = ' *' }
            $p.Res = $(if ($cod -eq 0) { 'bien' + $p.Nota } else { 'FALLA' })
        }
        if ($corren.Count) { Start-Sleep -Milliseconds 150 }
    }
} finally {
    foreach ($p in $corren) { if (-not $p.Proc.HasExited) { try { Stop-Process -Id $p.Proc.Id -Force -ErrorAction Stop } catch { } } }
}
# Ninguna copia abierta por esta corrida tiene que quedar viva (la carpeta de cada copia termina con el número de su prueba)
$quedan = @(Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" -ErrorAction SilentlyContinue | Where-Object { [string]$_.CommandLine -match 'ChauriTune-suite\\[^\\"]+-(\d+)\\' -and $pids -contains [int]$Matches[1] })
foreach ($q in $quedan) { try { Stop-Process -Id $q.ProcessId -Force -ErrorAction Stop } catch { } }

$malos = @($pasos | Where-Object { $_.Res -notlike 'bien*' })
$lineas = [System.Collections.ArrayList]::new()
[void]$lineas.Add(('Batería de pruebas de Chauri Tune · {0:yyyy-MM-dd HH:mm} · {1} s en total' -f (Get-Date), [math]::Round($total.Elapsed.TotalSeconds)))
[void]$lineas.Add(('ChauriTune.ps1 {0}' -f (Get-FileHash -LiteralPath $es -Algorithm SHA256).Hash.ToLower()))
if ($en) { [void]$lineas.Add(('ChauriTune.ps1 en inglés {0}' -f (Get-FileHash -LiteralPath $en -Algorithm SHA256).Hash.ToLower())) }
[void]$lineas.Add('')
foreach ($r in @($pasos | Sort-Object { $_.N }, { $_.I })) { [void]$lineas.Add(('{0,-24} {1,-8} {2,-6} {3,4:0} s' -f $r.N, $r.I, $r.Res, $r.Seg)) }
if (@($pasos | Where-Object { $_.Nota }).Count) { [void]$lineas.Add('* Falló una vez y dio bien al repetirla: el estado real de la PC cambió durante la primera corrida.') }
if ($quedan.Count) { [void]$lineas.Add(('Copias de prueba que quedaron abiertas (se cerraron): {0}' -f $quedan.Count)) }
[void]$lineas.Add('')
[void]$lineas.Add($(if ($malos.Count) { ('{0} de {1} pruebas fallaron.' -f $malos.Count, $pasos.Count) } else { ('Las {0} pruebas dieron bien.' -f $pasos.Count) }))
Write-Host ''
Write-Host '=== Resumen' -ForegroundColor Cyan
foreach ($l in $lineas) { Write-Host $l -ForegroundColor $(if ($l -match 'FALLA|fallaron') { 'Red' } elseif ($l -match 'dieron bien') { 'Green' } else { 'Gray' }) }
try { [IO.File]::WriteAllLines((Join-Path $aqui 'ultimo-resultado.txt'), [string[]]$lineas, [Text.UTF8Encoding]::new($true)) } catch { }
try { Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction Stop } catch { }
if ($malos.Count -or $quedan.Count) { exit 1 }
exit 0
