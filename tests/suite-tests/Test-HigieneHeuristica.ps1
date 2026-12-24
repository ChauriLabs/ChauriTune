# Higiene del código publicado: que se pueda leer entero y que no tenga nada que un antivirus confunda con código escondido.
# Mira lo que de verdad recibe la gente: abre los dos .zip (español e inglés) y revisa el .ps1 y los tres .bat de cada uno.
#   1. Paquetes: solo los archivos que tienen que estar.
#   2. Formato: renglones de código de hasta 140 letras (más largo solo si lo que sobra es un texto entero para leer), sin
#      bloques de letras sin espacios, sin tablas densas de números y sin renglones con entropía de texto cifrado.
#   3. Patrones: ninguna mención a depuradores, máquinas virtuales, memoria cruda, texto codificado o código armado en el momento.
#      Lo que se conserva porque la persona lo ve o lo usa (por ejemplo, VirtualBox en el catálogo de programas) está en una
#      lista cerrada y contada: si aparece una mención más, la prueba falla hasta que alguien la revise.
#   4. Órdenes de PowerShell: ninguna junta "Bypass" con una ventana escondida, y los .bat son mínimos.
#   5. Esperas: ningún Start-Sleep ni Thread.Sleep de 5 segundos o más; las esperas por evento, de hasta 60.
#   6. Microsoft Defender: los .zip y sus carpetas ya descomprimidas, con MpCmdRun (solo mira: no borra ni cambia nada).
# Uso: powershell -NoProfile -ExecutionPolicy Bypass -File Test-HigieneHeuristica.ps1 [-Carpeta ruta\ChauriTune]
#        [-Ingles ruta\ChauriTune-en.ps1] [-Zip es.zip, en.zip] [-SinDefender]
# Sin -Zip arma los dos paquetes en una carpeta temporal, con los mismos archivos que idiomas\armar-versiones.py.
# Devuelve 0 si todo da bien y 1 si algo falla.
param([string]$Carpeta = '', [string]$Ingles = '', [string[]]$Zip = @(), [switch]$SinDefender)
$ErrorActionPreference = 'Stop'
$Script:Fallas = 0
. (Join-Path $PSScriptRoot 'Comun-Suite.ps1')
if (-not $Carpeta) { $Carpeta = Raiz-Proyecto }
$Carpeta = (Resolve-Path -LiteralPath $Carpeta).Path
Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
Write-Host ('Higiene del código: ' + $Carpeta)

# Medidas de un renglón. Van en C# porque son unos 40.000 por idioma.
Add-Type -TypeDefinition @'
using System;
public static class Renglon {
    // Entropía de Shannon, en bits por letra: el código y los textos dan entre 4 y 5,3; lo cifrado o comprimido, más de 5,6
    public static double Entropia(string s) {
        if (s.Length == 0) return 0;
        System.Collections.Generic.Dictionary<char, int> n = new System.Collections.Generic.Dictionary<char, int>();
        foreach (char c in s) { int v; n.TryGetValue(c, out v); n[c] = v + 1; }
        double e = 0;
        foreach (int v in n.Values) { double p = (double)v / s.Length; e -= p * Math.Log(p, 2); }
        return e;
    }
    // La tira más larga de letras, números y signos de Base64
    public static int Tira(string s) {
        int mejor = 0, va = 0;
        foreach (char c in s) {
            bool sigue = c < 128 && (char.IsLetterOrDigit(c) || c == '+' || c == '/' || c == '=');
            va = sigue ? va + 1 : 0;
            if (va > mejor) mejor = va;
        }
        return mejor;
    }
    // Qué parte del renglón son números y los signos que los separan
    public static double Numeros(string s) {
        int n = 0;
        foreach (char c in s) if (char.IsDigit(c) || c == ',' || c == '.' || c == ';') n++;
        return s.Length == 0 ? 0 : (double)n / s.Length;
    }
}
'@

# --- Los paquetes ---------------------------------------------------------------------------------------------------------
$lanzadores = 'Iniciar-ChauriTune.bat', 'Rescate-ChauriTune.bat', 'Autoprueba-ChauriTune.bat'
$tmp = Join-Path $env:TEMP ('ChauriTune-higiene-{0}{1}' -f $PID, $env:CHAURI_SUITE)
[void](New-Item -ItemType Directory -Force $tmp)

