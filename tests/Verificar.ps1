# Verificaciones automáticas de Chauri Tune (no cambian nada en el sistema).
# Uso:  powershell -NoProfile -ExecutionPolicy Bypass -File tests\Verificar.ps1
param([string]$Script = (Join-Path $PSScriptRoot '..\ChauriTune.ps1'))
$ErrorActionPreference = 'Stop'
$Script = (Resolve-Path -LiteralPath $Script).Path
$raiz = Split-Path $Script
$fallas = New-Object System.Collections.ArrayList
function Falla([string]$m) { [void]$fallas.Add($m); Write-Host "  FALLA: $m" -ForegroundColor Red }
function Ok([string]$m) { Write-Host "  ok: $m" -ForegroundColor Green }

Write-Host '1. Codificación'
$b = [IO.File]::ReadAllBytes($Script)
if ($b.Length -ge 3 -and $b[0] -eq 0xEF -and $b[1] -eq 0xBB -and $b[2] -eq 0xBF) { Ok 'UTF-8 con BOM' } else { Falla 'ChauriTune.ps1 tiene que estar en UTF-8 con BOM (si no, PowerShell 5.1 rompe los acentos)' }
$txt = [Text.Encoding]::UTF8.GetString($b)
$lf = ([regex]::Matches($txt, '(?<!\r)\n')).Count
if ($lf -eq 0) { Ok 'fines de línea CRLF' } else { Falla "$lf líneas con LF solo (tienen que ser CRLF)" }
foreach ($bat in Get-ChildItem -LiteralPath $raiz -Filter *.bat) {
    $tb = [IO.File]::ReadAllText($bat.FullName)
    if (([regex]::Matches($tb, '(?<!\r)\n')).Count) { Falla "$($bat.Name) tiene fines de línea LF" } else { Ok "$($bat.Name) en CRLF" }
    $bb = [IO.File]::ReadAllBytes($bat.FullName)
    if ($bb.Length -ge 3 -and $bb[0] -eq 0xEF -and $bb[1] -eq 0xBB -and $bb[2] -eq 0xBF) { Falla "$($bat.Name) tiene BOM: cmd.exe no reconoce la primera línea (@echo off)" }
}

Write-Host '2. Sintaxis'
$tk = $null; $er = $null
$ast = [System.Management.Automation.Language.Parser]::ParseFile($Script, [ref]$tk, [ref]$er)
if ($er.Count) { foreach ($e in $er | Select-Object -First 10) { Falla ("línea {0}: {1}" -f $e.Extent.StartLineNumber, $e.Message) } } else { Ok 'sin errores de sintaxis' }
$definidas = @{}
foreach ($f in $ast.FindAll({ $args[0] -is [System.Management.Automation.Language.FunctionDefinitionAst] }, $true)) { $definidas[$f.Name] = $true }
$faltan = @{}
$verbos = @(Get-Verb | ForEach-Object { $_.Verb })
foreach ($c in $ast.FindAll({ $args[0] -is [System.Management.Automation.Language.CommandAst] }, $true)) {
    $n = $c.GetCommandName()
    if (-not $n -or $definidas.ContainsKey($n) -or $n -notmatch '^[A-Z][a-z]+-[A-Za-z]+$') { continue }
    if (Get-Command $n -ErrorAction SilentlyContinue) { continue }
    # Fuera de Windows faltan los cmdlets del sistema: ahí solo se revisan las funciones propias (verbos en castellano).
    if ($env:OS -ne 'Windows_NT' -and $verbos -contains ($n -split '-')[0]) { continue }
    $faltan[$n] = $c.Extent.StartLineNumber
}
foreach ($k in $faltan.Keys) { Falla ("se llama a ""{0}"" (línea {1}) pero no existe" -f $k, $faltan[$k]) }
if (-not $faltan.Count) { Ok 'todas las funciones llamadas existen' }
# Un param() que no es lo primero de la función se ejecuta como si fuera un comando y falla al usarla.
$paramMal = @($ast.FindAll({ $args[0] -is [System.Management.Automation.Language.CommandAst] -and $args[0].GetCommandName() -eq 'param' }, $true))
if ($paramMal.Count) { foreach ($c in $paramMal) { Falla ("param() no es lo primero de su función (línea {0})" -f $c.Extent.StartLineNumber) } } else { Ok 'los param() están al principio de cada función' }

