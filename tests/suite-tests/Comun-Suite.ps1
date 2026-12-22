# Funciones comunes de la batería de pruebas. Se cargan con:  . (Join-Path $PSScriptRoot 'Comun-Suite.ps1')
#
# Iniciar-CopiaAislada abre una COPIA de ChauriTune.ps1 (español o inglés) para probarla sin tocar nada de esta PC:
#  - siempre en modo simulación, con una carpeta de datos temporal (copia de solo lectura de C:\ProgramData\ChauriTune);
#  - con nombres propios de ventana única para cada corrida: nunca ve ni le pide nada al Chauri Tune real ni a otra copia;
#  - sin pantalla de carga y con la ventana fuera de la pantalla (-32000), sin activarse ni botón en la barra de tareas;
#  - el módulo de prueba se carga dentro de la copia, deja resultado.json y la copia se cierra siempre al terminar.

# Ajustes que tiene el catálogo completo (el mismo número que dicen LEEME.md, README.en.md y la página web)
$Script:TotalCatalogo = 203

function Raiz-Proyecto {
    # La batería puede estar en <Chauri Tune>\suite-tests o en <repositorio>\tests\suite-tests
    $d = $PSScriptRoot
    while ($d) {
        if (Test-Path -LiteralPath (Join-Path $d 'ChauriTune.ps1')) { return $d }
        $d = Split-Path $d -Parent
    }
    throw 'no se encontró ChauriTune.ps1 en ninguna de las carpetas de arriba'
}
function Buscar-Python {
    foreach ($n in 'python', 'python3') {
        foreach ($c in @(Get-Command $n -CommandType Application -ErrorAction SilentlyContinue)) {
            # El "python" de la Tienda es solo un acceso a la instalación: no responde a --version
            try { $v = & $c.Source --version 2>&1; if ($LASTEXITCODE -eq 0 -and [string]$v -match 'Python 3') { return $c.Source } } catch { }
        }
    }
    return $null
}
function Copiar-Idiomas([string]$Raiz, [string]$Destino) {
    # Copia de trabajo para textos.py: así nunca se toca la carpeta del proyecto
    [void](New-Item -ItemType Directory -Force (Join-Path $Destino 'idiomas'))
    Copy-Item -LiteralPath (Join-Path $Raiz 'ChauriTune.ps1') -Destination $Destino -Force
    Copy-Item -Path (Join-Path $Raiz 'idiomas\*') -Destination (Join-Path $Destino 'idiomas') -Recurse -Force
    # El textos.py del repositorio usa pwsh (PowerShell 7); si esta PC no lo tiene, la copia usa Windows PowerShell
    if (-not (Get-Command pwsh -ErrorAction SilentlyContinue)) {
        $r = Join-Path $Destino 'idiomas\textos.py'
        [IO.File]::WriteAllText($r, [IO.File]::ReadAllText($r).Replace("['pwsh'", "['powershell.exe'"))
    }
}
function Script-Ingles([string]$Raiz, [string]$Carpeta) {
    # ChauriTune-en.ps1 si está al lado del español; si no (como en el repositorio), se arma en una carpeta temporal
    $r = Join-Path $Raiz 'ChauriTune-en.ps1'
    if (Test-Path -LiteralPath $r) { return $r }
    $py = Buscar-Python
    if (-not $py) { return $null }
    $d = Join-Path $Carpeta 'ingles'
    $antes = $env:PSExecutionPolicyPreference
    try {
        Copiar-Idiomas -Raiz $Raiz -Destino $d
        $env:PSExecutionPolicyPreference = 'Bypass'
        $sal = Join-Path $d 'ChauriTune-en.ps1'
        [void]@(& $py (Join-Path $d 'idiomas\textos.py') 'armar' 'en' $sal)
        if (Test-Path -LiteralPath $sal) { return $sal }
    } catch { } finally { $env:PSExecutionPolicyPreference = $antes }
    return $null
}

function Escribir-Ok([string]$T) { Write-Host ('  ok: ' + $T) -ForegroundColor Green }
function Escribir-Falla([string]$T) { Write-Host ('  FALLA: ' + $T) -ForegroundColor Red; $Script:Fallas++ }
function Comprobar([bool]$Cond, [string]$T) { if ($Cond) { Escribir-Ok $T } else { Escribir-Falla $T } }

