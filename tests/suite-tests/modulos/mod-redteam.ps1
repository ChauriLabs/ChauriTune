# Módulo de Test-RedTeam.ps1. Se carga DENTRO de una copia en simulación (la abre Iniciar-CopiaAislada) y no cambia nada.
# RT_MODO = 'recortado': un Windows sin WMI, sin red, sin Tienda, sin Defender, sin winget y con el Programador de tareas detenido.
#           'normal':    esta PC tal cual: lecturas rápidas contra las de siempre, íconos y objetos GDI/User.
$Script:MedDir = $env:MED_DIR
$env:TMP = $env:MED_DIR; $env:TEMP = $env:MED_DIR   # archivos temporales propios de esta copia
$Script:MedRes = [ordered]@{}
$Autoprueba = $true
$Script:Simulacion = $true
# Lo que cambiaría Windows ya está bloqueado y se anota con Med-Bloqueado: barrera.ps1, que Comun-Suite.ps1 pone al principio de la copia

function Migrar-Tareas55 { Med-Bloqueado 'Migrar-Tareas55' }
function Corregir-RutasViejas { Med-Bloqueado 'Corregir-RutasViejas' }
function Copiar-ScriptSeguro { Med-Bloqueado 'Copiar-ScriptSeguro'; return (Join-Path $Script:Dir 'Optimizador.ps1') }
function Guardar-Config { }
# Los carteles no se muestran (bloquearían la prueba) y no se abre ningún programa: se anotan
$Script:MedAvisos = [System.Collections.ArrayList]::new()
function Aviso { param([string]$Mensaje, [string]$Icono = 'Information') [void]$Script:MedAvisos.Add($Mensaje) }
function Confirmar { param([string]$Mensaje, [string]$Titulo = 'Chauri Tune', [string]$Si = 'Sí', [string]$No = 'No') [void]$Script:MedAvisos.Add('CONFIRMAR: ' + $Mensaje); return $false }
function Start-Process { Med-Bloqueado ('Start-Process ' + ($args -join ' ')) }
function Med-Guardar { try { [IO.File]::WriteAllText((Join-Path $Script:MedDir 'resultado.json'), ($Script:MedRes | ConvertTo-Json -Depth 6), [Text.UTF8Encoding]::new($true)) } catch { } }
function Med-Esperar { param([string]$P = 'Input') [System.Windows.Threading.Dispatcher]::CurrentDispatcher.Invoke([Action]{ }, [System.Windows.Threading.DispatcherPriority]$P) }
function Med-Falta { return [bool]($Script:Ocupado -or ((Test-Path variable:Script:Pedidos) -and $Script:Pedidos.Count -gt 0)) }
function Med-EsperarLibre {
    param([int]$Seg = 40)
    $lim = (Get-Date).AddSeconds($Seg)
    do { Med-Esperar 'ContextIdle'; if (Med-Falta) { Start-Sleep -Milliseconds 10; if ((Test-Path variable:Script:Pedidos) -and $Script:Pedidos.Count -gt 0) { try { Atender-Pedidos } catch { } } } } while ((Med-Falta) -and (Get-Date) -lt $lim)
    Med-Esperar 'ContextIdle'
}

if ($env:RT_MODO -eq 'recortado') {
    $falla = { throw ('{0}: no existe o su servicio está detenido' -f $MyInvocation.MyCommand.Name) }
    foreach ($n in $Script:RtFaltan) { Set-Item -Path ('function:script:' + $n) -Value $falla }
    # El Programador de tareas y Windows Update por COM: detenidos. El resto de New-Object sigue igual.
    function New-Object {
        param([Parameter(Position = 0)][string]$TypeName, [Parameter(Position = 1)][object[]]$ArgumentList, [string]$ComObject, [switch]$Strict, [System.Collections.IDictionary]$Property)
        if ($ComObject -like 'Schedule.*' -or $ComObject -like 'Microsoft.Update.*') { throw ('{0}: el servicio está detenido' -f $ComObject) }
        $o = Microsoft.PowerShell.Utility\New-Object @PSBoundParameters
        return , $o   # con la coma: una lista vacía no se convierte en $null
    }
    function Buscar-Winget { return $null }
}

function Med-Textos {
    # Los textos que se ven de un control y de todo lo que tiene adentro
    param($E, $L)
    if ($E -is [System.Windows.Controls.TextBlock]) { if ($E.IsVisible -and $E.Text) { [void]$L.Add([string]$E.Text) } }
    $n = 0; try { $n = [System.Windows.Media.VisualTreeHelper]::GetChildrenCount($E) } catch { }
    for ($i = 0; $i -lt $n; $i++) { Med-Textos ([System.Windows.Media.VisualTreeHelper]::GetChild($E, $i)) $L }
}
function Med-Errores { return @(Get-Content -LiteralPath $Script:RutaLog -Encoding UTF8 -ErrorAction SilentlyContinue | Where-Object { $_ -match '\[ERROR\]' } | ForEach-Object { [string]::new($_.ToCharArray()) }) }

