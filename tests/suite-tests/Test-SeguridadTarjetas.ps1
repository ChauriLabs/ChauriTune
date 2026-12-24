# Seguridad de las tarjetas de Ajustes: las 26 funciones que leen las tarjetas sin cambiar de pestaña y las 3 que abren
# Ajustes tienen que funcionar sin errores y dar lo mismo con el relleno de tarjetas a mitad de camino (armado en dos
# pasos) que con todo completo. Corre en una copia aislada (simulación, ventana fuera de la pantalla, nombres propios).
# Uso: powershell -NoProfile -ExecutionPolicy Bypass -File Test-SeguridadTarjetas.ps1 [-Script ruta\ChauriTune.ps1] [-Conservar]
# Devuelve 0 si todo da bien y 1 si algo falla.
param([string]$Script = '', [switch]$Conservar)
$ErrorActionPreference = 'Stop'
$Script:Fallas = 0
. (Join-Path $PSScriptRoot 'Comun-Suite.ps1')
if (-not $Script) { $Script = Join-Path (Raiz-Proyecto) 'ChauriTune.ps1' }
$Script = (Resolve-Path -LiteralPath $Script).Path
Write-Host ('Seguridad de las tarjetas de Ajustes (26 + 3 funciones lectoras): ' + $Script)
$r = Iniciar-CopiaAislada -Script $Script -Modulo (Join-Path $PSScriptRoot 'modulos\mod-seguridad.ps1') -Etiqueta 'tarjetas' -Conservar:$Conservar
if ($r.Error) { Escribir-Falla ('la copia: ' + $r.Error) }
$j = $r.Resultado
if (-not $j) { Escribir-Falla 'la copia no dejó resultado'; exit 1 }
foreach ($k in 'ERROR', 'Fase 1: ERROR') { if ($j.$k) { Escribir-Falla ('error dentro de la copia: ' + $j.$k) } }
function Valor([string]$K) { $p = $j.PSObject.Properties[$K]; if ($p) { return $p.Value }; return $null }
$a = 'Funciones sin cambio de pestaña (mitad contra completo): '
$b = 'Funciones que abren Ajustes (con el disparo contra completo): '
Comprobar ([int](Valor ($a + 'comparadas')) -eq 26 -and [int](Valor ($a + 'diferencias')) -eq 0 -and [int](Valor ($a + 'con excepción o error')) -eq 0) ('26 funciones sin cambiar de pestaña: {0} comparadas, {1} diferencias, {2} con error' -f (Valor ($a + 'comparadas')), (Valor ($a + 'diferencias')), (Valor ($a + 'con excepción o error')))
Comprobar ([int](Valor ($b + 'comparadas')) -eq 3 -and [int](Valor ($b + 'diferencias')) -eq 0 -and [int](Valor ($b + 'con excepción o error')) -eq 0) ('3 funciones que abren Ajustes: {0} comparadas, {1} diferencias, {2} con error' -f (Valor ($b + 'comparadas')), (Valor ($b + 'diferencias')), (Valor ($b + 'con excepción o error')))
$tc = [string](Valor 'Tarjetas con todo completo')
$okT = $false
if ($tc -match 'tarjetas (\d+) · sin contenido (\d+) · casilla correcta (\d+) · insignias (\d+) · faltas (\d+) · "en efecto" (\d+) de (\d+)') {
    $n = [int]$Matches[1]
    $okT = ($n -gt 0 -and [int]$Matches[2] -eq 0 -and [int]$Matches[3] -eq $n -and [int]$Matches[4] -eq $n -and [int]$Matches[5] -eq $n -and [int]$Matches[6] -eq [int]$Matches[7])
}
Comprobar $okT ('tarjetas con todo completo: ' + $tc)
$f1 = Valor 'Fase 1: a mitad del relleno'
if ($f1) {
    $p1 = $f1.PSObject.Properties['Pendientes tras revisar el estado']; $p2 = $f1.PSObject.Properties['Pendientes tras las pruebas (no tienen que completarse solas)']
    Comprobar ($p1 -and $p2 -and [int]$p1.Value -eq [int]$p2.Value -and [int]$p1.Value -gt 0) ('a mitad del relleno las tarjetas no se completan solas ({0} pendientes antes y después)' -f $(if ($p1) { $p1.Value }), $(if ($p2) { $p2.Value }))
    $todas = $f1.PSObject.Properties['Disparo: todas listas']
    Comprobar ($todas -and [bool]$todas.Value) 'Ctrl + K (o el asistente) completa todas las tarjetas cuando hace falta'
} else { Escribir-Falla 'no hay resultado de la fase a mitad del relleno' }
Comprobar ([int](Valor 'Elementos de las tarjetas que Poner-IconosVentana tocaría (tiene que ser 0)') -eq 0) 'Poner-IconosVentana no toca nada de las tarjetas'
Comprobar ([string](Valor 'Modo simple / avanzado: detalles que no siguieron el modo (tiene que ser 0 / 0)') -eq '0 / 0') 'los detalles siguen el modo simple o avanzado'
$auto = @(Valor 'Autoprueba (pasos que leen tarjetas)')
$malos = @($auto | Where-Object { $_ -and $_ -notmatch '^\[OK\]' })
Comprobar ($auto.Count -gt 0 -and $malos.Count -eq 0) ('pasos de la autoprueba que leen tarjetas: {0} bien de {1}' -f ($auto.Count - $malos.Count), $auto.Count)
foreach ($m in $malos) { Write-Host ('     ' + $m) }
$cam = Valor 'Estados que cambiaron en la PC durante la prueba'
if ([int]$cam -gt 0) { Write-Host ('  (el estado real de la PC cambió durante la prueba en {0} ajuste(s); se comparó con el mismo estado: {1})' -f $cam, ((@(Valor 'Estados que cambiaron: detalle')) -join ', ')) -ForegroundColor Yellow }
$arranque = 'Migrar-Tareas55', 'Corregir-RutasViejas', 'Copiar-ScriptSeguro', 'Set-Acl'   # Set-Acl: los permisos de su propia carpeta de datos, acá la temporal
$otros = @($r.Efectos | Where-Object { $_ -match 'BLOQUEADO (\S+)' -and $arranque -notcontains $Matches[1] })
Comprobar ($otros.Count -eq 0) ('intentos de cambiar algo en la copia: {0}' -f $otros.Count)
Write-Host ('  {0} s' -f $r.Segundos)
Write-Host ''
if ($Script:Fallas) { Write-Host ('{0} falla(s).' -f $Script:Fallas) -ForegroundColor Red; exit 1 }
Write-Host 'Todo en orden.' -ForegroundColor Green
exit 0