Write-Host '2b. Sin descargas ni código bajado de internet'
# Chauri Tune no se conecta solo a ningún lado. Lo único permitido es la prueba de velocidad de Cloudflare,
# que corre solo cuando el usuario la pide (winget e Instalar usan el instalador de Windows, no este script).
$malos = @{}
$cmdProhibidos = 'Invoke-Expression', 'iex', 'Invoke-WebRequest', 'iwr', 'curl', 'wget', 'Invoke-RestMethod', 'irm', 'Start-BitsTransfer'
foreach ($c in $ast.FindAll({ $args[0] -is [System.Management.Automation.Language.CommandAst] }, $true)) {
    $n = $c.GetCommandName()
    if ($n -and $cmdProhibidos -contains $n) { $malos[('comando {0} (línea {1})' -f $n, $c.Extent.StartLineNumber)] = 1 }
}
foreach ($m in $ast.FindAll({ $args[0] -is [System.Management.Automation.Language.InvokeMemberExpressionAst] }, $true)) {
    $mn = [string]$m.Member.Extent.Text
    if ($mn -match '^(DownloadString|DownloadFile|DownloadData|DownloadFileAsync|DownloadStringAsync|OpenRead)$') { $malos[('{0} (línea {1})' -f $mn, $m.Extent.StartLineNumber)] = 1 }
}
foreach ($m in [regex]::Matches($txt, '(?i)Net\.WebClient|Net\.Http\.HttpClient')) { $malos[('uso de {0}' -f $m.Value)] = 1 }
# TcpClient solo para medir el ping de "Red para jugar" (abre y cierra la conexión, no transfiere datos).
$iniPing = $txt.IndexOf('function Medir-Uno'); $finPing = $(if ($iniPing -ge 0) { $txt.IndexOf("`nfunction ", $iniPing + 10) } else { -1 })
foreach ($m in [regex]::Matches($txt, '(?i)Net\.Sockets\.TcpClient')) { if ($m.Index -lt $iniPing -or ($finPing -ge 0 -and $m.Index -gt $finPing)) { $malos['uso de TcpClient fuera de la medición de ping'] = 1 } }
foreach ($m in [regex]::Matches($txt, '(?i)WebRequest\]::Create\(([^)]*)\)')) {
    if ($m.Groups[1].Value -notmatch "^'https://speed\.cloudflare\.com/") { $malos[('conexión no permitida: {0}' -f $m.Groups[1].Value)] = 1 }
}
if ($malos.Count) { foreach ($k in $malos.Keys) { Falla "el script se conectaría o ejecutaría código de internet: $k" } } else { Ok 'no descarga ni ejecuta nada de internet (solo la prueba de velocidad que pide el usuario)' }

Write-Host '2c. Compatibilidad con Windows PowerShell 5.1'
# En 5.1, ConvertFrom-Json entrega una lista como un solo objeto: @(... | ConvertFrom-Json) queda con un elemento.
$mal51 = @([regex]::Matches($txt, '@\(\s*Get-Content[^\r\n)]*\|\s*ConvertFrom-Json\s*\)'))
if ($mal51.Count) { Falla ('@(... | ConvertFrom-Json) no anda en Windows PowerShell 5.1 ({0} casos)' -f $mal51.Count) } else { Ok 'las listas leídas de JSON funcionan igual en PowerShell 5.1' }

Write-Host '3. Interfaz (XAML)'
$xaml = [regex]::Match($txt, '\$xaml = @''\r\n(.*?)\r\n''@', 'Singleline').Groups[1].Value
foreach ($v in 'estilosAvanzados', 'estilosSimples') {
    $e = [regex]::Match($txt, '\$' + $v + ' = @''\r\n(.*?)\r\n''@', 'Singleline').Groups[1].Value
    $x = $xaml.Replace('<!--ESTILOS-->', $e)
    try {
        [xml]$x | Out-Null
        if ($PSVersionTable.PSEdition -ne 'Core' -and $env:OS -eq 'Windows_NT') {
            Add-Type -AssemblyName PresentationFramework
            [void][Windows.Markup.XamlReader]::Parse($x)
            Ok "la ventana carga con $v"
        } else { Ok "XML válido con $v (la carga real solo se prueba en Windows PowerShell)" }
    } catch { Falla "la ventana no carga con ${v}: $($_.Exception.Message)" }
}