function Medir-Todo {
    try {
        $lim = (Get-Date).AddSeconds(60)
        while ((((Test-Path variable:Script:AjustesListos) -and -not $Script:AjustesListos) -or ((Test-Path variable:Script:PostShowListo) -and -not $Script:PostShowListo)) -and (Get-Date) -lt $lim) { Med-Esperar 'ApplicationIdle'; Start-Sleep -Milliseconds 10 }
        $Script:MedRes['arranque completo'] = [bool]($Script:AjustesListos -and $Script:PostShowListo)
        if ($Script:Modo -eq 'simple') { try { Aplicar-Modo 'avanzado'; Med-EsperarLibre } catch { } }
        & ('Rt-' + $env:RT_MODO)
    } catch { $Script:MedRes['ERROR'] = ('{0} (línea {1})' -f $_.Exception.Message, $_.InvocationInfo.ScriptLineNumber) }
    Med-Guardar
    try { Set-Content -LiteralPath (Join-Path $Script:MedDir 'reposo.flag') -Value '1' } catch { }
}

# ---------------------------------------------------------------------------------------------------- Windows recortado
function Rt-Recortado {
    $r = $Script:MedRes; $c = $Script:Ctl
    $r['errores al abrir'] = @(Med-Errores)
    $r['equipo'] = @($Script:Hw.Info | ForEach-Object { '{0}: {1}' -f $_.E, $_.V })
    $r['hw'] = [ordered]@{ RamGB = $Script:Hw.RamGB; Cpu = [string]$Script:Hw.CpuNombre; Marca = [string]$Script:Hw.CpuVendor; Gpus = @($Script:Hw.Gpus); Portatil = [bool]$Script:Hw.EsPortatil }
    $r['ajustes'] = @($Script:Ajustes).Count
    # Las 16 pestañas, como las recorre una persona
    $l = [ordered]@{}; $sin = [System.Collections.ArrayList]::new()
    foreach ($ti in @($c.Tabs.Items)) {
        $sw = [Diagnostics.Stopwatch]::StartNew()
        $ti.IsSelected = $true; Med-EsperarLibre 30
        $tx = [System.Collections.ArrayList]::new(); Med-Textos $ti.Content $tx
        $l[[string]$ti.Tag] = '{0} textos en {1} ms' -f $tx.Count, $sw.ElapsedMilliseconds
        if ($tx.Count -lt 3 -or @($tx | Where-Object { $_ -match '^(Cargando|Buscando|Leyendo|Loading|Searching|Reading)\b.*(\.\.\.|…)$' }).Count) { [void]$sin.Add([string]$ti.Tag) }
    }
    $r['pestañas'] = $l; $r['sin terminar'] = @($sin)
    $r['errores al recorrer'] = @(Med-Errores)
    $r['autoprueba'] = @(Rt-Autoprueba)
    # Estabilidad, según Salud: del título de la sección en adelante (el texto cambia con el idioma, las marcas no)
    $sal = @(([string]$c.TxtSalud.Text) -split "`r`n"); $i = 0; while ($i -lt $sal.Count -and $sal[$i] -notmatch '^(ESTABILIDAD|STABILITY)') { $i++ }
    $r['salud: estabilidad'] = @($sal | Select-Object -Skip ($i + 1) | Select-Object -First 3 | ForEach-Object { [string]::new($_.ToCharArray()) })
    # Panel rápido y monitor chico
    foreach ($x in @(@('panel rápido', { $Script:PanelCerradoEn = [datetime]::MinValue; Abrir-PanelBandeja; Med-EsperarLibre; try { $Script:FlyoutBandeja.Close() } catch { } }), @('monitor chico', { Abrir-MiniMonitor; Med-EsperarLibre; Med-Esperar 'ContextIdle'; try { $Script:MiniMon.W.Close() } catch { } }))) {
        try { & $x[1]; $r[$x[0]] = 'bien' } catch { $r[$x[0]] = $_.Exception.Message }
    }
    $r['errores al final'] = @(Med-Errores)
}
# La autoprueba del programa, entera, con el informe en la carpeta de la prueba (no en el Escritorio)
$def = (Get-Command Ejecutar-Autoprueba).ScriptBlock.ToString()
if (-not $def.Contains("[Environment]::GetFolderPath('Desktop')")) { throw 'la autoprueba cambió: no se encontró el Escritorio' }
Set-Item -Path 'function:script:Ejecutar-Autoprueba' -Value ([scriptblock]::Create($def.Replace("[Environment]::GetFolderPath('Desktop')", '$env:MED_DIR')))
function Rt-Autoprueba {
    Ejecutar-Autoprueba
    $f = @(Get-ChildItem -LiteralPath $env:MED_DIR -Filter 'ChauriTune-autoprueba-*.txt')[0]
    return @(Get-Content -LiteralPath $f.FullName -Encoding UTF8 | ForEach-Object { [string]::new($_.ToCharArray()) })
}

