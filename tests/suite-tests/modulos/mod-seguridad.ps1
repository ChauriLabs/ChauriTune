# Módulo de Test-SeguridadTarjetas.ps1. Se carga DENTRO de una copia en simulación (la abre Iniciar-CopiaAislada).
# Sirve para la versión en español y para la inglesa (las insignias dicen "en efecto" / "active" y "en parte" / "partial").
# Las funciones que leen las tarjetas de Ajustes (26 sin cambiar de pestaña y 3 que abren Ajustes) tienen que funcionar
# sin errores y dar lo mismo con el relleno de tarjetas a mitad de camino que con todo completo.
# MED_DISPARO = 'ctrlk' (por defecto) o 'asistente': qué completa las tarjetas a mitad de camino.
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
# Los carteles no se muestran (bloquearían la prueba): se anotan
$Script:MedAvisos = [System.Collections.ArrayList]::new()
function Aviso { param([string]$Mensaje, [string]$Icono = 'Information') [void]$Script:MedAvisos.Add($Mensaje) }
function Confirmar { param([string]$Mensaje, [string]$Titulo = 'Chauri Tune', [string]$Si = 'Sí', [string]$No = 'No') [void]$Script:MedAvisos.Add('CONFIRMAR: ' + $Mensaje); return $false }
function Med-Guardar { try { ($Script:MedRes | ConvertTo-Json -Depth 6) | Set-Content -LiteralPath (Join-Path $Script:MedDir 'resultado.json') -Encoding UTF8 } catch { } }
function Med-Esperar { param([string]$P = 'Input') [System.Windows.Threading.Dispatcher]::CurrentDispatcher.Invoke([Action]{ }, [System.Windows.Threading.DispatcherPriority]$P) }

# --- Enganche: las pruebas de la fase 1 corren con el primer tramo de tarjetas completo y el resto pausado ---
$Script:MedPausa = $false
$Script:MedOrigRellenar = ${function:Rellenar-Ajustes}
$Script:MedOrigPostShow = ${function:Iniciar-PostShow}
function Rellenar-Ajustes {
    if ($Script:MedPausa) { [void]$Script:Ventana.Dispatcher.BeginInvoke([System.Windows.Threading.DispatcherPriority]::ApplicationIdle, [Action]{ Rellenar-Ajustes }); return }
    & $Script:MedOrigRellenar
}
function Iniciar-PostShow {
    Iniciar-RellenoAjustes
    [void]$Script:Ventana.Dispatcher.BeginInvoke([System.Windows.Threading.DispatcherPriority]::Background, [Action]{
        try { Med-Fase1 } catch { $Script:MedRes['Fase 1: ERROR'] = $_.Exception.Message }
        & $Script:MedOrigPostShow
    })
}