# Nombres repetidos (x:Name) fuera de las plantillas: la ventana no carga si hay dos iguales
$xd = [xml]$xaml
$nsx = New-Object System.Xml.XmlNamespaceManager($xd.NameTable)
$nsx.AddNamespace('x', 'http://schemas.microsoft.com/winfx/2006/xaml')
$nombresX = @($xd.SelectNodes('//*[@x:Name]', $nsx) | Where-Object { -not $_.SelectSingleNode('ancestor::*[local-name()="ControlTemplate" or local-name()="DataTemplate"]') } | ForEach-Object { $_.GetAttribute('Name', 'http://schemas.microsoft.com/winfx/2006/xaml') })
$repX = @($nombresX | Group-Object | Where-Object { $_.Count -gt 1 } | ForEach-Object { $_.Name })
if ($repX.Count) { Falla ('nombres repetidos en la ventana: ' + ($repX -join ', ')) } else { Ok ('{0} controles con nombre, sin repetidos' -f $nombresX.Count) }

# La lista grande de controles (empieza con BtnPunto, BtnMinimizar). Si no se encuentra, la revisión falla en vez de saltearse.
$iLista = $txt.IndexOf("foreach (`$n in 'BtnPunto', 'BtnMinimizar'", [System.StringComparison]::Ordinal)
if ($iLista -lt 0) { Falla 'no se encontró la lista de controles que busca el código' }
if ($iLista -ge 0) {
    $fLista = $txt.IndexOf(') {', $iLista, [System.StringComparison]::Ordinal)
    $faltanX = @([regex]::Matches($txt.Substring($iLista, $fLista - $iLista), "'([A-Za-z0-9]+)'") | ForEach-Object { $_.Groups[1].Value } | Where-Object { $nombresX -notcontains $_ })
    if ($faltanX.Count) { Falla ('el código busca controles que no están en la ventana: ' + ($faltanX -join ', ')) } else { Ok 'todos los controles que busca el código existen' }
}