# ---------------------------------------------------------------------------------------------------- objetos GDI y User
if ($env:RT_MODO -eq 'normal') {
    Add-Type -Namespace Rt -Name Obj -MemberDefinition '[System.Runtime.InteropServices.DllImport("user32.dll")] static extern int GetGuiResources(System.IntPtr p, int q); public static int[] Leer() { System.IntPtr yo = System.Diagnostics.Process.GetCurrentProcess().Handle; return new int[] { GetGuiResources(yo, 0), GetGuiResources(yo, 1) }; }'
}
if ($env:RT_MODO -eq 'normal') {
    # Cuántas veces por segundo se vuelve a dibujar la ventana: cada vuelta de dibujo entra en la cola con prioridad Render
    Add-Type -Namespace Rt -Name Dibujo -ReferencedAssemblies WindowsBase -MemberDefinition 'static int n; static System.Windows.Threading.DispatcherHookEventHandler h; public static void Empezar() { n = 0; if (h == null) h = delegate(object o, System.Windows.Threading.DispatcherHookEventArgs e) { if (e.Operation.Priority == System.Windows.Threading.DispatcherPriority.Render) System.Threading.Interlocked.Increment(ref n); }; System.Windows.Threading.Dispatcher.CurrentDispatcher.Hooks.OperationPosted += h; } public static int Terminar() { System.Windows.Threading.Dispatcher.CurrentDispatcher.Hooks.OperationPosted -= h; return n; }'
}
function Med-Cuadros { param([int]$Ms) Med-Bombear 400; [Rt.Dibujo]::Empezar(); Med-Bombear $Ms; return [Rt.Dibujo]::Terminar() }
function Med-Bombear {
    # Deja correr la ventana con su ritmo normal (los relojes también) durante ese tiempo
    param([int]$Ms)
    $rl = [Diagnostics.Stopwatch]::StartNew()
    while ($rl.ElapsedMilliseconds -lt $Ms) { Med-Esperar 'Background'; Start-Sleep -Milliseconds 5 }
}
function Rt-Normal {
    # Ciclos cortos: esconder la ventana, Panel rápido, monitor chico, volver a mostrarla, todas las pestañas y todos los temas
    $r = $Script:MedRes; $c = $Script:Ctl; $v = $Script:Ventana
    $temaIni = $Script:Tema; $l = [System.Collections.ArrayList]::new()
    $n = $(if ($env:RT_CICLOS) { [int]$env:RT_CICLOS } else { 5 })
    for ($i = 1; $i -le $n; $i++) {
        $v.Hide(); Med-Esperar 'ContextIdle'
        $Script:PanelCerradoEn = [datetime]::MinValue; Abrir-PanelBandeja; Med-EsperarLibre
        try { $Script:FlyoutBandeja.Close() } catch { }
        Abrir-MiniMonitor; Med-Bombear 300
        try { $Script:MiniMon.W.Close() } catch { }
        try { if ($Script:TimerCompactar) { $Script:TimerCompactar.Stop() } } catch { }
        $v.Show(); Med-Esperar 'ContextIdle'
        foreach ($ti in @($c.Tabs.Items)) { $c.Tabs.SelectedItem = $ti; Med-EsperarLibre }
        foreach ($t in @($Script:Temas.Keys | Sort-Object)) { Aplicar-Tema $t; Med-Esperar 'ContextIdle' }
        Aplicar-Tema $temaIni; Med-Esperar 'ContextIdle'
        [GC]::Collect(); [GC]::WaitForPendingFinalizers(); [GC]::Collect(); Med-Esperar 'ApplicationIdle'
        $o = [Rt.Obj]::Leer(); [void]$l.Add([ordered]@{ Ciclo = $i; Gdi = $o[0]; User = $o[1]; Memoria = [int]([GC]::GetTotalMemory($false) / 1MB) })
        $r['ciclos'] = @($l); Med-Guardar
    }
    # Quieta no se dibuja sola (gastaría procesador para siempre, también junto al reloj). La barra de "trabajando" sí, pero solo mientras se ve
    $p = $c.Progreso; $dib = [ordered]@{}
    $p.Visibility = 'Visible'; $dib['trabajando'] = Med-Cuadros 1500; $p.Visibility = 'Collapsed'
    $dib['abierta'] = Med-Cuadros 1500
    $v.Hide(); $dib['escondida'] = Med-Cuadros 1500; $v.Show(); Med-Esperar 'ContextIdle'
    $r['dibujo'] = $dib
    $r['errores al final'] = @(Med-Errores)
    $r['autoprueba'] = @(Rt-Autoprueba)
}
