# Lista todos los textos (strings) del script con su posición exacta, usando el analizador de PowerShell.
# Lo usa idiomas/textos.py; no hace falta ejecutarlo a mano.
param([string]$Script, [string]$Salida)
$tok = $null; $err = $null
$ast = [System.Management.Automation.Language.Parser]::ParseFile($Script, [ref]$tok, [ref]$err)
$ops = @('Imatch', 'Inotmatch', 'Cmatch', 'Cnotmatch', 'Ireplace', 'Creplace', 'Isplit', 'Csplit', 'Ilike', 'Inotlike', 'Clike', 'Cnotlike', 'Join')
$lista = New-Object System.Collections.ArrayList
foreach ($n in $ast.FindAll({ param($x) $x -is [System.Management.Automation.Language.StringConstantExpressionAst] -or $x -is [System.Management.Automation.Language.ExpandableStringExpressionAst] }, $true)) {
    if ($n -is [System.Management.Automation.Language.StringConstantExpressionAst] -and $n.StringConstantType -eq 'BareWord') { continue }
    # Dentro de una cadena expandible, las partes internas no se tocan por separado.
    $p = $n.Parent; $dentro = $false
    while ($p) { if ($p -is [System.Management.Automation.Language.ExpandableStringExpressionAst]) { $dentro = $true; break }; $p = $p.Parent }
    if ($dentro) { continue }
    $patron = $false
    $par = $n.Parent
    if ($par -is [System.Management.Automation.Language.BinaryExpressionAst] -and $ops -contains [string]$par.Operator -and $par.Right -eq $n) { $patron = $true }
    if ($par -is [System.Management.Automation.Language.CommandParameterAst]) { $patron = $true }
    # Claves de tablas (@{ 'clave' = ... }) y casos de switch: son nombres internos.
    $clave = $false
    if ($par -is [System.Management.Automation.Language.HashtableAst]) { foreach ($kv in $par.KeyValuePairs) { if ($kv.Item1 -eq $n) { $clave = $true } } }
    if ($par -is [System.Management.Automation.Language.SwitchStatementAst]) { $clave = $true; if ([string]$par.Flags -match 'Regex|Wildcard') { $patron = $true } }
    $tipo = $(if ($n -is [System.Management.Automation.Language.ExpandableStringExpressionAst]) { [string]$n.StringConstantType } else { [string]$n.StringConstantType })
    [void]$lista.Add([pscustomobject]@{ I = $n.Extent.StartOffset; F = $n.Extent.EndOffset; T = $tipo; P = $patron; K = $clave })
}
$lista | ConvertTo-Json -Compress | Set-Content -LiteralPath $Salida -Encoding UTF8