function Leer-Json([string]$Ruta) {
    if (-not (Test-Path -LiteralPath $Ruta)) { return $null }
    try { return ([IO.File]::ReadAllText($Ruta, [Text.Encoding]::UTF8) | ConvertFrom-Json) } catch { return $null }
}

function Iniciar-CopiaAislada {
    param(
        [Parameter(Mandatory)] [string]$Script,
        [Parameter(Mandatory)] [string]$Modulo,
        [Parameter(Mandatory)] [string]$Etiqueta,
        [int]$LimiteSeg = 420,
        [hashtable]$Entorno = @{},
        [switch]$Conservar
    )
    $ErrorActionPreference = 'Stop'
    $raiz = Join-Path $env:TEMP 'ChauriTune-suite'
    $run = Join-Path $raiz ('{0}-{1:yyyyMMdd-HHmmss}-{2}' -f $Etiqueta, (Get-Date), $PID)
    $datos = Join-Path $run 'pd\ChauriTune'
    [void](New-Item -ItemType Directory -Force $datos)
    $res = @{ Resultado = $null; Carpeta = $run; Error = ''; Segundos = 0 }
    $p = $null
    try {
        # Datos: copia de solo lectura de los de esta PC (si existen)
        $real = Join-Path $env:ProgramData 'ChauriTune'
        if (Test-Path -LiteralPath $real) {
            foreach ($f in 'config.json', 'respaldo.json', 'estadisticas.json', 'antes-despues.json', 'ultima-optimizacion.json', 'nombres-apps.json', 'tamanos.json', 'iconos-juegos.json', 'inicio-visto.json', 'perfiles.json', 'estado-anterior.json', 'salud-ultimo.txt') {
                $o = Join-Path $real $f
                if (Test-Path -LiteralPath $o) { Copy-Item -LiteralPath $o -Destination $datos }
            }
            Get-ChildItem -LiteralPath $real -Filter '*.ico' -ErrorAction SilentlyContinue | Copy-Item -Destination $datos
            Get-ChildItem -LiteralPath $real -Filter 'nativo-*.dll' -ErrorAction SilentlyContinue | Copy-Item -Destination $datos
        }
        # Simulación siempre y "al cerrar: junto al reloj"
        $cfgP = Join-Path $datos 'config.json'
        $cfg = $null
        if (Test-Path -LiteralPath $cfgP) { try { $cfg = [IO.File]::ReadAllText($cfgP, [Text.Encoding]::UTF8) | ConvertFrom-Json } catch { $cfg = $null } }
        if (-not $cfg) { $cfg = [pscustomobject]@{} }
        $cfg | Add-Member -NotePropertyName Simulacion -NotePropertyValue $true -Force
        $cfg | Add-Member -NotePropertyName AlCerrar -NotePropertyValue 'bandeja' -Force
        if ($cfg.PSObject.Properties['Ventana'] -and $cfg.Ventana) { $cfg.Ventana | Add-Member -NotePropertyName Max -NotePropertyValue $false -Force }
        [IO.File]::WriteAllText($cfgP, ($cfg | ConvertTo-Json -Depth 6), [Text.UTF8Encoding]::new($true))

        # Copia parcheada del script
        $t = [IO.File]::ReadAllText($Script)
        $reemplazar = {
            param([string]$Viejo, [string]$Nuevo)
            $i = $t.IndexOf($Viejo, [StringComparison]::Ordinal)
            if ($i -lt 0 -or $t.IndexOf($Viejo, $i + 1, [StringComparison]::Ordinal) -ge 0) { throw ('ancla ausente o repetida: ' + $Viejo.Trim()) }
            Set-Variable -Name t -Value ($t.Substring(0, $i) + $Nuevo + $t.Substring($i + $Viejo.Length)) -Scope 1
        }
        $pd = (Join-Path $run 'pd').Replace("'", "''")
        & $reemplazar "`$Script:DirNuevo = Join-Path `$env:ProgramData 'ChauriTune'" "`$Script:DirNuevo = Join-Path '$pd' 'ChauriTune'"
        & $reemplazar "`$Script:DirAnterior = Join-Path `$env:ProgramData 'OptimizadorChauri'" "`$Script:DirAnterior = Join-Path '$pd' 'OptimizadorChauri'"
        & $reemplazar "`$Script:DirViejo        = Join-Path `$env:ProgramData 'PostFormateo'" "`$Script:DirViejo        = Join-Path '$pd' 'PostFormateo'"
        # El módulo pone $Autoprueba (para que la copia no guarde nada): el arranque de la autoprueba de verdad no corre
        & $reemplazar "    if (`$Autoprueba) {`r`n        try { Asegurar-Ajustes } catch { }`r`n        `$Script:Ctl.ChkSim.IsChecked = `$true`r`n" "    if (`$false) {`r`n        try { Asegurar-Ajustes } catch { }`r`n        `$Script:Ctl.ChkSim.IsChecked = `$true`r`n"
        # La prueba empieza cuando la ventana terminó de arrancar (línea del detalle del arranque, en español o en inglés)
        $iLog = $t.IndexOf('[INFO] Detalle del arranque (ms)', [StringComparison]::Ordinal)
        if ($iLog -lt 0) { $iLog = $t.IndexOf('[INFO] Startup detail (ms)', [StringComparison]::Ordinal) }
        if ($iLog -lt 0) { throw 'no se encontró la línea del detalle del arranque' }
        $iFin = $t.IndexOf("`r`n", $iLog)
        $t = $t.Substring(0, $iFin) + "`r`n            [void]`$Script:Ventana.Dispatcher.BeginInvoke([System.Windows.Threading.DispatcherPriority]::ApplicationIdle, [Action]{ Medir-Todo })" + $t.Substring($iFin)
        $modCopia = Join-Path $run ([IO.Path]::GetFileName($Modulo))
        [IO.File]::WriteAllText($modCopia, [IO.File]::ReadAllText($Modulo, [Text.Encoding]::UTF8), [Text.UTF8Encoding]::new($true))
        & $reemplazar "`r`n#region INICIO`r`n" ("`r`n#region INICIO`r`n`$Script:MedWa = [System.Windows.Rect]::new(-32000, -32000, 1920, 1032)`r`n. '" + $modCopia.Replace("'", "''") + "'`r`n")
        # Nombres propios de ventana única para esta corrida
        $suf = ('Suite{0}{1}' -f ($Etiqueta -replace '[^\w]', ''), $PID)
        $t = $t.Replace('Global\ChauriTuneMostrar', ('Global\ChauriTune{0}Mostrar' -f $suf)).Replace('Global\ChauriTuneVentana', ('Global\ChauriTune{0}Ventana' -f $suf))
        if ($t.Contains("Global\ChauriTuneVentana'") -or $t.Contains("Global\ChauriTuneMostrar'")) { throw 'quedó un nombre de ventana única sin cambiar' }
        # Sin pantalla de carga (la temprana, cuyo texto cambia con el idioma, y la de Mostrar-Splash)
        $iSp = $t.IndexOf("        if (`$JuntoAlReloj) { throw '", [StringComparison]::Ordinal)
        if ($iSp -lt 0) { throw 'no se encontró la pantalla de carga temprana' }
        $t = $t.Substring(0, $iSp) + "        if (`$true) { throw '" + $t.Substring($iSp + "        if (`$JuntoAlReloj) { throw '".Length)
        & $reemplazar "    if (-not `$JuntoAlReloj) { Mostrar-Splash }" "    if (`$false) { Mostrar-Splash }"
        # Ventana fuera de la pantalla, sin activarse ni botón en la barra de tareas
        & $reemplazar "        try { [GC]::Collect() } catch { }`r`n        `$Script:Ventana.Show()`r`n        Cerrar-Splash`r`n        [void]`$Script:Ventana.Activate()" "        try { [GC]::Collect() } catch { }`r`n        `$Script:Ventana.ShowActivated = `$false; `$Script:Ventana.ShowInTaskbar = `$false; `$Script:Ventana.WindowStartupLocation = [System.Windows.WindowStartupLocation]::Manual; `$Script:Ventana.WindowState = [System.Windows.WindowState]::Normal; `$Script:Ventana.Left = -32000; `$Script:Ventana.Top = -32000`r`n        `$Script:Ventana.Show()`r`n        Cerrar-Splash"
        & $reemplazar "    `$Script:FlyoutBandeja = `$w`r`n    `$w.Show()`r`n    [void]`$w.Activate()`r`n    [void]`$tb.Focus()" "    `$Script:FlyoutBandeja = `$w`r`n    `$w.ShowActivated = `$false; `$w.Topmost = `$false`r`n    `$w.Show()"
        # Panel rápido y ventanitas: "la pantalla" para ubicarlas es un rectángulo fuera de la vista
        $tk = $null; $er = $null
        $ast = [System.Management.Automation.Language.Parser]::ParseInput($t, [ref]$tk, [ref]$er)
        foreach ($par in @(@('Abrir-PanelBandeja', '[System.Windows.SystemParameters]::WorkArea', '$Script:MedWa'), @('Nueva-Ventanita', '[System.Windows.SystemParameters]::WorkArea', '$Script:MedWa'), @('Nueva-Ventanita', '$w.Topmost = $true', '$w.Topmost = $false'))) {
            $fn = @($ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $n.Name -eq $par[0] }, $true))
            if ($fn.Count -ne 1) { throw ('función {0}: {1} definiciones' -f $par[0], $fn.Count) }
            $a = $fn[0].Extent.StartOffset; $b = $fn[0].Extent.EndOffset
            $cuerpo = $t.Substring($a, $b - $a)
            if ($cuerpo.IndexOf($par[1], [StringComparison]::Ordinal) -lt 0) { throw ('no está {0} en {1}' -f $par[1], $par[0]) }
            $t = $t.Substring(0, $a) + $cuerpo.Replace($par[1], $par[2]) + $t.Substring($b)
            $ast = [System.Management.Automation.Language.Parser]::ParseInput($t, [ref]$tk, [ref]$er)
        }
        $copia = Join-Path $run 'ChauriTune.ps1'
        [IO.File]::WriteAllText($copia, $t, [Text.UTF8Encoding]::new($true))

        # Arranque de la copia (oculta), espera del resultado y cierre
        $env:MED_DIR = $run
        foreach ($k in $Entorno.Keys) { [Environment]::SetEnvironmentVariable($k, [string]$Entorno[$k]) }
        $ps = Join-Path $env:windir 'System32\WindowsPowerShell\v1.0\powershell.exe'
        $p = Start-Process -FilePath $ps -ArgumentList ('-NoProfile -ExecutionPolicy Bypass -STA -File "{0}" -Relanzado' -f $copia) -WindowStyle Hidden -PassThru
        $sw = [Diagnostics.Stopwatch]::StartNew()
        $bandera = Join-Path $run 'reposo.flag'
        while (-not (Test-Path -LiteralPath $bandera) -and -not $p.HasExited -and $sw.Elapsed.TotalSeconds -lt $LimiteSeg) { Start-Sleep -Milliseconds 500 }
        $res.Segundos = [math]::Round($sw.Elapsed.TotalSeconds)
        if (-not (Test-Path -LiteralPath $bandera)) { $res.Error = $(if ($p.HasExited) { 'la copia se cerró antes de terminar' } else { ('la copia no terminó en {0} s' -f $LimiteSeg) }) }
        Start-Sleep -Milliseconds 800
        $res.Resultado = Leer-Json (Join-Path $run 'resultado.json')
        $ef = Join-Path $run 'efectos.log'
        if (Test-Path -LiteralPath $ef) { $res.Efectos = @(Get-Content -LiteralPath $ef -Encoding UTF8) } else { $res.Efectos = @() }
    } catch {
        $res.Error = $_.Exception.Message
    } finally {
        if ($p -and -not $p.HasExited) { try { Stop-Process -Id $p.Id -Force -ErrorAction Stop } catch { } ; try { $p.WaitForExit(10000) | Out-Null } catch { } }
        foreach ($k in $Entorno.Keys) { [Environment]::SetEnvironmentVariable($k, $null) }
        Remove-Item Env:\MED_DIR -ErrorAction SilentlyContinue
        if (-not $Conservar) { try { Remove-Item -LiteralPath $run -Recurse -Force -ErrorAction Stop } catch { } }
    }
    return $res
}
