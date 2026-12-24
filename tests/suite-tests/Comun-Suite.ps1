# Funciones comunes de la batería de pruebas. Se cargan con:  . (Join-Path $PSScriptRoot 'Comun-Suite.ps1')
#
# Iniciar-CopiaAislada abre una COPIA de ChauriTune.ps1 (español o inglés) para probarla sin tocar nada de esta PC:
#  - siempre en modo simulación, con una carpeta de datos temporal (copia de solo lectura de C:\ProgramData\ChauriTune);
#  - con nombres propios de ventana única para cada corrida: nunca ve ni le pide nada al Chauri Tune real ni a otra copia;
#  - sin pantalla de carga y con la ventana fuera de la pantalla (-32000), sin activarse ni botón en la barra de tareas;
#  - con los comandos que cambian Windows (tareas, servicios, registro, red, planes de energía, formato de audio...) bloqueados por modulos\barrera.ps1;
#  - sin las funciones que ponen al día los accesos directos del Escritorio (corren al abrir, también en simulación);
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

# Registro FALSO en memoria, para probar aplicar y deshacer sin tocar nunca el de esta PC (Test-Reversion y Test-RedTeam)
function Cargar-RegistroFalso {
    if ('PruebaReg.Clave' -as [type]) { return }
    Add-Type -TypeDefinition @'
using System;
using System.Collections.Generic;
namespace PruebaReg {
    public class Nodo {
        public Dictionary<string, Nodo> Hijos = new Dictionary<string, Nodo>(StringComparer.OrdinalIgnoreCase);
        public Dictionary<string, object> Valores = new Dictionary<string, object>(StringComparer.OrdinalIgnoreCase);
        public Dictionary<string, string> Tipos = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);
    }
    // Imita lo que el script usa de Microsoft.Win32.RegistryKey, sobre un árbol en memoria.
    public class Clave {
        Nodo n; string nombre;
        public Clave(Nodo nodo, string nom) { n = nodo; nombre = nom; }
        public string Name { get { return nombre; } }
        public int ValueCount { get { return n.Valores.Count; } }
        public int SubKeyCount { get { return n.Hijos.Count; } }
        Nodo Buscar(string sub, bool crear) {
            Nodo x = n;
            if (string.IsNullOrEmpty(sub)) return x;
            foreach (string p in sub.Split('\\')) {
                Nodo h;
                if (!x.Hijos.TryGetValue(p, out h)) { if (!crear) return null; h = new Nodo(); x.Hijos[p] = h; }
                x = h;
            }
            return x;
        }
        public Clave OpenSubKey(string sub) { Nodo x = Buscar(sub, false); return x == null ? null : new Clave(x, nombre + "\\" + sub); }
        public Clave OpenSubKey(string sub, bool escribir) { return OpenSubKey(sub); }
        public Clave CreateSubKey(string sub) { return new Clave(Buscar(sub, true), nombre + "\\" + sub); }
        public void DeleteSubKey(string sub, bool tirar) {
            int i = sub.LastIndexOf('\\');
            Nodo padre = i < 0 ? n : Buscar(sub.Substring(0, i), false);
            string hoja = i < 0 ? sub : sub.Substring(i + 1);
            Nodo h;
            if (padre == null || !padre.Hijos.TryGetValue(hoja, out h)) { if (tirar) throw new ArgumentException("no existe"); return; }
            if (h.Hijos.Count > 0) throw new InvalidOperationException("tiene subclaves");
            padre.Hijos.Remove(hoja);
        }
        public string[] GetValueNames() { return new List<string>(n.Valores.Keys).ToArray(); }
        // Igual que el de verdad: un REG_EXPAND_SZ se lee con sus %variables% ya cambiadas, salvo que se pida lo contrario
        public object GetValue(string v) { return GetValue(v, null, "None"); }
        public object GetValue(string v, object def) { return GetValue(v, def, "None"); }
        public object GetValue(string v, object def, object opciones) {
            object o;
            if (!n.Valores.TryGetValue(v, out o)) return def;
            if (n.Tipos[v] == "ExpandString" && Convert.ToString(opciones) != "DoNotExpandEnvironmentNames") return Environment.ExpandEnvironmentVariables(Convert.ToString(o));
            return o;
        }
        public object GetValueKind(string v) { return (Microsoft.Win32.RegistryValueKind)Enum.Parse(typeof(Microsoft.Win32.RegistryValueKind), n.Tipos[v]); }
        // Se llama justo antes de cada cambio, con la clave y el valor: sirve para mirar qué hay en el disco en ese instante
        public static Action<string, string> AntesDeCambiar;
        public void SetValue(string v, object valor, object tipo) { if (AntesDeCambiar != null) AntesDeCambiar(nombre, v); n.Valores[v] = valor; n.Tipos[v] = tipo.ToString(); }
        public void DeleteValue(string v, bool tirar) { if (AntesDeCambiar != null) AntesDeCambiar(nombre, v); n.Valores.Remove(v); n.Tipos.Remove(v); }
        public void Close() { }
        // El árbol completo en texto (con el tipo de cada valor), para comparar antes y después
        public static void Volcar(Nodo x, string ruta, List<string> l) {
            foreach (KeyValuePair<string, object> v in x.Valores) {
                Array a = v.Value as Array; string s = Convert.ToString(v.Value);
                if (a != null) { s = ""; foreach (object o in a) s += o + ","; }
                l.Add(ruta + " | " + v.Key + " | " + x.Tipos[v.Key] + " | " + s);
            }
            if (x.Valores.Count == 0 && x.Hijos.Count == 0) l.Add(ruta + " (vacía)");
            foreach (KeyValuePair<string, Nodo> h in x.Hijos) Volcar(h.Value, ruta + "\\" + h.Key, l);
        }
    }
}
'@
}

