# Contraste WCAG AA y capas de la interfaz en los 10 temas (solo lee el script, por AST; no abre nada):
#  - cada color de texto sobre cada superficie donde aparece (también las pastillas de estado, la franja de simulación, las
#    insignias del menú y lo que va sobre el color de acento): 4,5:1 o más;
#  - cada estado de botón (reposo, hover y presionado, con las capas reales de Colores-Tema): 4,5:1 o más
#    (el deshabilitado no cuenta, como en WCAG);
#  - íconos y tildes: 3:1 o más;
#  - capas: los bordes de 1 px de tarjetas y sub-tarjetas se distinguen (dL* 5 o más) y el hover se distingue de la
#    fila alterna (dL* 3 o más);
#  - todo pincel Br... que usa la ventana (XAML y código) existe en los 10 temas.
# Uso: powershell -NoProfile -ExecutionPolicy Bypass -File Test-ContrasteAA.ps1 [-Script ruta\ChauriTune.ps1]
# Devuelve 0 si todo da bien y 1 si algo falla.
param([string]$Script = '')
$Script:Fallas = 0
. (Join-Path $PSScriptRoot 'Comun-Suite.ps1')
if (-not $Script) { $Script = Join-Path (Raiz-Proyecto) 'ChauriTune.ps1' }
$Ruta = (Resolve-Path -LiteralPath $Script).Path
Write-Host ('Contraste y capas en los 10 temas: ' + $Ruta)
$ErrorActionPreference = 'Stop'
$tk = $null; $er = $null
$ast = [System.Management.Automation.Language.Parser]::ParseFile($Ruta, [ref]$tk, [ref]$er)
$asig = $ast.Find({ param($x) $x -is [System.Management.Automation.Language.AssignmentStatementAst] -and $x.Left.Extent.Text -eq '$Script:Temas' }, $true)
$Script:Temas = & ([scriptblock]::Create($asig.Right.Extent.Text))
$f = $ast.Find({ param($x) $x -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $x.Name -eq 'Colores-Tema' }, $true)
$Script:CacheColoresTema = @{}; . ([scriptblock]::Create($f.Extent.Text))
function Rgb([string]$Hex) { $h = $Hex.TrimStart('#'); $al = 255; if ($h.Length -eq 8) { $al = [Convert]::ToInt32($h.Substring(0, 2), 16); $h = $h.Substring(2) }; return @([Convert]::ToInt32($h.Substring(0, 2), 16), [Convert]::ToInt32($h.Substring(2, 2), 16), [Convert]::ToInt32($h.Substring(4, 2), 16), $al) }
function Hex($c) { return ('#{0:X2}{1:X2}{2:X2}' -f [int][math]::Round($c[0]), [int][math]::Round($c[1]), [int][math]::Round($c[2])) }
function Sobre([string]$Capa, [string]$Fondo) { $cc = Rgb $Capa; $ff = Rgb $Fondo; $al = $cc[3] / 255.0; return (Hex @(($ff[0] + ($cc[0] - $ff[0]) * $al), ($ff[1] + ($cc[1] - $ff[1]) * $al), ($ff[2] + ($cc[2] - $ff[2]) * $al))) }
function Lum([string]$Hex) { $cc = Rgb $Hex; $l = @(0..2 | ForEach-Object { $v = $cc[$_] / 255.0; if ($v -le 0.04045) { $v / 12.92 } else { [math]::Pow(($v + 0.055) / 1.055, 2.4) } }); return 0.2126 * $l[0] + 0.7152 * $l[1] + 0.0722 * $l[2] }
function Con([string]$A, [string]$B) { $x = Lum $A; $y = Lum $B; return ([math]::Max($x, $y) + 0.05) / ([math]::Min($x, $y) + 0.05) }
function Lstar([string]$Hex) { $y = Lum $Hex; if ($y -gt 216.0 / 24389) { return 116 * [math]::Pow($y, 1.0 / 3) - 16 } else { return $y * 24389.0 / 27 } }
function DL([string]$A, [string]$B) { return [math]::Abs((Lstar $A) - (Lstar $B)) }
$orden = @('Claro', 'Oscuro', 'Medianoche', 'Negro', 'Neon', 'Rosa', 'Cereza', 'Atardecer', 'Esmeralda', 'Turquesa')
$out = [System.Collections.Generic.List[string]]::new()
$malTexto = 0; $malEstados = 0; $malIconos = 0; $totTexto = 0; $totEstados = 0
$capas = [System.Collections.Generic.List[object]]::new()
foreach ($n in $orden) {
    $c = Colores-Tema $n
    $alt = $(if ($c.BrFilaAlterna) { $c.BrFilaAlterna } else { $c.BrPanel })
    # Textos: cada color de texto sobre cada superficie donde aparece
    $sup = [ordered]@{ 'ventana/tarjeta (BrFondo)' = $c.BrFondo; 'panel/sub-tarjeta (BrPanel)' = $c.BrPanel; 'fila alterna (BrFilaAlterna)' = $alt; 'caja de ícono/hover (BrTab)' = $c.BrTab; 'elegido (BrSel)' = $c.BrSel; 'campo (BrCampo)' = $c.BrCampo
        'bloque interior (BrSubTarjeta)' = $c.BrSubTarjeta; 'control (BrControl)' = $c.BrControl; 'suave de acento' = $c.BrSuaveAcento; 'suave de ok' = $c.BrSuaveOk; 'suave de aviso' = $c.BrSuaveAviso; 'suave de error' = $c.BrSuaveError
        'franja de simulación (BrBannerSim)' = $c.BrBannerSim; 'botón principal (BrBoton)' = $c.BrBoton; 'color de acento (BrAcento)' = $c.BrAcento; 'color de ok (BrOk)' = $c.BrOk }
    $textos = [ordered]@{ 'texto' = $c.BrTexto; 'texto suave' = $c.BrTextoSuave; 'acento' = $c.BrAcento; 'ok' = $c.BrOk; 'aviso' = $c.BrAviso; 'texto fuerte' = $c.BrTextoFuerte; 'error' = $c.BrError; 'texto de botón' = $c.BrTextoBoton; 'sobre el acento' = $c.BrSobreAcento; 'sobre el ok' = $c.BrSobreOk }
    $usos = @{
        'texto' = @('ventana/tarjeta (BrFondo)', 'panel/sub-tarjeta (BrPanel)', 'fila alterna (BrFilaAlterna)', 'caja de ícono/hover (BrTab)', 'elegido (BrSel)', 'campo (BrCampo)', 'bloque interior (BrSubTarjeta)', 'control (BrControl)', 'suave de acento', 'franja de simulación (BrBannerSim)')
        'texto suave' = @('ventana/tarjeta (BrFondo)', 'panel/sub-tarjeta (BrPanel)', 'fila alterna (BrFilaAlterna)', 'campo (BrCampo)', 'bloque interior (BrSubTarjeta)', 'control (BrControl)', 'caja de ícono/hover (BrTab)')
        'acento' = @('ventana/tarjeta (BrFondo)', 'panel/sub-tarjeta (BrPanel)', 'fila alterna (BrFilaAlterna)', 'elegido (BrSel)', 'bloque interior (BrSubTarjeta)', 'control (BrControl)', 'suave de acento')
        'ok' = @('ventana/tarjeta (BrFondo)', 'panel/sub-tarjeta (BrPanel)', 'fila alterna (BrFilaAlterna)', 'caja de ícono/hover (BrTab)', 'elegido (BrSel)', 'bloque interior (BrSubTarjeta)', 'suave de ok')
        'aviso' = @('ventana/tarjeta (BrFondo)', 'panel/sub-tarjeta (BrPanel)', 'fila alterna (BrFilaAlterna)', 'caja de ícono/hover (BrTab)', 'elegido (BrSel)', 'bloque interior (BrSubTarjeta)', 'suave de aviso')
        'error' = @('ventana/tarjeta (BrFondo)', 'panel/sub-tarjeta (BrPanel)', 'fila alterna (BrFilaAlterna)', 'bloque interior (BrSubTarjeta)', 'suave de error')
        'texto fuerte' = @('ventana/tarjeta (BrFondo)', 'panel/sub-tarjeta (BrPanel)', 'fila alterna (BrFilaAlterna)', 'bloque interior (BrSubTarjeta)', 'control (BrControl)', 'caja de ícono/hover (BrTab)', 'elegido (BrSel)', 'franja de simulación (BrBannerSim)')
        'texto de botón' = @('botón principal (BrBoton)')
        'sobre el acento' = @('color de acento (BrAcento)')
        'sobre el ok' = @('color de ok (BrOk)')
    }
    $peorT = 99; $peorTn = ''; $fallT = @()
    foreach ($tx in $textos.Keys) {
        foreach ($s in $usos[$tx]) {
            $r = Con $textos[$tx] $sup[$s]; $totTexto++
            if ($r -lt $peorT) { $peorT = $r; $peorTn = "$tx / $s" }
            if ($r -lt 4.5) { $fallT += ('{0} / {1} {2:N2}' -f $tx, $s, $r); $malTexto++ }
        }
    }
    # Íconos (3:1): glifo de acento sobre su caja, sobre la tarjeta y la sub-tarjeta; tilde de casilla sobre el acento
    $ic = [ordered]@{ 'glifo/caja (BrAcento/BrTab)' = (Con $c.BrAcento $c.BrTab); 'glifo/tarjeta' = (Con $c.BrAcento $c.BrFondo); 'glifo/sub-tarjeta' = (Con $c.BrAcento $c.BrPanel); 'tilde/acento' = (Con $c.BrFondo $c.BrAcento); 'tilde de pastilla' = (Con $c.BrAcento $c.BrSuaveAcento); 'tilde de pastilla presionada' = (Con $c.BrAcento (Sobre $c.BrCapaPresionado $c.BrSel)) }
    $fallI = @($ic.Keys | Where-Object { $ic[$_] -lt 3 } | ForEach-Object { '{0} {1:N2}' -f $_, $ic[$_] }); $malIconos += $fallI.Count
    # Estados de botones (como estados2b, con los colores reales de Colores-Tema)
    $casos = [ordered]@{}
    foreach ($e in @(@('reposo', $null, $null), @('hover', $c.BrCapaPrincipalHover, $c.BrCapaHover), @('presionado', $c.BrCapaPrincipalPresionado, $c.BrCapaPresionado))) {
        $cp = $e[1]; $cn = $e[2]
        $fb = { param($Capa, $Fondo) if ($Capa) { Sobre $Capa $Fondo } else { $Fondo } }
        $casos['principal ' + $e[0]] = Con $c.BrTextoBoton (& $fb $cp $c.BrBoton)
        $casos['sutil/panel ' + $e[0]] = Con $c.BrTexto (& $fb $cn $c.BrPanel)
        $casos['sutil/tarjeta ' + $e[0]] = Con $c.BrTexto (& $fb $cn $c.BrFondo)
        $casos['sutil/fila alterna ' + $e[0]] = Con $c.BrTexto (& $fb $cn $alt)
        $casos['perfil/grupo ' + $e[0]] = Con $c.BrTexto (& $fb $cn $c.BrCampo)
        $casos['encabezado ' + $e[0]] = Con $c.BrHeaderTexto (& $fb $cn $c.BrHeaderBoton)
        $casos['rojo ' + $e[0]] = Con '#FFFFFF' (& $fb $(if ($e[0] -eq 'hover') { '#1A000000' } elseif ($e[0] -eq 'presionado') { '#2E000000' } else { $null }) '#C42B1C')
    }
    $casos['control reposo'] = Con $c.BrTexto $c.BrControl
    $casos['control hover'] = Con $c.BrTexto (Sobre $c.BrCapaHover $c.BrControl)
    $casos['control presionado'] = Con $c.BrTexto (Sobre $c.BrCapaPresionado $c.BrControl)
    $casos['rojo suave reposo'] = Con $c.BrError $c.BrSuaveError
    $casos['rojo suave presionado'] = Con '#FFFFFF' '#A02316'
    $casos['acento sutil reposo'] = Con $c.BrAcento $c.BrPanel
    $casos['acento sutil hover'] = Con $c.BrAcento $c.BrSel
    $casos['pastilla prendida reposo'] = Con $c.BrTexto $c.BrSuaveAcento
    $casos['pastilla prendida hover'] = Con $c.BrTexto $c.BrSel
    $casos['pastilla prendida presionada'] = Con $c.BrTexto (Sobre $c.BrCapaPresionado $c.BrSel)
    $casos['deshabilitado (texto/fondo)'] = Con $c.BrTextoDeshabilitado $c.BrDeshabilitado
    $totEstados += $casos.Count
    $fallE = @($casos.Keys | Where-Object { $_ -notlike 'deshabilitado*' -and $casos[$_] -lt 4.5 } | ForEach-Object { '{0} {1:N2}' -f $_, $casos[$_] }); $malEstados += $fallE.Count
    $peorE = ($casos.Keys | Where-Object { $_ -notlike 'deshabilitado*' } | Sort-Object { $casos[$_] } | Select-Object -First 1)
    $out.Add(('{0,-11} textos: el más justo {1} {2:N2}:1{3} · estados: el más justo {4} {5:N2}:1{6} · íconos mín. {7:N2}:1{8}' -f $n, $peorTn, $peorT, $(if ($fallT.Count) { ' · FALLAN ' + ($fallT -join ', ') } else { '' }), $peorE, $casos[$peorE], $(if ($fallE.Count) { ' · FALLAN ' + ($fallE -join ', ') } else { '' }), (($ic.Values | Measure-Object -Minimum).Minimum), $(if ($fallI.Count) { ' · FALLAN ' + ($fallI -join ', ') } else { '' })))
    $capas.Add([pscustomobject]@{
        Tema = $n
        'panel/tarjeta dL' = [math]::Round((DL $c.BrPanel $c.BrFondo), 1)
        'borde/tarjeta dL' = [math]::Round((DL $c.BrBorde $c.BrFondo), 1)
        'borde/panel dL' = [math]::Round((DL $c.BrBorde $c.BrPanel), 1)
        'borde/tarjeta' = [math]::Round((Con $c.BrBorde $c.BrFondo), 2)
        'borde/panel' = [math]::Round((Con $c.BrBorde $c.BrPanel), 2)
        'caja ícono/sub dL' = [math]::Round((DL $c.BrTab $c.BrPanel), 1)
        'fila alterna/panel dL' = [math]::Round((DL $alt $c.BrPanel), 1)
        'hover/fila alterna dL' = [math]::Round((DL $c.BrTab $alt), 1)
    })
}
$out.Add(('Textos por debajo de 4,5:1: {0} de {1} · estados de botones por debajo de 4,5:1: {2} de {3} (el deshabilitado no cuenta, como en WCAG) · íconos por debajo de 3:1: {4}' -f $malTexto, $totTexto, $malEstados, ($totEstados - 10), $malIconos))
$out | ForEach-Object { $_ }
''
$capas | Format-Table -AutoSize | Out-String -Width 220

