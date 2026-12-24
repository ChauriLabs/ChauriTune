# Idiomas: idiomas\en.json completo y coherente, la versión en inglés al día con el español, la ventana en inglés sin
# textos en español y el total de ajustes igual en toda la documentación. No cambia ningún archivo: la regeneración con textos.py se hace en una carpeta temporal.
# Uso: powershell -NoProfile -ExecutionPolicy Bypass -File Test-Idiomas.ps1 [-Carpeta ruta\ChauriTune] [-Ingles ruta\ChauriTune-en.ps1]
# Devuelve 0 si todo da bien y 1 si algo falla.
param([string]$Carpeta = '', [string]$Ingles = '')
$ErrorActionPreference = 'Stop'
$Script:Fallas = 0
. (Join-Path $PSScriptRoot 'Comun-Suite.ps1')
if (-not $Carpeta) { $Carpeta = Raiz-Proyecto }
$Carpeta = (Resolve-Path -LiteralPath $Carpeta).Path
$tmp = Join-Path $env:TEMP ('ChauriTune-idiomas-{0}' -f $PID)
$es = Join-Path $Carpeta 'ChauriTune.ps1'
$en = $(if ($Ingles) { $Ingles } else { Script-Ingles -Raiz $Carpeta -Carpeta $tmp })
if (-not $en) { Write-Host 'No está ChauriTune-en.ps1 y no se pudo armar (hace falta Python).' -ForegroundColor Red; exit 1 }
$json = Join-Path $Carpeta 'idiomas\en.json'
Write-Host ('Idiomas: ' + $Carpeta)

Write-Host '1. idiomas\en.json'
$d = $null
try { $leido = ConvertFrom-Json ([IO.File]::ReadAllText($json, [Text.Encoding]::UTF8)); $d = @($leido) } catch { Escribir-Falla ('en.json no se puede leer: ' + $_.Exception.Message) }
if ($d) {
    $sin = @($d | Where-Object { -not ([string]$_.en).Trim() })
    Comprobar ($sin.Count -eq 0) ('{0} textos, {1} sin traducir' -f $d.Count, $sin.Count)
    $mal = @($d | Where-Object {
        $a = @([regex]::Matches([string]$_.es, '\{\d+\}') | ForEach-Object { $_.Value } | Sort-Object)
        $b = @([regex]::Matches([string]$_.en, '\{\d+\}') | ForEach-Object { $_.Value } | Sort-Object)
        ($a -join ',') -ne ($b -join ',') })
    Comprobar ($mal.Count -eq 0) ('marcadores {0}, {1}...: {2} textos con marcadores distintos entre español e inglés' -f '{0}', '{1}', $mal.Count)
    foreach ($m in @($mal | Select-Object -First 5)) { Write-Host ('     ' + ([string]$m.es).Substring(0, [Math]::Min(90, ([string]$m.es).Length))) }
    $rep = @($d | Group-Object -CaseSensitive { [string]$_.c + '|' + [string]$_.es } | Where-Object { $_.Count -gt 1 })
    Comprobar ($rep.Count -eq 0) ('textos repetidos: {0}' -f $rep.Count)
}

Write-Host '2. Codificación (UTF-8 con BOM y CRLF)'
foreach ($f in $es, $en) {
    $fs = [IO.File]::OpenRead($f); $cab = New-Object byte[] 3; [void]$fs.Read($cab, 0, 3); $fs.Close()
    $bom = ($cab[0] -eq 0xEF -and $cab[1] -eq 0xBB -and $cab[2] -eq 0xBF)
    $tx = [IO.File]::ReadAllText($f)
    $todos = $tx.Length - $tx.Replace("`n", '').Length
    $crlf = ($tx.Length - $tx.Replace("`r`n", '').Length) / 2
    $lf = $todos - $crlf
    Comprobar ($bom -and $lf -eq 0) ('{0}: BOM {1} · {2} líneas · LF sueltos {3}' -f [IO.Path]::GetFileName($f), $bom, $crlf, $lf)
}