# --- Foto del estado que leen y escriben esas funciones ---
function Med-Foto {
    param($Ret = '')
    $c = $Script:Ctl
    $mk = @($Script:Ajustes | Where-Object { $Script:CbAjustes[$_.Id].IsChecked -eq $true } | ForEach-Object { $_.Id }) -join ','
    $vis = @($Script:FiltroAj | Where-Object { $_.Cb.Visibility -eq [System.Windows.Visibility]::Visible } | ForEach-Object { $_.Id }) -join ','
    $hv = @($Script:HdrAj.Keys | Sort-Object | Where-Object { @($Script:HdrAj[$_])[0].Visibility -eq [System.Windows.Visibility]::Visible }) -join ','
    $txt = '{0} | {1} | {2} | {3} | {4} | {5}' -f $c.TxtContador.Text, $c.RbEstTodos.Content, $c.RbEstEfecto.Content, $c.RbEstParte.Content, $c.RbEstSin.Content, $c.RbEstMarcados.Content
    return ('marcados[{0}] visibles[{1}] grupos[{2}] textos[{3}] devuelve[{4}] avisos[{5}]' -f $mk, $vis, $hv, $txt, $Ret, ($Script:MedAvisos -join ' / '))
}
function Med-Limpiar {
    foreach ($a in $Script:Ajustes) { $Script:CbAjustes[$a.Id].IsChecked = $false }
    $c = $Script:Ctl
    $c.ChkSoloPerf.IsChecked = $false; $c.ChkSoloRec.IsChecked = $false; $c.RbEstTodos.IsChecked = $true
    $c.TxtBuscarAj.Text = ''
    Aplicar-FiltroAj; Actualizar-Contador
    [void]$Script:MedAvisos.Clear()
    $Script:MedErr0 = $Script:ErroresLog
}
function Med-Prueba {
    param([System.Collections.Specialized.OrderedDictionary]$F, [string]$Nombre, [scriptblock]$B)
    Med-Limpiar
    try {
        $ret = (@(& $B) | ForEach-Object { [string]$_ }) -join ','
        $F[$Nombre] = Med-Foto $ret
        if ($Script:ErroresLog -gt $Script:MedErr0) { $F[$Nombre] += ' ERRORES-EN-EL-REGISTRO:' + ($Script:ErroresLog - $Script:MedErr0) }
    } catch { $F[$Nombre] = ('EXCEPCIÓN: {0} (línea {1})' -f $_.Exception.Message, $_.InvocationInfo.ScriptLineNumber) }
}
# Importar-PerfilCompleto tal cual, salvo el diálogo de elegir archivo
$Script:MedArchivoPerfil = $null
$txImp = (Get-Command Importar-PerfilCompleto).ScriptBlock.ToString()
foreach ($par in @(
    @("`$dlg = New-Object Microsoft.Win32.OpenFileDialog", "`$dlg = @{ FileName = `$Script:MedArchivoPerfil }"),
    @("`$dlg.Filter = 'Perfil de Chauri Tune (*.json)|*.json'", ''),
    @("`$dlg.Title = 'Elegí el archivo perfil-optimizador.json'", ''),
    @("if (-not `$dlg.ShowDialog()) { return }", ''))) {
    if (-not $txImp.Contains($par[0])) { $Script:MedRes['Importar sin diálogo: no se pudo preparar'] = $par[0] }
    $txImp = $txImp.Replace($par[0], $par[1])
}
. ([scriptblock]::Create("function script:Med-ImportarSinDialogo {`r`n$txImp`r`n}"))