Write-Host '4. Catálogo de ajustes'
$l = $txt -split "`r`n"
$ini = [array]::FindIndex($l, [Predicate[string]]{ $args[0] -like 'function AccReg*' })
$fin = [array]::FindIndex($l, [Predicate[string]]{ $args[0] -like 'function Recom-Ajuste*' })
foreach ($f in $ast.FindAll({ $args[0] -is [System.Management.Automation.Language.FunctionDefinitionAst] }, $true)) {
    if ($f.Name -in 'Coincide-Hw', 'Cpu-Estaciona', 'Recom-Ajuste', 'Perfil-Incluye', 'Seleccion-Asistente', 'Resolver-Excluyentes', 'Es-S0') { . ([scriptblock]::Create($f.Extent.Text)) }
}
$Script:S0 = $false   # sin espera moderna (Modern Standby); más abajo se prueba con ella
foreach ($v in 'SystemRoot', 'LOCALAPPDATA', 'APPDATA', 'ProgramFiles', 'ProgramFiles(x86)', 'ProgramData', 'windir', 'USERPROFILE') { if (-not [Environment]::GetEnvironmentVariable($v)) { [Environment]::SetEnvironmentVariable($v, [IO.Path]::GetTempPath()) } }
try { . ([scriptblock]::Create(($l[$ini..($fin - 1)] -join "`n"))) } catch { Falla "no se pudo cargar el catálogo: $($_.Exception.Message) $($_.InvocationInfo.PositionMessage)" }
$ids = @($Script:Ajustes | ForEach-Object { $_.Id })
Ok ("{0} ajustes" -f $ids.Count)
$dup = @($ids | Group-Object | Where-Object { $_.Count -gt 1 } | ForEach-Object { $_.Name })
if ($dup.Count) { Falla ('Ids repetidos: ' + ($dup -join ', ')) } else { Ok 'sin Ids repetidos' }
foreach ($a in $Script:Ajustes) {
    if (-not $a.Nombre -or -not $a.Desc -or -not $a.Grupo) { Falla "$($a.Id) no tiene nombre, descripción o grupo" }
    if (-not $Script:Recom.ContainsKey($a.Id)) { Falla "$($a.Id) no tiene recomendación" }
    if (-not @($a.Acciones).Count) { Falla "$($a.Id) no tiene acciones" }
}
foreach ($gx in $Script:Excluyentes) { foreach ($i in $gx.Ids) { if ($ids -notcontains $i) { Falla "excluyente ""$($gx.N)"" menciona $i, que no existe" } } }
# Windows 10: se ocultan los ajustes que son solo de Windows 11 y aparecen los que son solo de Windows 10.
$todos = @($Script:Ajustes)
$Script:Build = 19045; $Script:EsWin10 = $true
try { . ([scriptblock]::Create(($l[$ini..($fin - 1)] -join "`n"))) } catch { Falla "no se pudo cargar el catálogo en Windows 10: $($_.Exception.Message)" }
$w10 = @($Script:Ajustes | ForEach-Object { $_.Id })
foreach ($i in 'ui-menu', 'ui-widgets', 'sis-snap', 'priv-ia-apps', 'rend-timer', 'rend-timer-fijo') { if ($w10 -contains $i) { Falla "en Windows 10 no debería aparecer $i" } }
foreach ($i in 'priv-telemetria', 'rend-svchost', 'in-mouse', 'svc-xbox', 'ui-noticias') { if ($w10 -notcontains $i) { Falla "en Windows 10 falta $i" } }
if ($ids -contains 'ui-noticias') { Falla 'en Windows 11 no debería aparecer ui-noticias (Noticias e intereses es solo de Windows 10)' }
foreach ($a in $Script:Ajustes) { if (-not $Script:Recom.ContainsKey($a.Id)) { Falla "$($a.Id) no tiene recomendación (Windows 10)" } }
foreach ($gx in $Script:Excluyentes) { foreach ($i in $gx.Ids) { if ($w10 -notcontains $i) { Falla "en Windows 10 el excluyente $($gx.N) menciona $i, que no aparece" } } }
$idsTodos = @(@($ids) + @($w10) | Select-Object -Unique)
foreach ($k in $Script:Recom.Keys) { if ($idsTodos -notcontains $k) { Falla "la recomendación $k no corresponde a ningún ajuste" } }
$soloW10 = @($w10 | Where-Object { $ids -notcontains $_ }).Count
Ok ('Windows 10: {0} ajustes (se ocultan {1} solo de Windows 11 y se suman {2} solo de Windows 10)' -f $w10.Count, ($todos.Count - ($w10.Count - $soloW10)), $soloW10)
# Windows 10 1809 / LTSC 2019: además se ocultan HAGS y el almacenamiento reservado (llegaron después).
$Script:Build = 17763; $Script:EsWin10 = $true
try { . ([scriptblock]::Create(($l[$ini..($fin - 1)] -join "`n"))) } catch { Falla "no se pudo cargar el catálogo en Windows 10 1809: $($_.Exception.Message)" }
$w1809 = @($Script:Ajustes | ForEach-Object { $_.Id })
foreach ($i in 'gpu-hags', 'mant-reservado') { if ($w1809 -contains $i) { Falla "en Windows 10 1809 no debería aparecer $i" } }
foreach ($gx in $Script:Excluyentes) { foreach ($i in $gx.Ids) { if ($w1809 -notcontains $i) { Falla "en Windows 10 1809 el excluyente $($gx.N) menciona $i, que no aparece" } } }
Ok ('Windows 10 1809 / LTSC 2019: {0} ajustes' -f $w1809.Count)
$Script:Build = 26100; $Script:EsWin10 = $false
try { . ([scriptblock]::Create(($l[$ini..($fin - 1)] -join "`n"))) } catch { }