# Los .bat en inglés: los que están al lado o, si no, traducidos renglón por renglón con idiomas\en-lanzadores.json
function Lanzador-Ingles([string]$Nombre) {
    $hecho = Join-Path $Carpeta ('bat-en\' + $Nombre)
    if (Test-Path -LiteralPath $hecho) { return [IO.File]::ReadAllBytes($hecho) }
    $tabla = [IO.File]::ReadAllText((Join-Path $Carpeta 'idiomas\en-lanzadores.json'), [Text.Encoding]::UTF8) | ConvertFrom-Json
    $lineas = foreach ($l in ([IO.File]::ReadAllText((Join-Path $Carpeta $Nombre)) -split "`r?`n")) {
        $p = $(if ($l) { $tabla.PSObject.Properties[$l] })
        if ($p) { [string]$p.Value } else { $l }
    }
    return [Text.Encoding]::ASCII.GetBytes(($lineas -join "`r`n"))
}
function Armar-Paquete([string]$Destino, [string]$Guion, [bool]$EnIngles) {
    $z = [IO.Compression.ZipFile]::Open($Destino, [IO.Compression.ZipArchiveMode]::Create)
    try {
        $poner = {
            param([string]$Nombre, [byte[]]$Datos)
            $s = $z.CreateEntry($Nombre, [IO.Compression.CompressionLevel]::Optimal).Open()
            try { $s.Write($Datos, 0, $Datos.Length) } finally { $s.Dispose() }
        }
        & $poner 'ChauriTune.ps1' ([IO.File]::ReadAllBytes($Guion))
        foreach ($b in $lanzadores) {
            & $poner $b $(if ($EnIngles) { Lanzador-Ingles $b } else { [IO.File]::ReadAllBytes((Join-Path $Carpeta $b)) })
        }
        & $poner 'LICENSE.txt' ([IO.File]::ReadAllBytes((Join-Path $Carpeta 'LICENSE.txt')))
        if ($EnIngles) {
            & $poner 'README.md' ([IO.File]::ReadAllBytes((Join-Path $Carpeta 'idiomas\README.en.md')))
        } else {
            foreach ($d in 'LEEME.md', 'CAMBIOS.md') { & $poner $d ([IO.File]::ReadAllBytes((Join-Path $Carpeta $d))) }
        }
    } finally { $z.Dispose() }
}

# --- Qué se busca ---------------------------------------------------------------------------------------------------------
# E = etiqueta de VirusTotal, N = nombre, P = lo que no puede estar,
# Q = los renglones que se conservan a propósito: P = cómo se reconocen ('guías' = los textos para leer), Max = cuántos, Por = qué son
$programas = @{ P = "^\s*\(?App '"; Max = 2; Por = 'el catálogo de programas para instalar' }
$sugeridos = @{ P = "'Guru3D\.Afterburner', 'CPUID\.CPU-Z',$"; Max = 1; Por = 'los programas sugeridos' }
$caracteristicas = @{
    P = "Id = '(Microsoft-Hyper-V-All|Containers-DisposableClientVM|VirtualMachinePlatform)'"; Max = 3
    Por = 'las características de Windows que se activan desde Configuración'
}
$iconos = @{ P = "hyper-v\|sandbox\|virtual|'(Microsoft-Hyper-V-All|VirtualMachinePlatform)' = 0x"; Max = 3; Por = 'los íconos de esas características' }
$guias = @{ P = 'guías'; Max = 6; Por = 'las guías para leer' }
$aviso = @{ P = "N = 'AVISO'; T = '"; Max = 1; Por = 'el aviso de que está apagada en la BIOS' }
$integridad = @{
    P = "Control\\DeviceGuard\\Scenarios\\HypervisorEnforcedCodeIntegrity|^\s+Desc = '(Desactiva la Seguridad basada|Disables Virtualization-based)"; Max = 3
    Por = 'el ajuste de Integridad de memoria'
}
$estructuras = @{
    P = 'Marshal\.PtrToStructure\(\w+, typeof\((WAVEFORMATEX|WAVEFORMATEXTENSIBLE|Guid)\)\)'; Max = 3
    Por = 'leer, con su tipo, una estructura que devuelve Windows'
}
$rasgos = @(
    @{ E = 'detect-debug-environment'; N = 'depuradores'
       P = 'debugger|IsDebugg|DebugBreak|OutputDebugString|NtQueryInformationProcess|NtSetInformationThread' },
    @{ E = 'detect-debug-environment'; N = 'programas de análisis'
       P = '\b(wireshark|procmon|procexp|x64dbg|x32dbg|ollydbg|windbg|fiddler|dnspy|pestudio|regshot|sbiedll|cuckoo)' },
    @{ E = 'detect-debug-environment'; N = 'máquinas virtuales'
       P = 'vmware|virtual ?box|\bvbox|qemu|\bxen\b|parallels|bochs|\bkvm\b|hyper-?v\b|hypervisor|sandbox|virtual ?machine|m[áa]quinas? virtual'
       Q = @($programas, $caracteristicas, $iconos, $guias, $aviso, $integridad) },
    @{ E = 'detect-debug-environment'; N = 'claves del registro y datos crudos con los que se reconoce una máquina virtual'
       P = 'HARDWARE\\+(DEVICEMAP|ACPI)|DESCRIPTION\\+System\\+BIOS|SystemBiosVersion|VideoBiosVersion|\bcpuid\b|rdtsc|Win32_PortConnector'
       Q = @($programas, $sugeridos) },
    @{ E = 'obfuscated'; N = 'texto en Base64'; P = 'Base64' },
    @{ E = 'obfuscated'; N = 'texto que se corre como código'
       P = 'Invoke-Expression|\biex\b|scriptblock\]::Create|NewScriptBlock|InvokeScript|EncodedCommand|-enc\b' },
    @{ E = 'obfuscated'; N = 'letras armadas por su número'; P = '\[char\]\s*\(?\s*(0x|\d)|\[char\[\]\]\s*@?\(|-join\s*\[char' },
    @{ E = 'obfuscated'; N = 'reflexión sobre métodos y bibliotecas cargadas a mano'
       P = 'InvokeMember|Reflection\.(Assembly|Emit|BindingFlags)|\[Assembly\]|DefineDynamic|NonPublic|GetProcAddress|LoadLibrary' },
    @{ E = 'obfuscated'; N = 'memoria y punteros crudos'
       P = 'GetDelegateForFunctionPointer|VirtualAlloc|VirtualProtect|(Read|Write)ProcessMemory|CreateRemoteThread|RtlMoveMemory|\bunsafe\b|' +
           'Marshal(\]::|\.)(Copy|Alloc\w+|Read\w+|Write\w+|PtrToStructure|StructureToPtr)'
       Q = @($estructuras) },
    @{ E = 'obfuscated'; N = 'cifrado, compresión y letras corridas'
       P = '-bxor|rot-?13|% ?26\b|GZipStream|DeflateStream|CryptoStream|RijndaelManaged|AesManaged|ProtectedData' },
    @{ E = 'obfuscated'; N = 'palabras partidas'; P = "'[A-Za-z]{1,6}'\s*\+\s*'[A-Za-z]{1,6}'|'(\{[1-9]\})+\{0\}" },
    @{ E = 'obfuscated'; N = 'listas largas de números o bytes'; P = '(0x[0-9A-Fa-f]{1,2}\s*,\s*){8,}|(\b\d{1,3}\s*,\s*){20,}' },
    @{ E = 'obfuscated'; N = 'letras invisibles o que dan vuelta el texto'; P = '[\u200B-\u200F\u202A-\u202E\u2060-\u2064\uFEFF]' },
    @{ E = 'macro-powershell'; N = 'órdenes que juntan Bypass con una ventana escondida'
       P = 'Bypass[^\n]*Hidden|Hidden[^\n]*Bypass|-NonI\w*[^\n]*Bypass|-w(indowstyle)?\s+h\b|-ep\s+bypass|-nop\b' },
    @{ E = 'macro-powershell'; N = 'PowerShell de 64 bits por la puerta de atrás y permisos cambiados'; P = 'Sysnative|Set-ExecutionPolicy' },
    @{ E = 'macro-powershell'; N = 'código bajado de internet'
       P = 'DownloadString|DownloadData|DownloadFile|Net\.WebClient|Invoke-WebRequest|Invoke-RestMethod|Start-BitsTransfer|certutil|bitsadmin|mshta' }
)

# Lo más largo de un renglón que es un texto entero: entre comillas, o entre las etiquetas de la ventana
function Texto-MasLargo([string]$L) {
    $m = 0
    foreach ($x in [regex]::Matches($L, "'(?:[^']|'')*'|""(?:[^""]|"""")*""|>[^<>]+<")) { if ($x.Length -gt $m) { $m = $x.Length } }
    # Un renglón de la ventana que es todo texto (el resto de su etiqueta está en otro renglón)
    if ($L -notmatch '[{}$;=<>|]' -and ([regex]::Matches($L, '\p{L}{2,}')).Count -ge 6) { return $L.Length }
    return $m
}

function Revisar-Guion([string]$Nombre, [string]$Ruta) {
    $texto = [IO.File]::ReadAllText($Ruta, [Text.Encoding]::UTF8).Replace("`r`n", "`n")
    $lineas = $texto.Split("`n")
    $tk = $null; $er = $null
    $ast = [System.Management.Automation.Language.Parser]::ParseInput($texto, [ref]$tk, [ref]$er)
    if ($er.Count) { Escribir-Falla ('{0}: no se puede leer: {1}' -f $Nombre, $er[0].Message); return }

    # Los renglones de las guías y de los consejos de cada juego: textos enteros para leer
    $guia = @{}
    foreach ($s in $ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.StringConstantExpressionAst] }, $true)) {
        $d = $s.Extent.StartLineNumber
        if ($s.StringConstantType -ne 'SingleQuotedHereString' -or $lineas[$d - 1] -notmatch "\b(Texto|Consejos) = @'$") { continue }
        for ($i = $d - 1; $i -lt $s.Extent.EndLineNumber; $i++) { $guia[$i] = $true }
    }

    # Formato
    $largas = [System.Collections.ArrayList]::new(); $cifradas = [System.Collections.ArrayList]::new()
    $tiras = [System.Collections.ArrayList]::new(); $tablas = [System.Collections.ArrayList]::new()
    $pasan = 0; $maxE = 0.0
    for ($i = 0; $i -lt $lineas.Count; $i++) {
        $l = $lineas[$i]
        if ($l.Length -lt 40) { continue }
        $e = [Renglon]::Entropia($l.Trim())
        if ($e -gt $maxE) { $maxE = $e }
        if ($e -gt 5.5) { [void]$cifradas.Add($i + 1) }
        if ([Renglon]::Tira($l) -gt 100) { [void]$tiras.Add($i + 1) }
        if ($l.Length -ge 125 -and [Renglon]::Numeros($l) -gt 0.6) { [void]$tablas.Add($i + 1) }
        if ($l.Length -gt 140) {
            $pasan++
            if (-not $guia[$i] -and $l.Length - (Texto-MasLargo $l) -gt 140) { [void]$largas.Add($i + 1) }
        }
    }
    $ver = { param($Q) if ($Q.Count) { ' -> renglones ' + (@($Q | Select-Object -First 8) -join ', ') } else { '' } }
    Comprobar ($largas.Count -eq 0) ('{0}: {1} renglones; el código no pasa de 140 letras (los {2} más largos llevan un texto entero){3}' -f $Nombre,
        $lineas.Count, $pasan, (& $ver $largas))
    Comprobar ($cifradas.Count -eq 0) ('{0}: ningún renglón parece cifrado (entropía máxima {1:N2} bits por letra, límite 5,5){2}' -f $Nombre, $maxE, (& $ver $cifradas))
    Comprobar ($tiras.Count -eq 0 -and $tablas.Count -eq 0) ('{0}: sin bloques de letras pegadas ni tablas densas de números{1}' -f $Nombre, (& $ver @($tiras + $tablas)))

    # Patrones
    foreach ($r in $rasgos) {
        $mal = [System.Collections.ArrayList]::new(); $quedan = @{}; $visto = @{}
        foreach ($m in [regex]::Matches($texto, $r.P, 'IgnoreCase')) {
            $n = [regex]::Matches($texto.Substring(0, $m.Index), "`n").Count
            if ($visto[$n]) { continue }
            $visto[$n] = $true
            $q = @($r.Q | Where-Object { $_ -and $(if ($_.P -eq 'guías') { $guia[$n] } else { $lineas[$n] -match $_.P }) } | Select-Object -First 1)
            if ($q.Count) { $quedan[$q[0].Por] = 1 + [int]$quedan[$q[0].Por] }
            if (-not $q.Count -or $quedan[$q[0].Por] -gt $q[0].Max) { [void]$mal.Add(('{0} "{1}"' -f ($n + 1), $m.Value)) }
        }
        $nota = $(if ($quedan.Count) { ' (se conservan: ' + (@($quedan.Keys | Sort-Object | ForEach-Object { '{0} en {1}' -f $quedan[$_], $_ }) -join '; ') + ')' })
        Comprobar ($mal.Count -eq 0) ('{0}: {1}: sin {2}{3}{4}' -f $Nombre, $r.E, $r.N, $nota, (& $ver $mal))
    }

    # Órdenes con Bypass: solo las que abren el archivo que la persona descargó (Windows le pone la marca de internet)
    $bypass = @($lineas | Where-Object { $_ -match 'ExecutionPolicy Bypass' })
    $raras = @($bypass | Where-Object { $_ -notmatch "'-NoProfile -ExecutionPolicy Bypass -File ""\{0\}""( \{1\}| -JuntoAlReloj)?'" })
    Comprobar ($bypass.Count -le 2 -and $raras.Count -eq 0) ('{0}: macro-powershell: Bypass aparece {1} veces, siempre con -File y a la vista' -f $Nombre, $bypass.Count)

    # Esperas
    $largo = [System.Collections.ArrayList]::new()
    foreach ($c in $ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.CommandAst] -and $n.GetCommandName() -eq 'Start-Sleep' }, $true)) {
        $t = $c.Extent.Text
        if ($t -match '-Milliseconds\s+(\d+)') { $ms = [int]$Matches[1] }
        elseif ($t -match 'Start-Sleep\s+(-Seconds\s+)?(\d+)\b') { $ms = 1000 * [int]$Matches[2] }
        else { $ms = [int]::MaxValue }      # un tiempo que no se ve escrito
        if ($ms -ge 5000) { [void]$largo.Add(('{0} "{1}"' -f $c.Extent.StartLineNumber, $t)) }
    }
    foreach ($m in [regex]::Matches($texto, 'Thread(?:\]::|\.)Sleep\(([^)]*)\)')) {
        $ms = 0
        if (-not [int]::TryParse($m.Groups[1].Value.Trim(), [ref]$ms) -or $ms -ge 5000) { [void]$largo.Add($m.Value) }
    }
    foreach ($m in [regex]::Matches($texto, '\.WaitOne\((\d+)\)')) { if ([int]$m.Groups[1].Value -gt 60000) { [void]$largo.Add($m.Value) } }
    foreach ($m in [regex]::Matches($texto, 'Esperar-Vuelta (\d+)')) { if ([int]$m.Groups[1].Value -gt 60) { [void]$largo.Add($m.Value) } }
    Comprobar ($largo.Count -eq 0) ('{0}: long-sleeps: ninguna pausa de 5 segundos o más, y las esperas por evento de hasta 60{1}' -f $Nombre, (& $ver $largo))
}

function Revisar-Bat([string]$Nombre, [string]$Ruta) {
    $b = [IO.File]::ReadAllBytes($Ruta)
    $t = [Text.Encoding]::ASCII.GetString($b)
    $l = @($t -split "`r?`n")
    $mal = @()
    if (@($b | Where-Object { $_ -gt 126 -or ($_ -lt 32 -and $_ -notin 9, 10, 13) }).Count) { $mal += 'tiene letras que no son ASCII' }
    if ($l.Count -gt 40) { $mal += ('{0} renglones' -f $l.Count) }
    $masLargo = [int](($l | Measure-Object -Property Length -Maximum).Maximum)
    if ($masLargo -gt 140) { $mal += ('un renglón de {0} letras' -f $masLargo) }
    # Una sola orden de PowerShell, sin guiones metidos entre comillas, ventanas escondidas ni permisos pedidos desde el .bat
    $ordenes = @($l | Where-Object { $_ -match 'powershell' -and $_ -notmatch '^\s*(rem|::|echo)\b' })
    foreach ($o in $ordenes) { if ($o -match 'powershell(\.exe)?"?\s' -and $o -notmatch '-File ') { $mal += ('una orden sin -File: ' + $o.Trim()) } }
    $p = 'Start-Process|-Verb|RunAs|WindowStyle|Hidden|-Command|EncodedCommand|Sysnative|WScript|Shell\.Application|\bmshta\b|%\w+:~|\bset /a\b|\^[A-Za-z]|\btimeout\b|\bping\b'
    foreach ($m in [regex]::Matches($t, $p, 'IgnoreCase')) { $mal += ('"{0}"' -f $m.Value) }
    Comprobar ($mal.Count -eq 0) ('{0}: {1} renglones simples, {2} orden(es) de PowerShell con -File{3}' -f $Nombre, $l.Count, $ordenes.Count,
        $(if ($mal.Count) { ' -> ' + ($mal -join '; ') }))
}

try {
    if (-not $Zip.Count) {
        if (-not $Ingles) { $Ingles = Script-Ingles -Raiz $Carpeta -Carpeta $tmp }
        $Zip = @(Join-Path $tmp 'ChauriTune-prueba.zip')
        Armar-Paquete $Zip[0] (Join-Path $Carpeta 'ChauriTune.ps1') $false
        if ($Ingles) {
            $Zip += Join-Path $tmp 'ChauriTune-prueba-English.zip'
            Armar-Paquete $Zip[1] $Ingles $true
        } else { Write-Host '  (sin la versión en inglés: no está al lado y no hay Python para armarla)' -ForegroundColor Yellow }
    }
    $abiertas = @()
    foreach ($z in $Zip) {
        $z = (Resolve-Path -LiteralPath $z).Path
        $corto = [IO.Path]::GetFileNameWithoutExtension($z)
        Write-Host ''
        Write-Host $corto -ForegroundColor Cyan
        $abierta = Join-Path $tmp ('abierto-' + $corto)
        [IO.Compression.ZipFile]::ExtractToDirectory($z, $abierta)
        $abiertas += $abierta
        $hay = @(Get-ChildItem -LiteralPath $abierta -Recurse -Force | ForEach-Object { $_.FullName.Substring($abierta.Length + 1) } | Sort-Object)
        $van = @(@('ChauriTune.ps1', 'LICENSE.txt') + $lanzadores + $(if ($hay -contains 'README.md') { 'README.md' } else { 'LEEME.md', 'CAMBIOS.md' }) | Sort-Object)
        Comprobar (($hay -join '|') -eq ($van -join '|')) ('trae solo los {0} archivos que tienen que estar: {1}' -f $van.Count, ($hay -join ', '))
        Revisar-Guion 'ChauriTune.ps1' (Join-Path $abierta 'ChauriTune.ps1')
        foreach ($b in $lanzadores) { Revisar-Bat $b (Join-Path $abierta $b) }
    }

    Write-Host ''
    Write-Host 'Microsoft Defender' -ForegroundColor Cyan
    $mp = Join-Path $env:ProgramFiles 'Windows Defender\MpCmdRun.exe'
    if ($SinDefender) { Write-Host '  (sin escanear: se pidió -SinDefender)' -ForegroundColor Yellow }
    elseif (-not (Test-Path -LiteralPath $mp)) { Write-Host '  (esta PC no tiene Microsoft Defender: no se escanea)' -ForegroundColor Yellow }
    else {
        $corren = foreach ($q in @($Zip) + $abiertas) {
            $q = (Resolve-Path -LiteralPath $q).Path
            $sal = Join-Path $tmp ('defender-{0}.txt' -f [guid]::NewGuid().ToString('N').Substring(0, 8))
            $pr = Start-Process -FilePath $mp -ArgumentList ('-Scan -ScanType 3 -File "{0}" -DisableRemediation' -f $q) -PassThru -WindowStyle Hidden -RedirectStandardOutput $sal
            [void]$pr.Handle
            @{ Q = $q; P = $pr; S = $sal }
        }
        foreach ($c in $corren) {
            [void]$c.P.WaitForExit(300000)
            $dice = $(if (Test-Path -LiteralPath $c.S) { ([IO.File]::ReadAllText($c.S) -replace '\s+', ' ').Trim() } else { '' })
            $n = [IO.Path]::GetFileName($c.Q)
            if (-not $c.P.HasExited) { Escribir-Falla ('{0}: Defender no terminó en 5 minutos' -f $n); continue }
            if ($c.P.ExitCode -notin 0, 2) {
                Write-Host ('  (Defender no pudo escanear {0}, código {1}: otro antivirus lo reemplaza o está apagado)' -f $n, $c.P.ExitCode) -ForegroundColor Yellow
                continue
            }
            Comprobar ($c.P.ExitCode -eq 0 -and $dice -match 'no threats|ninguna amenaza|no se encontr') ('{0}: {1}' -f $n, $dice)
        }
    }
} finally { Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue }
Write-Host ''
if ($Script:Fallas) { Write-Host ('{0} falla(s).' -f $Script:Fallas) -ForegroundColor Red; exit 1 }
Write-Host 'Todo en orden.' -ForegroundColor Green
exit 0
