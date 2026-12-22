# Módulo de Test-Paridad.ps1. Se carga DENTRO de una copia en simulación (la abre Iniciar-CopiaAislada) y no cambia
# nada: compara el estado de todos los ajustes leído en lote (Lecturas-Estado, con Nativo.Estado) contra la evaluación de
# referencia (Evaluar-Ajuste leyendo cada valor por separado). También compara contra esa referencia la revisión completa
# (Evaluar-Estados) y el estado que calculó el arranque.
$Script:MedDir = $env:MED_DIR
$Script:MedRes = [ordered]@{}
$Script:MedEfectos = Join-Path $Script:MedDir 'efectos.log'
$Autoprueba = $true
$Script:Simulacion = $true
function Med-Bloqueado { param([string]$N) try { Add-Content -LiteralPath $Script:MedEfectos -Value ('{0:HH:mm:ss.fff} BLOQUEADO {1}' -f (Get-Date), $N) } catch { } }
foreach ($n in 'Register-ScheduledTask', 'Set-ScheduledTask', 'Unregister-ScheduledTask', 'Start-ScheduledTask', 'Stop-ScheduledTask', 'Enable-ScheduledTask', 'Disable-ScheduledTask',
    'Set-Service', 'Start-Service', 'Stop-Service', 'Restart-Service', 'Set-ItemProperty', 'New-ItemProperty', 'Remove-ItemProperty', 'Checkpoint-Computer',
    'Set-NetAdapterAdvancedProperty', 'Disable-NetAdapterPowerManagement', 'Set-DnsClientServerAddress', 'Remove-AppxPackage', 'Set-MpPreference', 'Add-MpPreference', 'Set-Acl') {
    Set-Item -Path ('function:script:{0}' -f $n) -Value ([scriptblock]::Create("Med-Bloqueado '$n'"))
}
function Migrar-Tareas55 { Med-Bloqueado 'Migrar-Tareas55' }
function Corregir-RutasViejas { Med-Bloqueado 'Corregir-RutasViejas' }
function Copiar-ScriptSeguro { Med-Bloqueado 'Copiar-ScriptSeguro'; return (Join-Path $Script:Dir 'Optimizador.ps1') }
function Guardar-Config { }
# Los carteles no se muestran (bloquearían la prueba): se anotan
$Script:MedAvisos = [System.Collections.ArrayList]::new()
function Aviso { param([string]$Mensaje, [string]$Icono = 'Information') [void]$Script:MedAvisos.Add($Mensaje) }
function Confirmar { param([string]$Mensaje, [string]$Titulo = 'Chauri Tune', [string]$Si = 'Sí', [string]$No = 'No') [void]$Script:MedAvisos.Add('CONFIRMAR: ' + $Mensaje); return $false }
function Med-Guardar { try { ($Script:MedRes | ConvertTo-Json -Depth 6) | Set-Content -LiteralPath (Join-Path $Script:MedDir 'resultado.json') -Encoding UTF8 } catch { } }
function Med-Firma { param($R) return ('{0}|{1}/{2}|{3}' -f $R.E, $R.Ok, $R.Tot, (@($R.Faltan) -join ' ¦ ')) }