Write-Host '5. Asistente y perfiles (con varios equipos de ejemplo)'
$equipos = @(
    @{ N = 'escritorio Intel + NVIDIA'; Hw = @{ Gpus = @('nvidia'); CpuVendor = 'intel'; Almacenamiento = 'nvme'; EsPortatil = $false; CpuX3DDual = $false; EnDominio = $false; Disp = @{ Bluetooth = @(); Biometric = @(); Sensor = @() } } },
    @{ N = 'notebook AMD con HDD en dominio'; Hw = @{ Gpus = @('amd'); CpuVendor = 'amd'; Almacenamiento = 'hdd'; EsPortatil = $true; CpuX3DDual = $false; EnDominio = $true; Disp = @{ Bluetooth = @('x') } } },
    @{ N = 'notebook con OpenVPN'; Hw = @{ Gpus = @('intel'); CpuVendor = 'intel'; Almacenamiento = 'ssd'; EsPortatil = $true; CpuX3DDual = $false; EnDominio = $false; Vpn = @('TAP-Windows Adapter V9'); Disp = @{} }; SinRed = $true },
    @{ N = 'Ryzen X3D de dos CCD'; Hw = @{ Gpus = @('nvidia'); CpuVendor = 'amd'; Almacenamiento = 'ssd'; EsPortatil = $false; CpuX3DDual = $true; EnDominio = $false; Disp = @{} }; Estaciona = $true },
    @{ N = 'Ryzen X3D de un CCD con disco mecánico'; Hw = @{ Gpus = @('nvidia'); CpuVendor = 'amd'; Almacenamiento = 'nvme'; HayNvme = $true; HayHdd = $true; GpuDedicada = $true; EsPortatil = $false; CpuX3D = $true; CpuX3DDual = $false; EnDominio = $false; Disp = @{} }; Estaciona = $true },
    @{ N = 'escritorio Intel con núcleos P y E'; Hw = @{ Gpus = @('nvidia'); CpuVendor = 'intel'; Almacenamiento = 'nvme'; HayNvme = $true; GpuDedicada = $true; EsPortatil = $false; CpuHibrido = $true; CpuX3DDual = $false; EnDominio = $false; Disp = @{} }; Estaciona = $true },
    @{ N = 'notebook Intel con espera moderna (Modern Standby)'; Hw = @{ Gpus = @('intel'); CpuVendor = 'intel'; Almacenamiento = 'nvme'; EsPortatil = $true; CpuX3DDual = $false; EnDominio = $false; Disp = @{} }; S0 = $true }
)
foreach ($eq in $equipos) {
    $Script:Hw = $eq.Hw
    $Script:S0 = [bool]$eq.S0
    foreach ($u in 'gaming', 'trabajo', 'produccion', 'todo') {
        foreach ($resp in 'no', 'si') {
            $r = @{ uso = $u }; foreach ($k in 'bt', 'imp', 'xbox', 'clips', 'copilot', 'compartida', 'remoto', 'vpn', 'discord', 'framegen', 'drivers', 'ubicacion', 'buscar', 'notif', 'dev', 'espacio', 'dual') { $r[$k] = $resp }
            $r['apps'] = $(if ($resp -eq 'si') { 'onedrive,teams,outlook,mstodo,phone,office' } else { '' })
            $r['nav'] = $(if ($resp -eq 'si') { 'chrome,brave,edge' } else { '' })
            $m = Seleccion-Asistente $r
            foreach ($gx in $Script:Excluyentes) { if (@($gx.Ids | Where-Object { $m.ContainsKey($_) }).Count -gt 1) { Falla "$($eq.N), $u/${resp}: marca dos opciones excluyentes ($($gx.N))" } }
            foreach ($a in $Script:Ajustes) {
                if (-not $m.ContainsKey($a.Id)) { continue }
                if ($a.Avanzado) { Falla "$($eq.N), $u/${resp}: marca el avanzado $($a.Id)" }
                if ($a.Hw -and -not (Coincide-Hw $a.Hw)) { Falla "$($eq.N), $u/${resp}: marca $($a.Id), que no es para este hardware" }
            }
        }
    }
    if ($eq.S0) {
        # Con espera moderna Windows solo garantiza Equilibrado: ningún plan propio se recomienda ni entra en un perfil,
        # y se recomienda el Modo de energía de Windows.
        foreach ($a in @($Script:Ajustes | Where-Object { $Script:IdsPlanesPropios -contains $_.Id })) {
            if (@('no', 'na') -notcontains (Recom-Ajuste $a).N) { Falla "$($eq.N): $($a.Id) debería figurar como no recomendado" }
            foreach ($p in 'basico', 'gaming', 'produccion', 'trabajo') { if (Perfil-Incluye $a $p) { Falla "$($eq.N): el perfil $p incluye $($a.Id)" } }
        }
        $mo = $Script:Ajustes | Where-Object { $_.Id -eq 'cpu-modo-energia' }
        if ($mo -and (Recom-Ajuste $mo).N -ne 'si') { Falla "$($eq.N): cpu-modo-energia debería figurar como recomendado" }
    }
    if ($eq.Estaciona) {
        # Windows elige a qué núcleos manda el juego: nada que los despierte a todos se recomienda ni entra en un perfil
        foreach ($i in 'rend-energia', 'cpu-nucleos', 'cpu-minimo') {
            $aj = $Script:Ajustes | Where-Object { $_.Id -eq $i }
            if ($i -ne 'cpu-minimo' -and (Recom-Ajuste $aj).N -ne 'no') { Falla "$($eq.N): $i debería figurar como no recomendado" }
            foreach ($p in 'basico', 'gaming', 'produccion', 'trabajo') { if (Perfil-Incluye $aj $p) { Falla "$($eq.N): el perfil $p incluye $i" } }
        }
    }
    # Apagar discos por inactividad solo tiene sentido si alguno gira
    $aj = $Script:Ajustes | Where-Object { $_.Id -eq 'disco-nunca' }; $gira = ($eq.Hw.HayHdd -or $eq.Hw.Almacenamiento -eq 'hdd')
    if (-not $gira -and ((Recom-Ajuste $aj).N -ne 'na' -or @('gaming', 'produccion' | Where-Object { Perfil-Incluye $aj $_ }).Count)) { Falla "$($eq.N): disco-nunca no corresponde sin un disco mecánico" }
    if ($eq.SinRed) {
        foreach ($i in 'red-dns-cloudflare', 'red-dns-google', 'red-doh', 'seg-llmnr') { $aj = $Script:Ajustes | Where-Object { $_.Id -eq $i }; if ((Recom-Ajuste $aj).N -ne 'no') { Falla "$($eq.N): $i debería figurar como no recomendado" } }
    }
    foreach ($p in 'basico', 'gaming', 'produccion', 'trabajo') {
        $sel = @($Script:Ajustes | Where-Object { Perfil-Incluye $_ $p })
        if (@($sel | Where-Object { $_.Avanzado }).Count) { Falla "$($eq.N): el perfil $p incluye avanzados" }
        # Al marcar el perfil no pueden quedar dos opciones que se excluyen entre sí
        $Script:CbAjustes = @{}
        foreach ($a in $Script:Ajustes) { $Script:CbAjustes[$a.Id] = [pscustomobject]@{ IsChecked = [bool]($sel -contains $a) } }
        Resolver-Excluyentes $p
        foreach ($gx in $Script:Excluyentes) { if (@($gx.Ids | Where-Object { $Script:CbAjustes[$_].IsChecked }).Count -gt 1) { Falla "$($eq.N): el perfil $p deja marcadas dos opciones excluyentes ($($gx.N))" } }
    }
    Ok $eq.N
}