function Escribir-Ok([string]$T) { Write-Host ('  ok: ' + $T) -ForegroundColor Green }
function Escribir-Falla([string]$T) { Write-Host ('  FALLA: ' + $T) -ForegroundColor Red; $Script:Fallas++ }
function Comprobar([bool]$Cond, [string]$T) { if ($Cond) { Escribir-Ok $T } else { Escribir-Falla $T } }

function Leer-Json([string]$Ruta) {
    if (-not (Test-Path -LiteralPath $Ruta)) { return $null }
    try { return ([IO.File]::ReadAllText($Ruta, [Text.Encoding]::UTF8) | ConvertFrom-Json) } catch { return $null }
}

function Foto-Tareas {
    # Las tareas de Chauri Tune que hay de verdad en esta PC, con su definición completa: las pruebas no pueden cambiarlas
    $f = @{}
    foreach ($t in @(Get-ScheduledTask -TaskPath '\OptimizadorChauri\' -ErrorAction SilentlyContinue)) { try { $f[[string]$t.TaskName] = [string](Export-ScheduledTask -TaskPath $t.TaskPath -TaskName $t.TaskName -ErrorAction Stop) } catch { } }
    return $f
}
function Foto-EnergiaAudio {
    # Los planes de energía de esta PC con todos sus valores, el modo de energía, y el formato de cada salida y entrada de audio: tampoco pueden cambiar
    $f = @{}
    try {
        foreach ($k in @(Get-ChildItem -LiteralPath 'HKLM:\SYSTEM\CurrentControlSet\Control\Power\User\PowerSchemes' -Recurse -ErrorAction Stop)) {
            $v = @(foreach ($n in 'ACSettingIndex', 'DCSettingIndex') { $k.GetValue($n, '-') }) -join '/'
            $f['plan ' + ($k.Name -replace '^.*\\PowerSchemes\\', '')] = $v + ' ' + [string]$k.GetValue('FriendlyName', '')
        }
        $p = Get-ItemProperty -LiteralPath 'HKLM:\SYSTEM\CurrentControlSet\Control\Power\User\PowerSchemes' -ErrorAction Stop
        foreach ($n in 'ActivePowerScheme', 'ActiveOverlayAcPowerScheme', 'ActiveOverlayDcPowerScheme') { $f['energía ' + $n] = [string]$p.$n }
    } catch { }
    foreach ($t in 'Render', 'Capture') {
        foreach ($k in @(Get-ChildItem -LiteralPath ('HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\MMDevices\Audio\' + $t) -ErrorAction SilentlyContinue)) {
            try { $q = $k.OpenSubKey('Properties'); foreach ($n in '{f19f064d-082c-4e27-bc73-6882a1bb8e4c},0', '{e4870e26-3cc5-4cd2-ba46-ca0a9a70ed04},0') { $f['audio {0} {1} {2}' -f $t, $k.PSChildName, $n] = (@($q.GetValue($n)) -join ',') }; $q.Close() } catch { }
        }
    }
    try { $f['audio UserDuckingPreference'] = [string](Get-ItemProperty -LiteralPath 'HKCU:\Software\Microsoft\Multimedia\Audio' -ErrorAction Stop).UserDuckingPreference } catch { }
    return $f
}

function Iniciar-CopiaAislada {
    param(
        [Parameter(Mandatory)] [string]$Script,
        [Parameter(Mandatory)] [string]$Modulo,
        [Parameter(Mandatory)] [string]$Etiqueta,
        [int]$LimiteSeg = 420,
        [hashtable]$Entorno = @{},
        [switch]$Conservar,
        # Ganchos opcionales, para simular fallas o medir:
        [scriptblock]$PrepararDatos,        # recibe la carpeta de datos temporal (dañar config.json, quitar un archivo...)
        [scriptblock]$ParcheTexto,          # recibe el texto de la copia y devuelve el texto cambiado
        [scriptblock]$AlArrancar,           # recibe el proceso apenas nace
        [scriptblock]$AlTerminar,           # recibe el proceso (todavía vivo) y la carpeta de la corrida, antes de cerrarlo
        [string]$Bandera = 'reposo.flag',   # archivo con el que el módulo avisa que terminó
        [switch]$SinEmpuje                  # para medir tiempos o consumo: la copia va sin las dos ayudas de más abajo
    )
    $ErrorActionPreference = 'Stop'
    $raiz = Join-Path $env:TEMP 'ChauriTune-suite'
    # Al final, la marca de Correr-Suite: así encuentra y cierra lo que haya quedado abierto
    $run = Join-Path $raiz ('{0}-{1:yyyyMMdd-HHmmss}-{2}{3}' -f $Etiqueta, (Get-Date), $PID, $env:CHAURI_SUITE)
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
        if ($PrepararDatos) { [void](& $PrepararDatos $datos) }

        # Copia parcheada del script
        $t = [IO.File]::ReadAllText($Script)
        $reemplazar = {
            param([string]$Viejo, [string]$Nuevo)
            $i = $t.IndexOf($Viejo, [StringComparison]::Ordinal)
            if ($i -lt 0 -or $t.IndexOf($Viejo, $i + 1, [StringComparison]::Ordinal) -ge 0) { throw ('ancla ausente o repetida: ' + $Viejo.Trim()) }
            Set-Variable -Name t -Value ($t.Substring(0, $i) + $Nuevo + $t.Substring($i + $Viejo.Length)) -Scope 1
        }
        $pd = (Join-Path $run 'pd').Replace("'", "''")
        # Antes que nada, la barrera: lo que cambia Windows no existe dentro de la copia
        $barrera = Join-Path $run 'barrera.ps1'
        [IO.File]::Copy((Join-Path $PSScriptRoot 'modulos\barrera.ps1'), $barrera, $true)
        & $reemplazar "`$Script:DirNuevo = Join-Path `$env:ProgramData 'ChauriTune'" (". '" + $barrera.Replace("'", "''") + "'`r`n`$Script:DirNuevo = Join-Path '$pd' 'ChauriTune'")
        & $reemplazar "`$Script:DirAnterior = Join-Path `$env:ProgramData 'OptimizadorChauri'" "`$Script:DirAnterior = Join-Path '$pd' 'OptimizadorChauri'"
        & $reemplazar "`$Script:DirViejo        = Join-Path `$env:ProgramData 'PostFormateo'" "`$Script:DirViejo        = Join-Path '$pd' 'PostFormateo'"
        # El módulo pone $Autoprueba (para que la copia no guarde nada): el arranque de la autoprueba de verdad no corre
        & $reemplazar "    if (`$Autoprueba) {`r`n        try { Asegurar-Ajustes } catch { }`r`n        `$Script:Ctl.ChkSim.IsChecked = `$true`r`n" "    if (`$false) {`r`n        try { Asegurar-Ajustes } catch { }`r`n        `$Script:Ctl.ChkSim.IsChecked = `$true`r`n"
        # La prueba empieza cuando la ventana terminó de arrancar (línea del detalle del arranque, en español o en inglés)
        $iLog = $t.IndexOf('[INFO] Detalle del arranque (ms)', [StringComparison]::Ordinal)
        if ($iLog -lt 0) { $iLog = $t.IndexOf('[INFO] Startup detail (ms)', [StringComparison]::Ordinal) }
        if ($iLog -lt 0) { throw 'no se encontró la línea del detalle del arranque' }
        $iFin = $t.IndexOf("`r`n    `$Script:PostShowListo = `$true", $iLog, [StringComparison]::Ordinal)
        if ($iFin -lt 0) { throw 'no se encontró el final del arranque' }
        $t = $t.Substring(0, $iFin) + "`r`n    [void]`$Script:Ventana.Dispatcher.BeginInvoke([System.Windows.Threading.DispatcherPriority]::ApplicationIdle, [Action]{ Medir-Todo })" + $t.Substring($iFin)
        $modCopia = Join-Path $run ([IO.Path]::GetFileName($Modulo))
        [IO.File]::WriteAllText($modCopia, [IO.File]::ReadAllText($Modulo, [Text.Encoding]::UTF8), [Text.UTF8Encoding]::new($true))
        # Si nadie está usando la PC, Windows 11 demora segundos los relojes de las ventanas que no se ven, y WPF los usa para sus
        # tareas de fondo: la copia quedaba esperando sin hacer nada. Un pedido mínimo cada 60 ms, desde otro hilo, la despierta.
        $empuje = $(if ($SinEmpuje) { '' } else { @'
$Script:MedEmpuje = [PowerShell]::Create()
[void]$Script:MedEmpuje.AddScript({ param($D, $A) $o = $null; while (-not $D.HasShutdownStarted) { if (-not $o -or [string]$o.Status -ne 'Pending') { $o = $D.BeginInvoke([System.Windows.Threading.DispatcherPriority]::Normal, $A) }; [Threading.Thread]::Sleep(60) } })
[void]$Script:MedEmpuje.AddArgument([System.Windows.Threading.Dispatcher]::CurrentDispatcher).AddArgument([Delegate]::CreateDelegate([Action], [System.Threading.Thread].GetMethod('MemoryBarrier')))
[void]$Script:MedEmpuje.BeginInvoke()
'@.Replace("`r`n", "`n").Replace("`n", "`r`n") + "`r`n" })
        $accesos = "foreach (`$n in 'Migrar-AccesoViejo', 'Migrar-Iconos', 'Poner-IconoAccesos', 'Poner-IdAcceso') { Set-Item -Path ('function:' + `$n) -Value {} }`r`n"
        # Sin la barrera en su lugar, la copia no llega a abrir la ventana
        $accesos = "foreach (`$n in 'Unregister-ScheduledTask', 'Stop-ScheduledTask', 'Set-Service', 'Set-ItemProperty', 'Stop-Process', 'powercfg', 'schtasks.exe', 'sc.exe', 'Escribir-FormatoAudio') { if ((Get-Command `$n).CommandType -ne 'Alias') { [IO.File]::WriteAllText((Join-Path `$env:MED_DIR 'error-inicio.txt'), 'falta la barrera de la copia'); exit 3 } }`r`n" + $accesos
        & $reemplazar "`r`n#region INICIO`r`n" ("`r`n#region INICIO`r`n" + $accesos + $empuje + "`$Script:MedWa = [System.Windows.Rect]::new(-32000, -32000, 1920, 1032)`r`n. '" + $modCopia.Replace("'", "''") + "'`r`n")
        # Nombres propios de ventana única para esta corrida
        $suf = ('Suite{0}{1}' -f ($Etiqueta -replace '[^\w]', ''), $PID)
        $t = $t.Replace('Global\ChauriTuneMostrar', ('Global\ChauriTune{0}Mostrar' -f $suf)).Replace('Global\ChauriTuneVentana', ('Global\ChauriTune{0}Ventana' -f $suf))
        if ($t.Contains("Global\ChauriTuneVentana'") -or $t.Contains("Global\ChauriTuneMostrar'")) { throw 'quedó un nombre de ventana única sin cambiar' }
        # Si la copia no llega a abrir, el error queda en un archivo: nunca un cartel en la pantalla
        $t = [regex]::Replace($t, '\[void\]\[System\.Windows\.MessageBox\]::Show\(\((''[^'']+'' \+ "`n`n" \+ \$\w+\.Exception\.Message)\), ''Chauri Tune'', ''OK'', ''Error''\)', '[IO.File]::WriteAllText((Join-Path $$env:MED_DIR ''error-inicio.txt''), ($1))')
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
        if ($ParcheTexto) { $t = [string](& $ParcheTexto $t); if (-not $t) { throw 'el parche dejó la copia vacía' } }
        $copia = Join-Path $run 'ChauriTune.ps1'
        [IO.File]::WriteAllText($copia, $t, [Text.UTF8Encoding]::new($true))

        # Arranque de la copia (oculta), espera del resultado y cierre
        $env:MED_DIR = $run
        foreach ($k in $Entorno.Keys) { [Environment]::SetEnvironmentVariable($k, [string]$Entorno[$k]) }
        $ps = Join-Path $env:windir 'System32\WindowsPowerShell\v1.0\powershell.exe'
        $p = Start-Process -FilePath $ps -ArgumentList ('-NoProfile -ExecutionPolicy Bypass -STA -File "{0}" -Relanzado' -f $copia) -WindowStyle Hidden -PassThru
        $sw = [Diagnostics.Stopwatch]::StartNew()
        # Windows 11 también frena (modo eficiencia) a los procesos cuya ventana no se ve
        if (-not $SinEmpuje) { try {
            if (-not ('Suite.Freno' -as [type])) { Add-Type -Namespace Suite -Name Freno -MemberDefinition '[System.Runtime.InteropServices.DllImport("kernel32.dll")] static extern bool SetProcessInformation(System.IntPtr p, int clase, uint[] d, int tam); public static bool Quitar(System.IntPtr p) { return SetProcessInformation(p, 4, new uint[] { 1, 5, 0 }, 12); }' }
            [void][Suite.Freno]::Quitar($p.Handle)
        } catch { } }
        if ($AlArrancar) { [void](& $AlArrancar $p) }
        $marca = Join-Path $run $Bandera
        $falla = Join-Path $run 'error-inicio.txt'
        while (-not (Test-Path -LiteralPath $marca) -and -not (Test-Path -LiteralPath $falla) -and -not $p.HasExited -and $sw.Elapsed.TotalSeconds -lt $LimiteSeg) { Start-Sleep -Milliseconds 500 }
        $res.Segundos = [math]::Round($sw.Elapsed.TotalSeconds)
        if (-not (Test-Path -LiteralPath $marca)) { $res.Error = $(if (Test-Path -LiteralPath $falla) { Start-Sleep -Milliseconds 200; 'la copia no abrió: ' + ([IO.File]::ReadAllText($falla) -replace '\s+', ' ') } elseif ($p.HasExited) { 'la copia se cerró antes de terminar' } else { ('la copia no terminó en {0} s' -f $LimiteSeg) }) }
        Start-Sleep -Milliseconds 800
        $res.Resultado = Leer-Json (Join-Path $run 'resultado.json')
        $ef = Join-Path $run 'efectos.log'
        if (Test-Path -LiteralPath $ef) { $res.Efectos = @(Get-Content -LiteralPath $ef -Encoding UTF8) } else { $res.Efectos = @() }
        if ($AlTerminar) { $res.Extra = & $AlTerminar $p $run }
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