# Las pruebas que no cambian de pestaña (se pueden hacer con tarjetas sin completar)
function Med-Pruebas {
    $f = [ordered]@{}
    $g0 = [string]$Script:Ajustes[0].Grupo
    $ids10 = @($Script:Ajustes | Select-Object -First 10 | ForEach-Object { $_.Id })
    Med-Prueba $f 'Seleccion-Actual (tras perfil gaming)' { Marcar-Perfil 'gaming'; (Seleccion-Actual).Ajustes }
    foreach ($pf in 'basico', 'gaming', 'produccion', 'trabajo', 'minimo', 'nada') { Med-Prueba $f ('Marcar-Perfil ' + $pf) ([scriptblock]::Create("Marcar-Perfil '$pf'")) }
    Med-Prueba $f 'Resolver-Excluyentes (con todo marcado)' { foreach ($a in $Script:Ajustes) { $Script:CbAjustes[$a.Id].IsChecked = $true }; Resolver-Excluyentes; Actualizar-Contador }
    Med-Prueba $f 'Marcar-Recomendados (todos)' { Marcar-Recomendados }
    Med-Prueba $f 'Marcar-Recomendados (un grupo)' ([scriptblock]::Create("Marcar-Recomendados '$($g0.Replace("'", "''"))'"))
    Med-Prueba $f 'Marcar-RecomendadosInicio' { Marcar-RecomendadosInicio -Silencioso }
    Med-Prueba $f 'Marcar-Activos' { Marcar-Activos }
    Med-Prueba $f 'Marcar-Parciales' { Marcar-Parciales }
    Med-Prueba $f 'Aplicar-PerfilPropio' ([scriptblock]::Create("Aplicar-PerfilPropio @{ Nombre = 'Prueba'; Ajustes = @('$($ids10 -join "','")', 'no-existe'); Programas = @() }"))
    Med-Prueba $f 'Avisos-Equipo (perfil gaming)' { Marcar-Perfil 'gaming'; @(Avisos-Equipo @($Script:Ajustes | Where-Object { $Script:CbAjustes[$_.Id].IsChecked -eq $true })).Count }
    Med-Prueba $f 'Actualizar-Contador y Contar-EstadosAj' { Marcar-Perfil 'trabajo'; Actualizar-Contador; Contar-EstadosAj }
    Med-Prueba $f 'Filtro: buscar "telemetr"' { $Script:Ctl.TxtBuscarAj.Text = 'telemetr'; Aplicar-FiltroAj }
    Med-Prueba $f 'Filtro: solo rendimiento' { $Script:Ctl.ChkSoloPerf.IsChecked = $true; Aplicar-FiltroAj }
    Med-Prueba $f 'Filtro: solo recomendados' { $Script:Ctl.ChkSoloRec.IsChecked = $true; Aplicar-FiltroAj }
    Med-Prueba $f 'Filtro: en efecto' { $Script:Ctl.RbEstEfecto.IsChecked = $true; Aplicar-FiltroAj }
    Med-Prueba $f 'Filtro: en parte' { $Script:Ctl.RbEstParte.IsChecked = $true; Aplicar-FiltroAj }
    Med-Prueba $f 'Filtro: sin aplicar' { $Script:Ctl.RbEstSin.IsChecked = $true; Aplicar-FiltroAj }
    Med-Prueba $f 'Filtro: marcados por vos (tras perfil gaming)' { Marcar-Perfil 'gaming'; $Script:Ctl.RbEstMarcados.IsChecked = $true; Aplicar-FiltroAj }
    Med-Prueba $f 'Exportar-PerfilCompleto -Carpeta' {
        Marcar-Perfil 'gaming'
        $d = Join-Path $Script:MedDir ('exportado-' + $Script:MedFase); New-Item -ItemType Directory -Force $d | Out-Null
        Exportar-PerfilCompleto -Carpeta $d
        $Script:MedArchivoPerfil = Join-Path $d 'perfil-optimizador.json'
        $j = Get-Content -LiteralPath $Script:MedArchivoPerfil -Raw -Encoding UTF8 | ConvertFrom-Json
        ('marcados={0} en-efecto={1} juegos={2}' -f (@($j.AjustesMarcados) -join ';'), (@($j.AjustesEnEfecto) -join ';'), (@($j.Juegos) -join ';'))
    }
    Med-Prueba $f 'Importar-PerfilCompleto (sin el diálogo)' { Med-ImportarSinDialogo }
    Med-Prueba $f 'Refrescar-Estados' { Refrescar-Estados }
    return $f
}
# Las que cambian a la pestaña Ajustes (completan las tarjetas que falten antes de dibujarla)
function Med-PruebasPestana {
    $f = [ordered]@{}
    $ir0 = { $Script:Ctl.Tabs.SelectedIndex = 0 }
    Med-Prueba $f 'Asistente (lo que hace al cerrar el diálogo)' {
        & $ir0
        $m = Seleccion-Asistente @{ uso = 'gaming'; bt = 'no'; imp = 'no'; xbox = 'no'; clips = 'no'; copilot = 'no'; compartida = 'no'; remoto = 'no' }
        foreach ($a in $Script:Ajustes) { $Script:CbAjustes[$a.Id].IsChecked = $m.ContainsKey($a.Id) }
        Actualizar-Contador
        $Script:Ctl.Tabs.SelectedItem = $Script:Ctl.TabAjustes
        [string]$Script:Ctl.Tabs.SelectedItem.Tag
    }
    Med-Prueba $f 'Marcar-ParaJuegos' { & $ir0; Marcar-ParaJuegos; [string]$Script:Ctl.Tabs.SelectedItem.Tag }
    Med-Prueba $f 'Marcar-Perdidas (3 de prueba)' { & $ir0; $Script:Perdidas = @($Script:Ajustes | Select-Object -First 3); Marcar-Perdidas; [string]$Script:Ctl.Tabs.SelectedItem.Tag }
    & $ir0
    return $f
}
function Med-Tarjetas {
    # ¿Cada tarjeta completa y conectada a su casilla, insignia y "falta"? ¿Insignias de acuerdo al estado?
    $sinContenido = @($Script:FiltroAj | Where-Object { -not $_.Cb.Child }).Count
    $casillaOk = @($Script:FiltroAj | Where-Object { $_.Cb.Child -and $_.Cb.Child.Children[0] -eq $Script:CbAjustes[$_.Id] }).Count
    $si = @($Script:Ajustes | Where-Object { $Script:EstadoAj[$_.Id] -eq 'si' }).Count
    $par = @($Script:Ajustes | Where-Object { $Script:EstadoAj[$_.Id] -eq 'parcial' }).Count
    $bSi = @($Script:Ajustes | Where-Object { $b = $Script:Badges[$_.Id]; $b -and $b.Visibility -eq 'Visible' -and ($b.Text -like '*en efecto' -or ($b.Text -like '*active' -and $b.Text -notlike '*inactive')) }).Count
    $bPar = @($Script:Ajustes | Where-Object { $b = $Script:Badges[$_.Id]; $b -and $b.Visibility -eq 'Visible' -and ($b.Text -like '*en parte' -or $b.Text -like '*partial') }).Count
    return ('tarjetas {0} · sin contenido {1} · casilla correcta {2} · insignias {3} · faltas {4} · "en efecto" {5} de {6} · "en parte" {7} de {8}' -f @($Script:FiltroAj).Count, $sinContenido, $casillaOk, $Script:Badges.Count, $Script:FaltaTb.Count, $bSi, $si, $bPar, $par)
}

function Med-Fase1 {
    $Script:MedPausa = $true
    $r = [ordered]@{}
    try {
        $r['Pendientes al empezar (tarjetas sin completar)'] = $Script:AjPendientes.Count
        Armar-JuegosYGuia
        Evaluar-Estados
        $Script:MedEstado1 = @{}; foreach ($k in @($Script:EstadoAj.Keys)) { $Script:MedEstado1[$k] = [string]$Script:EstadoAj[$k] }
        $Script:MedFaltan1 = @{}; if ($Script:FaltanAj) { foreach ($k in @($Script:FaltanAj.Keys)) { $Script:MedFaltan1[$k] = @($Script:FaltanAj[$k]) } }
        $Script:MedResumen1 = $(if ($Script:ResumenEstado) { $Script:ResumenEstado.Clone() } else { $null })
        $r['Pendientes tras revisar el estado'] = $Script:AjPendientes.Count
        $Script:MedFase = 'mitad'
        $Script:MedS1 = Med-Pruebas
        $r['Pendientes tras las pruebas (no tienen que completarse solas)'] = $Script:AjPendientes.Count
        $r['Tarjetas a mitad de camino'] = Med-Tarjetas
        # Modo simple mientras se completan tarjetas: lo que se oculta en simple tiene que quedar oculto en las nuevas
        $m0 = $Script:Modo; $n0 = $Script:Detalles.Count
        Aplicar-Modo 'simple'
        for ($k = 0; $k -lt 20 -and $Script:AjPendientes.Count; $k++) { Completar-TarjetaAjuste ($Script:AjPendientes.Dequeue()) }
        $nuevos = @(for ($k = $n0; $k -lt $Script:Detalles.Count; $k++) { $Script:Detalles[$k] })
        $r['Modo simple: detalles de 20 tarjetas nuevas (ocultos / total)'] = ('{0} / {1}' -f @($nuevos | Where-Object { $_.Visibility -eq [System.Windows.Visibility]::Collapsed }).Count, $nuevos.Count)
        Aplicar-Modo 'avanzado'
        $r['Modo avanzado: detalles visibles / total'] = ('{0} / {1}' -f @($Script:Detalles | Where-Object { $_.Visibility -eq [System.Windows.Visibility]::Visible }).Count, $Script:Detalles.Count)
        Aplicar-Modo $(if ($m0) { $m0 } else { 'avanzado' })
        # Disparo: algo que necesita las tarjetas antes de que termine el relleno de fondo
        $pend = @($Script:FiltroAj | Where-Object { -not $_.Cb.Child })
        $r['Disparo: pendientes antes'] = $pend.Count
        $Script:Ctl.Tabs.SelectedIndex = 0
        $sw = [Diagnostics.Stopwatch]::StartNew()
        if ($env:MED_DISPARO -eq 'asistente') {
            $Script:MedS1Pestana = Med-PruebasPestana
            $r['Disparo'] = 'asistente (cambia a la pestaña Ajustes)'
        } else {
            $obj = $pend[[int]($pend.Count / 2)]
            $aj = @($Script:Ajustes | Where-Object { $_.Id -eq $obj.Id })[0]
            Ir-ResultadoBusqueda @{ Tab = 'Ajustes'; Aj = $aj.Id; T = [string]$aj.Nombre }
            $r['Disparo'] = ('Ctrl+K a "{0}" ({1}), sin completar' -f $aj.Nombre, $aj.Id)
            $r['Ctrl+K: pestaña abierta'] = [string]$Script:Ctl.Tabs.SelectedItem.Tag
            $r['Ctrl+K: texto en el buscador'] = $Script:Ctl.TxtBuscarAj.Text
            $r['Ctrl+K: la tarjeta buscada quedó completa'] = [bool]$obj.Cb.Child
            Aplicar-FiltroAj
            $r['Ctrl+K: la tarjeta buscada se ve tras filtrar'] = ($obj.Cb.Visibility -eq [System.Windows.Visibility]::Visible)
            Med-Esperar 'ContextIdle'
            $Script:MedS1Pestana = Med-PruebasPestana
        }
        $r['Disparo: ms hasta tener todo'] = [math]::Round($sw.Elapsed.TotalMilliseconds)
        $r['Disparo: todas listas'] = [bool]$Script:AjustesListos
        $r['Tarjetas tras el disparo'] = Med-Tarjetas
    } catch { $r['ERROR'] = ('{0} (línea {1})' -f $_.Exception.Message, $_.InvocationInfo.ScriptLineNumber) }
    $Script:MedPausa = $false
    $Script:MedRes['Fase 1: a mitad del relleno'] = $r
    Med-Guardar
}

function Med-Comparar {
    param($A, $B, [string]$Titulo)
    $dif = @()
    foreach ($k in $A.Keys) { if ([string]$A[$k] -cne [string]$B[$k]) { $dif += ('{0}: mitad [{1}] · completo [{2}]' -f $k, $A[$k], $B[$k]) } }
    $Script:MedRes[$Titulo + ': comparadas'] = $A.Count
    $Script:MedRes[$Titulo + ': diferencias'] = $dif.Count
    if ($dif.Count) { $Script:MedRes[$Titulo + ': detalle'] = $dif }
    $err = @($B.Keys | Where-Object { [string]$B[$_] -like 'EXCEPCIÓN*' -or [string]$B[$_] -like '*ERRORES-EN-EL-REGISTRO*' -or [string]$A[$_] -like 'EXCEPCIÓN*' -or [string]$A[$_] -like '*ERRORES-EN-EL-REGISTRO*' })
    $Script:MedRes[$Titulo + ': con excepción o error'] = $err.Count
    if ($err.Count) { $Script:MedRes[$Titulo + ': errores'] = @($err | ForEach-Object { '{0}: {1} / {2}' -f $_, $A[$_], $B[$_] }) }
}

function Medir-Todo {
    try {
        $lim = (Get-Date).AddSeconds(30)
        while ((((Test-Path variable:Script:AjustesListos) -and -not $Script:AjustesListos) -or ((Test-Path variable:Script:PostShowListo) -and -not $Script:PostShowListo)) -and (Get-Date) -lt $lim) {
            Med-Esperar 'ApplicationIdle'; Start-Sleep -Milliseconds 10
        }
        $Script:MedFase = 'completo'
        # Si el estado real de la PC cambió entre la revisión de la fase 1 y la del arranque (una tarea de Windows, una
        # consulta que tardó), se anota y se compara con el mismo estado: lo que se prueba es el armado de las tarjetas.
        $camb = @(@($Script:MedEstado1.Keys) | Where-Object { [string]$Script:EstadoAj[$_] -cne $Script:MedEstado1[$_] } | ForEach-Object { '{0}: {1} -> {2}' -f $_, $Script:MedEstado1[$_], $Script:EstadoAj[$_] })
        $Script:MedRes['Estados que cambiaron en la PC durante la prueba'] = $camb.Count
        if ($camb.Count) {
            $Script:MedRes['Estados que cambiaron: detalle'] = $camb
            $eq = @{}; foreach ($k in @($Script:MedEstado1.Keys)) { $eq[$k] = $Script:MedEstado1[$k] }; $Script:EstadoAj = $eq
            $fq = @{}; foreach ($k in @($Script:MedFaltan1.Keys)) { $fq[$k] = @($Script:MedFaltan1[$k]) }; $Script:FaltanAj = $fq
            if ($Script:MedResumen1) { $Script:ResumenEstado = $Script:MedResumen1.Clone() }
            try { Refrescar-Estados } catch { }
        }
        $S2 = Med-Pruebas
        Med-Comparar $Script:MedS1 $S2 'Funciones sin cambio de pestaña (mitad contra completo)'
        $S2p = Med-PruebasPestana
        Med-Comparar $Script:MedS1Pestana $S2p 'Funciones que abren Ajustes (con el disparo contra completo)'
        $Script:MedRes['Tarjetas con todo completo'] = Med-Tarjetas
        # Lo que Poner-IconosVentana haría dentro de las tarjetas (antes recorría las tarjetas completas al abrir)
        $nIc = 0
        foreach ($i in $Script:FiltroAj) {
            $pila = [System.Collections.Stack]::new(); $pila.Push($i.Cb)
            while ($pila.Count) {
                $n = $pila.Pop()
                if ($n -is [System.Windows.Controls.Button]) { if ($n.Uid -ne 'sinicono') { $nIc++ }; continue }
                if ($n -is [System.Windows.Controls.TextBlock]) { if ($n.FontSize -ge 15.5 -and $n.FontSize -le 17.5 -and $n.FontWeight -eq [System.Windows.FontWeights]::SemiBold -and $n.Text) { $nIc++ }; continue }
                foreach ($h in [System.Windows.LogicalTreeHelper]::GetChildren($n)) { if ($h -is [System.Windows.DependencyObject]) { $pila.Push($h) } }
            }
        }
        $Script:MedRes['Elementos de las tarjetas que Poner-IconosVentana tocaría (tiene que ser 0)'] = $nIc
        # "Ver qué cambia" de una tarjeta completada en segundo plano
        try { $ex = @($Script:Detalles | Where-Object { $_ -is [System.Windows.Controls.Expander] })[-1]; $ex.IsExpanded = $true; $Script:MedRes['"Ver qué cambia" se abre'] = [bool]$ex.Content; $ex.IsExpanded = $false } catch { $Script:MedRes['"Ver qué cambia" se abre'] = 'error: ' + $_.Exception.Message }
        # Modo simple / avanzado con todo completo
        $m0 = $Script:Modo
        Aplicar-Modo 'simple'; $s = @($Script:Detalles | Where-Object { $_.Visibility -ne [System.Windows.Visibility]::Collapsed }).Count
        Aplicar-Modo 'avanzado'; $v = @($Script:Detalles | Where-Object { $_.Visibility -ne [System.Windows.Visibility]::Visible }).Count
        Aplicar-Modo $(if ($m0) { $m0 } else { 'avanzado' })
        $Script:MedRes['Modo simple / avanzado: detalles que no siguieron el modo (tiene que ser 0 / 0)'] = ('{0} / {1}' -f $s, $v)
        # La parte de la autoprueba que lee tarjetas (sin los pasos que aplican en simulación ni el informe en el Escritorio)
        $res = [System.Collections.ArrayList]::new(); $Script:ErroresLog = 0
        $paso = { param([string]$Nombre, [scriptblock]$Bloque) $sw = [Diagnostics.Stopwatch]::StartNew(); $antes = $Script:ErroresLog; try { $det = & $Bloque; [void]$res.Add(('[{0}] {1} ({2} ms) · {3}' -f $(if ($Script:ErroresLog -gt $antes) { 'AVISO' } else { 'OK' }), $Nombre, $sw.ElapsedMilliseconds, $det)) } catch { [void]$res.Add(('[ERROR] {0} · {1} (línea {2})' -f $Nombre, $_.Exception.Message, $_.InvocationInfo.ScriptLineNumber)) } }
        $selPrevia = @{}; foreach ($a in $Script:Ajustes) { $selPrevia[$a.Id] = ($Script:CbAjustes[$a.Id].IsChecked -eq $true) }
        & $paso ('Revisar el estado de los {0} ajustes' -f $Script:Ajustes.Count) { Evaluar-Estados; $c = @{}; foreach ($a in $Script:Ajustes) { $e = [string]$Script:EstadoAj[$a.Id]; if (-not $e) { $e = '?' }; $c[$e] = 1 + [int]$c[$e] }; (($c.GetEnumerator() | Sort-Object Name | ForEach-Object { '{0}={1}' -f $_.Name, $_.Value }) -join ', ') }
        & $paso 'Texto "Ver qué cambia" de cada ajuste' { foreach ($a in $Script:Ajustes) { [void](Texto-Acciones $a) }; ('{0} ajustes' -f $Script:Ajustes.Count) }
        & $paso 'Perfiles' { foreach ($p in 'basico', 'gaming', 'produccion', 'trabajo', 'minimo', 'nada') { Marcar-Perfil $p }; 'ok' }
        & $paso 'Íconos (botones y títulos)' { Poner-IconosVentana; 'ok' }
        & $paso 'Modo simple y avanzado' { $m0 = $Script:Modo; Aplicar-Modo 'simple'; $vs = @($Script:Ctl.Tabs.Items | Where-Object { $_.Visibility -eq 'Visible' }).Count; Aplicar-Modo 'avanzado'; $va = @($Script:Ctl.Tabs.Items | Where-Object { $_.Visibility -eq 'Visible' }).Count; Aplicar-Modo $(if ($m0) { $m0 } else { 'avanzado' }); ('simple: {0} pestañas, avanzado: {1}' -f $vs, $va) }
        & $paso 'Glosario y "¿Es seguro?"' { $n = 0; foreach ($a in $Script:Ajustes) { [void](Texto-Seguridad $a (Recom-Ajuste $a)); if (@(Glosario-De ($a.Nombre + ' ' + $a.Desc)).Count) { $n++ } }; ('{0} ajustes con palabras explicadas' -f $n) }
        & $paso 'Última optimización y problemas posteriores' { Cargar-Ultima; $p = @(Problemas-DesdeUltima); $(if ($Script:Ultima) { ('{0} ajustes del {1:dd/MM}, {2} problemas después' -f $Script:Ultima.Ids.Count, $Script:Ultima.Fecha, $p.Count) } else { 'sin optimización reciente' }) }
        & $paso 'Programas nuevos en el inicio' { ('{0} programas de inicio, {1} nuevos' -f @(Firma-Inicio).Count, @(Revisar-InicioNuevo -SoloContar).Count) }
        foreach ($a in $Script:Ajustes) { $Script:CbAjustes[$a.Id].IsChecked = $selPrevia[$a.Id] }
        Actualizar-Contador
        $Script:MedRes['Autoprueba (pasos que leen tarjetas)'] = @($res)
        $Script:MedRes['Avisos anotados en total'] = $Script:MedAvisos.Count
    } catch { $Script:MedRes['ERROR'] = ('{0} (línea {1})' -f $_.Exception.Message, $_.InvocationInfo.ScriptLineNumber) }
    Med-Guardar
    try { Set-Content -LiteralPath (Join-Path $Script:MedDir 'reposo.flag') -Value '1' } catch { }
}