Write-Host '3. La versión en inglés'
$tk = $null; $er = $null
[void][System.Management.Automation.Language.Parser]::ParseFile($en, [ref]$tk, [ref]$er)
Comprobar ($er.Count -eq 0) ('ChauriTune-en.ps1 se analiza sin errores ({0})' -f $er.Count)
function Leer-Xaml([string]$Ruta) {
    $t = [IO.File]::ReadAllText($Ruta)
    $m = [regex]::Match($t, "\`$xaml = @'\r?\n(.*?)\r?\n'@", [Text.RegularExpressions.RegexOptions]::Singleline)
    if (-not $m.Success) { throw ('no se encontró el XAML en ' + $Ruta) }
    return $m.Groups[1].Value.Replace('<!--ESTILOS-->', '')
}
$espanol = New-Object Text.RegularExpressions.Regex('[áéíóúñ¿¡]|\b(de|que|para|los|las|con|una|del|tus|elegí|hacé)\b', 'IgnoreCase')
$xdoc = New-Object System.Xml.XmlDocument
$xdoc.LoadXml((Leer-Xaml $en))
$quedan = [System.Collections.ArrayList]::new()
foreach ($nodo in @($xdoc.SelectNodes('//*'))) {
    foreach ($h in @($nodo.ChildNodes)) { if ($h.NodeType -eq 'Text' -and $espanol.IsMatch($h.Value)) { [void]$quedan.Add($h.Value.Trim()) } }
    foreach ($at in 'Text', 'Content', 'ToolTip', 'Header', 'Title') { $v = $nodo.GetAttribute($at); if ($v -and -not $v.StartsWith('{') -and $espanol.IsMatch($v)) { [void]$quedan.Add($v) } }
}
Comprobar ($quedan.Count -eq 0) ('textos de la ventana en español dentro de la versión en inglés: {0}' -f $quedan.Count)
foreach ($q in @($quedan | Select-Object -First 5)) { Write-Host ('     ' + $q.Substring(0, [Math]::Min(90, $q.Length))) }
# textos.py corta el texto de un elemento en el último ">": un ">" suelto dentro del texto (no "&gt;") no se traduce
$x = [regex]::Replace((Leer-Xaml $es), '<!--.*?-->', '', 'Singleline')
$x = [regex]::Replace($x, '"[^"]*"', '""')
$sueltos = @([regex]::Matches($x, '>([^<]*)<') | Where-Object { $_.Groups[1].Value.Contains('>') } | ForEach-Object { $_.Groups[1].Value.Trim() })
Comprobar ($sueltos.Count -eq 0) ('textos del XAML en español con un ">" suelto (escribir &gt;): {0}' -f $sueltos.Count)
foreach ($s in @($sueltos | Select-Object -First 5)) { Write-Host ('     ' + $s.Substring(0, [Math]::Min(90, $s.Length))) }

# Textos del código que quedaron igual en los dos idiomas y tienen palabras que solo existen en español. El extractor
# reconoce solo las frases con acentos o palabras comunes; las demás ("Liberar RAM") hay que habilitarlas en palabras.txt.
$PAL = New-Object Text.RegularExpressions.Regex('[A-Za-zÁÉÍÓÚáéíóúñÑüÜ]{3,}')
$enIng = New-Object 'System.Collections.Generic.HashSet[string]'
$enEsp = New-Object 'System.Collections.Generic.HashSet[string]'
$adrede = New-Object 'System.Collections.Generic.HashSet[string]'   # en.json los deja igual a propósito (nombres de planes y de tareas, patrones)
foreach ($e in $d) {
    if ([string]$e.es -ceq [string]$e.en) { [void]$adrede.Add([string]$e.es); continue }
    foreach ($m in $PAL.Matches([string]$e.es)) { [void]$enEsp.Add($m.Value.ToLower()) }
    foreach ($m in $PAL.Matches([string]$e.en)) { [void]$enIng.Add($m.Value.ToLower()) }
}
# Claves que no cambian con el idioma: nombres de tareas programadas de Windows (con ese nombre se encuentran después),
# nombres internos de pestañas y propiedades, y marcas de tiempo del arranque
foreach ($n in 'Temporizador 0,5 ms', 'Modo juego fijo', 'Liberar memoria', 'Revisar optimizaciones perdidas', 'Limpieza profunda mensual', 'AVISO', 'Medir FPS', 'Archivos', 'estado revisado', 'ventana lista', 'programa cargado') { [void]$adrede.Add($n) }
$te = $null; $ee = $null
[void][System.Management.Automation.Language.Parser]::ParseFile($es, [ref]$te, [ref]$ee)
$sinTr = [System.Collections.ArrayList]::new()
if ($te.Count -ne $tk.Count) { Escribir-Falla ('los dos scripts tienen distinta cantidad de elementos: {0} y {1}' -f $te.Count, $tk.Count) }
else {
    $visible = New-Object Text.RegularExpressions.Regex('(\b(N|T|Nombre|E)\s*=|\.(Text|Content|Header|ToolTip)\s*=|-Texto|\bSeccion|\bCorrer-Tarea|\bMosaico-Panel 0x[0-9A-F]+|\bNueva-Pastilla|\bPaso-Splash|\bPoner-TextoBoton \S+)\s*\(?$')
    for ($i = 0; $i -lt $te.Count; $i++) {
        $k = [string]$te[$i].Kind; if ($k -ne 'StringLiteral' -and $k -ne 'StringExpandable') { continue }
        $v = [string]$te[$i].Value
        if ($v.Length -lt 3 -or $v.Length -gt 300 -or $v -cne [string]$tk[$i].Value -or $adrede.Contains($v)) { continue }
        if ($v.Contains('|') -or $v.StartsWith('^') -or $v.StartsWith('[void]') -or $v -match '^-[^\s-]' -or $v.StartsWith('function ') -or $v.Contains('$(')) { continue }   # patrones, código y argumentos de un comando (textos.py tampoco los toma)
        $solo = $false
        foreach ($m in $PAL.Matches($v)) { $w = $m.Value.ToLower(); if ($enEsp.Contains($w) -and -not $enIng.Contains($w)) { $solo = $true; break } }
        if (-not $solo) { continue }
        if (-not $v.Trim().Contains(' ')) {
            # Una palabra suelta casi siempre es una clave interna: cuenta solo si está donde se escribe algo visible
            $ex = $te[$i].Extent; $ln = [string]$ex.StartScriptPosition.Line
            if (-not $visible.IsMatch($ln.Substring(0, $ex.StartColumnNumber - 1))) { continue }
        }
        [void]$sinTr.Add(('{0} (línea {1})' -f $v, $te[$i].Extent.StartLineNumber))
    }
}
Comprobar ($sinTr.Count -eq 0) ('textos del código que en inglés siguen en español: {0}' -f $sinTr.Count)
foreach ($s in @($sinTr | Select-Object -First 40)) { Write-Host ('     ' + $s) }