function Medir-Todo {
    try {
        # Espera a que termine lo que la copia hace de fondo al abrir (tarjetas, revisión de estado)
        $lim = (Get-Date).AddSeconds(60)
        while ((((Test-Path variable:Script:AjustesListos) -and -not $Script:AjustesListos) -or ((Test-Path variable:Script:PostShowListo) -and -not $Script:PostShowListo)) -and (Get-Date) -lt $lim) {
            [System.Windows.Threading.Dispatcher]::CurrentDispatcher.Invoke([Action]{ }, [System.Windows.Threading.DispatcherPriority]::ApplicationIdle); Start-Sleep -Milliseconds 10
        }
        $alAbrir = @{}; foreach ($k in @($Script:EstadoAj.Keys)) { $alAbrir[$k] = [string]$Script:EstadoAj[$k] }
        $Script:MedRes['Estados calculados al abrir'] = $alAbrir.Count

        # El catálogo completo (todos, también los que esta PC no muestra), armado otra vez desde la copia
        $tc = [IO.File]::ReadAllText((Join-Path $Script:MedDir 'ChauriTune.ps1'))
        $i0 = $tc.IndexOf("`r`n`$Script:Ajustes = @(`r`n")
        $i1 = $tc.IndexOf('# En Windows 10 se ocultan los ajustes de funciones que solo existen en Windows 11')
        if ($i0 -lt 0 -or $i1 -lt $i0) { throw 'no se encontró el catálogo en la copia' }
        $guard = $Script:Ajustes
        . ([scriptblock]::Create($tc.Substring($i0, $i1 - $i0)))
        $todos = @($Script:Ajustes)
        $Script:Ajustes = $guard
        $Script:MedRes['Catálogo completo'] = @($todos).Count
        $Script:MedRes['Ajustes que muestra esta PC'] = @($guard).Count

        # 1) Ajuste por ajuste, con el mismo contexto: lectura en lote contra lectura de referencia
        $Script:YaParalelo = @{}
        $ctx = Contexto-Estado
        $lote = @{}; $ref = @{}; $err = [System.Collections.ArrayList]::new()
        $Script:Ajustes = $todos
        try {
            $Script:LecturasEstado = Lecturas-Estado
            $Script:MedRes['Lecturas en lote (acciones de registro y servicios)'] = $Script:LecturasEstado.Count
            try { foreach ($a in $todos) { try { $lote[$a.Id] = Med-Firma (Evaluar-Ajuste $a $ctx) } catch { [void]$err.Add(('{0} (lote): {1}' -f $a.Id, $_.Exception.Message)) } } } finally { $Script:LecturasEstado = $null }
            foreach ($a in $todos) { try { $ref[$a.Id] = Med-Firma (Evaluar-Ajuste $a $ctx) } catch { [void]$err.Add(('{0} (referencia): {1}' -f $a.Id, $_.Exception.Message)) } }
        } finally { $Script:Ajustes = $guard }
        $dif = @($todos | Where-Object { $lote[$_.Id] -cne $ref[$_.Id] } | ForEach-Object { '{0}: referencia [{1}] en lote [{2}]' -f $_.Id, $ref[$_.Id], $lote[$_.Id] })
        $Script:MedRes['Ajuste por ajuste: comparados'] = @($todos).Count
        $Script:MedRes['Ajuste por ajuste: diferencias'] = $dif.Count
        if ($dif.Count) { $Script:MedRes['Ajuste por ajuste: detalle'] = $dif }
        $Script:MedRes['Errores al evaluar'] = $err.Count
        if ($err.Count) { $Script:MedRes['Errores: detalle'] = @($err) }
        Med-Guardar

        # 2) La revisión completa (la que usa la ventana) y 3) lo que calculó el arranque, contra la referencia
        $refE = @{}; foreach ($k in $ref.Keys) { $refE[$k] = ($ref[$k] -split '\|')[0] }
        # La revisión completa resuelve los grupos excluyentes (efectos visuales, planes, DNS...): si uno está en efecto,
        # los demás que están "en parte" pasan a "no"; si ninguno, queda solo el más completo. Lo mismo con la referencia.
        $propR = @{}
        foreach ($k in $ref.Keys) { $ot = (($ref[$k] -split '\|')[1]) -split '/'; $propR[$k] = $(if ([int]$ot[1] -gt 0) { [double]$ot[0] / [double]$ot[1] } else { 0 }) }
        $vista = @{}; foreach ($a in $guard) { $vista[$a.Id] = $refE[$a.Id] }
        foreach ($gx in $Script:Excluyentes) {
            $miembros = @($gx.Ids | Where-Object { $vista.ContainsKey($_) })
            $enEfecto = @($miembros | Where-Object { $vista[$_] -eq 'si' })
            $parciales = @($miembros | Where-Object { $vista[$_] -eq 'parcial' })
            if ($parciales.Count -eq 0) { continue }
            $queda = $(if ($enEfecto.Count -gt 0) { $null } else { @($parciales | Sort-Object { -[double]$propR[$_] })[0] })
            foreach ($i in $parciales) { if ($i -ne $queda) { $vista[$i] = 'no' } }
        }
        foreach ($k in @($vista.Keys)) { $refE[$k] = $vista[$k] }
        Evaluar-Estados
        $est = @{}; foreach ($k in @($Script:EstadoAj.Keys)) { $est[$k] = [string]$Script:EstadoAj[$k] }
        $d2 = @($guard | Where-Object { $est[$_.Id] -cne $refE[$_.Id] } | ForEach-Object { '{0}: referencia {1} revisión {2}' -f $_.Id, $refE[$_.Id], $est[$_.Id] })
        $Script:MedRes['Revisión completa: comparados'] = @($guard).Count
        $Script:MedRes['Revisión completa: diferencias'] = $d2.Count
        if ($d2.Count) { $Script:MedRes['Revisión completa: detalle'] = $d2 }
        $d3 = @($guard | Where-Object { $alAbrir.ContainsKey($_.Id) -and $alAbrir[$_.Id] -cne $refE[$_.Id] } | ForEach-Object { '{0}: referencia {1} al abrir {2}' -f $_.Id, $refE[$_.Id], $alAbrir[$_.Id] })
        $Script:MedRes['Al abrir: diferencias'] = $d3.Count
        if ($d3.Count) { $Script:MedRes['Al abrir: detalle'] = $d3 }
        $Script:MedRes['Estados por ajuste (referencia)'] = (@($refE.Keys | Sort-Object | ForEach-Object { '{0}={1}' -f $_, $refE[$_] }) -join ' ')
        $Script:MedRes['Resumen de estados'] = ((@($refE.Values) | Group-Object | Sort-Object Name | ForEach-Object { '{0}={1}' -f $_.Name, $_.Count }) -join ' · ')
        $Script:MedRes['Avisos que habría mostrado'] = $Script:MedAvisos.Count
    } catch { $Script:MedRes['ERROR'] = ('{0} (línea {1})' -f $_.Exception.Message, $_.InvocationInfo.ScriptLineNumber) }
    Med-Guardar
    try { Set-Content -LiteralPath (Join-Path $Script:MedDir 'reposo.flag') -Value '1' } catch { }
}
