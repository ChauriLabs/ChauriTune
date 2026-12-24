# Paridad de todo el catálogo de ajustes: el estado leído en lote (Lecturas-Estado, con Nativo.Estado) contra la evaluación de
# referencia (Evaluar-Ajuste leyendo cada valor por separado), más la revisión completa y la del arranque contra esa
# referencia. Corre en una copia aislada (simulación, ventana fuera de la pantalla, nombres propios de ventana única):
# solo LEE el estado de esta PC.
# Uso: powershell -NoProfile -ExecutionPolicy Bypass -File Test-Paridad.ps1 [-Script ruta\ChauriTune.ps1] [-Conservar]
# Devuelve 0 si todo da bien y 1 si algo falla.
param([string]$Script = '', [switch]$Conservar)
$ErrorActionPreference = 'Stop'
$Script:Fallas = 0
. (Join-Path $PSScriptRoot 'Comun-Suite.ps1')
if (-not $Script) { $Script = Join-Path (Raiz-Proyecto) 'ChauriTune.ps1' }
$Script = (Resolve-Path -LiteralPath $Script).Path
Write-Host ('Paridad de los {0} ajustes (lectura en lote contra la referencia): {1}' -f $Script:TotalCatalogo, $Script)

# Cuántos ajustes tiene el catálogo (el texto, sin ejecutarlo)
$txt = [IO.File]::ReadAllText($Script)
$i0 = $txt.IndexOf("`r`n`$Script:Ajustes = @(`r`n"); $i1 = $txt.IndexOf('# En Windows 10 se ocultan los ajustes de funciones que solo existen en Windows 11')
$esperado = $(if ($i0 -ge 0 -and $i1 -gt $i0) { ([regex]::Matches($txt.Substring($i0, $i1 - $i0), "@\{ Id = '")).Count } else { 0 })

$r = Iniciar-CopiaAislada -Script $Script -Modulo (Join-Path $PSScriptRoot 'modulos\mod-paridad.ps1') -Etiqueta 'paridad' -Conservar:$Conservar
if ($r.Error) { Escribir-Falla ('la copia: ' + $r.Error) }
$j = $r.Resultado
if (-not $j) { Escribir-Falla 'la copia no dejó resultado'; exit 1 }
if ($j.ERROR) { Escribir-Falla ('error dentro de la copia: ' + $j.ERROR) }
Comprobar ($esperado -eq $Script:TotalCatalogo) ('el catálogo tiene {0} ajustes (el total de la documentación: {1})' -f $esperado, $Script:TotalCatalogo)
Comprobar ($esperado -gt 0 -and [int]$j.'Catálogo completo' -eq $esperado) ('catálogo completo: {0} ajustes (en el texto: {1}; esta PC muestra {2})' -f $j.'Catálogo completo', $esperado, $j.'Ajustes que muestra esta PC')
Comprobar ([int]$j.'Lecturas en lote (acciones de registro y servicios)' -gt 0) ('lecturas en lote: {0}' -f $j.'Lecturas en lote (acciones de registro y servicios)')
Comprobar ([int]$j.'Ajuste por ajuste: comparados' -eq $esperado -and [int]$j.'Ajuste por ajuste: diferencias' -eq 0) ('ajuste por ajuste (estado, conteo y faltas): {0} comparados, {1} diferencias' -f $j.'Ajuste por ajuste: comparados', $j.'Ajuste por ajuste: diferencias')
foreach ($d in @($j.'Ajuste por ajuste: detalle')) { if ($d) { Write-Host ('     ' + $d) } }
Comprobar ([int]$j.'Errores al evaluar' -eq 0) ('errores al evaluar: {0}' -f $j.'Errores al evaluar')
foreach ($d in @($j.'Errores: detalle')) { if ($d) { Write-Host ('     ' + $d) } }
Comprobar ([int]$j.'Revisión completa: diferencias' -eq 0) ('revisión completa (la de la ventana): {0} diferencias en {1}' -f $j.'Revisión completa: diferencias', $j.'Revisión completa: comparados')
foreach ($d in @($j.'Revisión completa: detalle')) { if ($d) { Write-Host ('     ' + $d) } }
Comprobar ([int]$j.'Al abrir: diferencias' -eq 0) ('estado calculado al abrir: {0} diferencias' -f $j.'Al abrir: diferencias')
foreach ($d in @($j.'Al abrir: detalle')) { if ($d) { Write-Host ('     ' + $d) } }
# La copia no tiene que haber intentado cambiar nada (salvo el mantenimiento de arranque, que el módulo frena)
$arranque = 'Migrar-Tareas55', 'Corregir-RutasViejas', 'Copiar-ScriptSeguro', 'Set-Acl'   # Set-Acl: los permisos de su propia carpeta de datos, acá la temporal
$otros = @($r.Efectos | Where-Object { $_ -match 'BLOQUEADO (\S+)' -and $arranque -notcontains $Matches[1] })
Comprobar ($otros.Count -eq 0) ('intentos de cambiar algo en la copia: {0}' -f $otros.Count)
Write-Host ('  estados: {0} · {1} s' -f $j.'Resumen de estados', $r.Segundos)
Write-Host ''
if ($Script:Fallas) { Write-Host ('{0} falla(s).' -f $Script:Fallas) -ForegroundColor Red; exit 1 }
Write-Host 'Todo en orden.' -ForegroundColor Green
exit 0
