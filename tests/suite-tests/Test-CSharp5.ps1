# C# 5 sin advertencias: compila con csc.exe de .NET Framework 4.x (/langversion:5 /warn:4) el código C# de
# ChauriTune.ps1 y de la versión en inglés ($Script:CodigoNativo, que no necesita ninguna referencia, y $Script:CodigoVisual, con las
# de $Script:RefsVisual) y el de los .bat (si alguno trae). No ejecuta nada: compila a una carpeta temporal que después se borra.
# Uso: powershell -NoProfile -ExecutionPolicy Bypass -File Test-CSharp5.ps1 [-Carpeta ruta\ChauriTune] [-Ingles ruta\ChauriTune-en.ps1]
# Devuelve 0 si todo da bien y 1 si algo falla.
param([string]$Carpeta = '', [string]$Ingles = '')
$ErrorActionPreference = 'Stop'
$Script:Fallas = 0
. (Join-Path $PSScriptRoot 'Comun-Suite.ps1')
if (-not $Carpeta) { $Carpeta = Raiz-Proyecto }
$Carpeta = (Resolve-Path -LiteralPath $Carpeta).Path
Write-Host ('C# 5 (/langversion:5 /warn:4): ' + $Carpeta)
$csc = Join-Path $env:windir 'Microsoft.NET\Framework64\v4.0.30319\csc.exe'
if (-not (Test-Path -LiteralPath $csc)) { $csc = Join-Path $env:windir 'Microsoft.NET\Framework\v4.0.30319\csc.exe' }
if (-not (Test-Path -LiteralPath $csc)) { Escribir-Falla 'no se encontró csc.exe de .NET Framework 4.x'; exit 1 }
$wpf = Join-Path (Split-Path $csc) 'WPF'
$tmp = Join-Path $env:TEMP ('ChauriTune-csharp-{0}' -f $PID)
[void](New-Item -ItemType Directory -Force $tmp)
try {
    $bloques = [System.Collections.ArrayList]::new()
    if (-not $Ingles) { $Ingles = Script-Ingles -Raiz $Carpeta -Carpeta $tmp }
    if (-not $Ingles) { Write-Host '  (sin la versión en inglés: no está al lado y no hay Python para armarla)' -ForegroundColor Yellow }
    foreach ($r in @((Join-Path $Carpeta 'ChauriTune.ps1'), $Ingles)) {
        if (-not $r) { continue }
        $n = [IO.Path]::GetFileName($r)
        if (-not (Test-Path -LiteralPath $r)) { Escribir-Falla ('falta ' + $n); continue }
        $tk = $null; $er = $null
        $ast = [System.Management.Automation.Language.Parser]::ParseFile($r, [ref]$tk, [ref]$er)
        $asig = { param($V) $x = $ast.Find({ param($x) $x -is [System.Management.Automation.Language.AssignmentStatementAst] -and $x.Left.Extent.Text -eq $V }, $true); if (-not $x) { Escribir-Falla ('no está {0} en {1}' -f $V, $n) }; $x }
        # La base se compila sin referencias, igual que Cargar-CodigoNativo: si algo de adentro necesitara WPF, acá falla
        $base = & $asig '$Script:CodigoNativo'; $visual = & $asig '$Script:CodigoVisual'; $rf = & $asig '$Script:RefsVisual'
        if (-not $base -or -not $visual -or -not $rf) { continue }
        $refs = @($rf.Right.FindAll({ param($x) $x -is [System.Management.Automation.Language.StringConstantExpressionAst] }, $true) | ForEach-Object { $_.Value + '.dll' })
        [void]$bloques.Add(@{ N = ('{0} / CodigoNativo' -f $n); C = $base.Right.Expression.Value; Ref = @() })
        [void]$bloques.Add(@{ N = ('{0} / CodigoVisual' -f $n); C = $visual.Right.Expression.Value; Ref = $refs })
    }
    foreach ($b in @(Get-ChildItem -LiteralPath $Carpeta -Filter '*.bat' -File)) {
        $txt = [IO.File]::ReadAllText($b.FullName)
        $i = $txt.IndexOf("Add-Type -TypeDefinition @'")
        if ($i -lt 0) { continue }
        $c = $txt.Substring($txt.IndexOf("`n", $i) + 1)
        $c = $c.Substring(0, $c.IndexOf("`n'@"))
        [void]$bloques.Add(@{ N = ('{0} / C#' -f $b.Name); C = $c; Ref = @() })
    }
    $k = 0
    foreach ($b in $bloques) {
        $k++
        $cs = Join-Path $tmp ('bloque{0}.cs' -f $k)
        [IO.File]::WriteAllText($cs, $b.C, [Text.UTF8Encoding]::new($true))
        $refs = @($b.Ref | ForEach-Object { '/r:' + $_ })
        $salida = @(& $csc /nologo /target:library /langversion:5 /warn:4 /optimize+ ('/lib:' + $wpf) ('/out:' + ($cs -replace '\.cs$', '.dll')) $refs $cs 2>&1 | ForEach-Object { [string]$_ })
        $adv = @($salida | Where-Object { $_ -match 'warning CS' })
        $err = @($salida | Where-Object { $_ -match 'error CS' })
        Comprobar ($err.Count -eq 0 -and $adv.Count -eq 0) ('{0}: {1} errores, {2} advertencias' -f $b.N, $err.Count, $adv.Count)
        foreach ($m in @($err + $adv | Select-Object -First 5)) { Write-Host ('     ' + $m) }
    }
} finally { Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue }
Write-Host ''
if ($Script:Fallas) { Write-Host ('{0} falla(s).' -f $Script:Fallas) -ForegroundColor Red; exit 1 }
Write-Host 'Todo en orden.' -ForegroundColor Green
exit 0