Write-Host '4. Cobertura total y versión en inglés al día (textos.py en una carpeta temporal)'
$py = Buscar-Python
if (-not $py) {
    Write-Host '  (omitido: no hay Python en esta PC; textos.py lo necesita)' -ForegroundColor Yellow
} else {
    try {
        Copiar-Idiomas -Raiz $Carpeta -Destino $tmp
        $env:PSExecutionPolicyPreference = 'Bypass'
        $sal = @(& $py (Join-Path $tmp 'idiomas\textos.py') 'extraer' 'en' 2>&1 | ForEach-Object { [string]$_ })
        $linea = @($sal | Where-Object { $_ -match '(\d+) textos \((\d+) sin traducir\)' })[0]
        $nuevos = $(if ($linea -match '(\d+) textos \((\d+) sin traducir\)') { [int]$Matches[2] } else { -1 })
        Comprobar ($nuevos -eq 0) ('cobertura: textos del español sin traducción en en.json: {0}' -f $(if ($nuevos -ge 0) { $nuevos } else { 'no se pudo leer (' + ($sal -join ' ') + ')' }))
        $armado = Join-Path $tmp 'ChauriTune-en.ps1'
        $sal2 = @(& $py (Join-Path $tmp 'idiomas\textos.py') 'armar' 'en' $armado 2>&1 | ForEach-Object { [string]$_ })
        $igual = (Test-Path -LiteralPath $armado) -and ((Get-FileHash -LiteralPath $armado -Algorithm SHA256).Hash -eq (Get-FileHash -LiteralPath $en -Algorithm SHA256).Hash)
        Comprobar $igual 'ChauriTune-en.ps1 coincide con lo que arma textos.py hoy (al día con el español; textos.py además revisa marcadores, variables, comillas, XAML y textos traducidos de dos formas)'
        if (-not $igual) { Write-Host ('     ' + ($sal2 -join ' ')) }
    } finally {
        Remove-Item Env:\PSExecutionPolicyPreference -ErrorAction SilentlyContinue
    }
}
Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue

# El total de ajustes que se le dice a la gente es el del catálogo (los documentos que no estén no se miran)
Write-Host ('5. Documentación: el catálogo tiene {0} ajustes' -f $Script:TotalCatalogo)
$dichos = 0
foreach ($n in 'LEEME.md', 'README.md', 'README.en.md', 'idiomas\README.en.md', 'docs\index.html', 'docs\app.js') {
    $r = Join-Path $Carpeta $n
    if (-not (Test-Path -LiteralPath $r)) { continue }
    $doc = [IO.File]::ReadAllText($r, [Text.Encoding]::UTF8)
    $nums = @([regex]::Matches($doc, '(?i)\b(1\d\d|2\d\d)\b(?=(?:\s|&nbsp;|</?[a-z][^>]*>)+(?:ajustes|tweaks|settings)\b)') | ForEach-Object { [int]$_.Groups[1].Value })
    if (-not $nums.Count) { continue }
    $dichos += $nums.Count
    $otros = @($nums | Where-Object { $_ -ne $Script:TotalCatalogo })
    Comprobar ($otros.Count -eq 0) ('{0}: {1} menciones{2}' -f $n, $nums.Count, $(if ($otros.Count) { ', con otro número: ' + (($otros | Select-Object -Unique) -join ', ') }))
}
if (-not $dichos) { Write-Host '  (sin documentación en esta carpeta)' }
Write-Host ''
if ($Script:Fallas) { Write-Host ('{0} falla(s).' -f $Script:Fallas) -ForegroundColor Red; exit 1 }
Write-Host 'Todo en orden.' -ForegroundColor Green
exit 0