Write-Host '5b. Packs de programas (pestaña Instalar)'
$appIds = @([regex]::Matches($txt, "\(App '[^']*' '([^']+)'") | ForEach-Object { $_.Groups[1].Value })
$bloque = [regex]::Match($txt, '\$Script:Packs = @\{(.*?)\n\}', 'Singleline').Groups[1].Value
foreach ($m in [regex]::Matches($bloque, "(\w+)\s*=\s*@\(([^)]*)\)")) {
    foreach ($i in [regex]::Matches($m.Groups[2].Value, "'([^']+)'")) { if ($appIds -notcontains $i.Groups[1].Value) { Falla "el pack $($m.Groups[1].Value) incluye $($i.Groups[1].Value), que no está en la lista de programas" } }
}
Ok ('{0} programas y packs coherentes' -f $appIds.Count)

Write-Host '6. Huella publicada en el LEEME'
$leeme = Join-Path $raiz 'LEEME.md'
if (Test-Path $leeme) {
    $h = (Get-FileHash -LiteralPath $Script -Algorithm SHA256).Hash.ToLower()
    if ((Get-Content -LiteralPath $leeme -Raw -Encoding UTF8) -match $h) { Ok 'la huella SHA-256 del LEEME coincide' } else { Falla "el LEEME no tiene la huella actual ($h)" }
}

''
if ($fallas.Count) { Write-Host ("{0} problema(s)." -f $fallas.Count) -ForegroundColor Red; exit 1 }
Write-Host 'Todo en orden.' -ForegroundColor Green
exit 0