Write-Host 'Umbrales'
Comprobar ($malTexto -eq 0) ('textos por debajo de 4,5:1: {0} de {1}' -f $malTexto, $totTexto)
Comprobar ($malEstados -eq 0) ('estados de botón por debajo de 4,5:1: {0} de {1}' -f $malEstados, ($totEstados - 10))
Comprobar ($malIconos -eq 0) ('íconos y tildes por debajo de 3:1: {0}' -f $malIconos)
$bordes = @($capas | Where-Object { $_.'borde/tarjeta dL' -lt 5 -or $_.'borde/panel dL' -lt 5 })
Comprobar ($bordes.Count -eq 0) ('bordes de tarjetas y sub-tarjetas con dL* menor que 5: {0} temas' -f $bordes.Count)
$hov = @($capas | Where-Object { $_.'hover/fila alterna dL' -lt 3 })
Comprobar ($hov.Count -eq 0) ('hover que no se distingue de la fila alterna (dL* menor que 3): {0} temas' -f $hov.Count)
# Pinceles que usa la ventana (en el XAML y en el código) contra los que define cada tema
$txt = [IO.File]::ReadAllText($Ruta)
$usados = @(@([regex]::Matches($txt, '(?:DynamicResource|StaticResource)\s+(Br[A-Z]\w*)') | ForEach-Object { $_.Groups[1].Value }) + @([regex]::Matches($txt, "'(Br[A-Z]\w*)'") | ForEach-Object { $_.Groups[1].Value }) | Sort-Object -Unique)
$enXaml = @([regex]::Matches($txt, 'x:Key="(Br[A-Z]\w*)"') | ForEach-Object { $_.Groups[1].Value })
$faltan = [System.Collections.ArrayList]::new()
foreach ($n in $orden) {
    $c = Colores-Tema $n
    foreach ($k in $usados) {
        $tiene = $(if ($c -is [System.Collections.IDictionary]) { $c.Contains($k) } else { [bool]$c.PSObject.Properties[$k] })
        if (-not $tiene -and $enXaml -notcontains $k) { [void]$faltan.Add(('{0}: {1}' -f $n, $k)) }
    }
}
Comprobar ($faltan.Count -eq 0) ('pinceles que usa la ventana y faltan en algún tema: {0} (de {1} pinceles usados)' -f $faltan.Count, $usados.Count)
foreach ($f in @($faltan | Select-Object -First 10)) { Write-Host ('     ' + $f) }
Write-Host ''
if ($Script:Fallas) { Write-Host ('{0} falla(s).' -f $Script:Fallas) -ForegroundColor Red; exit 1 }
Write-Host 'Todo en orden.' -ForegroundColor Green
exit 0
