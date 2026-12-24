# Casos hostiles contra las funciones reales de ChauriTune.ps1 (español o inglés), sacadas por AST: nunca toca el registro, los
# servicios, las tareas, los planes de energía ni la red de esta PC. Todo lo que cambia algo está simulado, y lo único que
# escribe de verdad son archivos en una carpeta temporal propia, que borra al terminar.
#   1. Archivos de datos: corte de luz a mitad de un guardado, archivo tomado por otro programa, dos procesos a la vez.
#   2. Motor: sin respaldo no hay cambio; lo que Windows rechaza no queda anotado; lo que no se pudo deshacer sigue anotado.
#   3. Corte de luz: en el instante de cada cambio de todo el catálogo, su valor original ya está en el disco.
#   4. Valores compartidos: banderas de Layers, preferencia de GPU y opciones de DirectX de otros programas.
#   5. Planes de energía con un powercfg que falla.
#   6. Modo rescate: Programador detenido (Modo seguro), respaldo tomado o dañado, y lo que dice al terminar.
#   7. PATH y proxy: las variables %...% y el tipo del valor quedan como estaban; discos desconectados, comillas y duplicados.
#   8. Rutas con [corchetes] y otros caracteres con doble sentido.
#   9. Programas de Windows: siempre los de System32, nunca uno puesto en la carpeta; los tres .bat, el pedido de permisos y la copia instalada.
#  10. Windows recortado o dañado: la app entera sin WMI, sin Registro de eventos y sin sus módulos. (*)
#  11. Lecturas rápidas del arranque: lo mismo que dan los comandos de Windows que reemplazan.
#  12. Win32: archivos en uso, brillo que no frena la ventana, íconos, y objetos GDI/User tras varias vueltas de la app. (*)
#  13. El código entero: trampas de PowerShell 5.1, nombres internos iguales en los dos idiomas, y la web.
#  14. Tareas y pestañas: clics mientras algo se está cargando, servicios lentos, partidas, y lo que se ofrece restaurar.
#  15. Modo simulación: ninguna tarea, servicio ni ajuste de Windows se toca, tampoco si ya estaba puesto por la app; y la barrera que
#      protege a esta PC de las copias de prueba tapa todos los comandos que la app usa y no se puede pisar.
#  16. Energía según el equipo: qué procesador es, qué se cambia enchufada y con batería en cada uno, un solo plan, ida y vuelta con la
#      partida y el modo juego fijo, y el deshacer exacto. Con un powercfg inventado: los planes de esta PC no se tocan.
#  17. Sonido: formatos buenos y malos, dispositivos de formato fijo, sin salida o que fallan a mitad de camino, y volver exacto. Con un
#      dispositivo inventado que cuenta lo que entrega: las salidas de esta PC no se tocan. Y la etiqueta (probar) de cada solución.
#  18. Íconos: los siete tamaños, el contraste sobre una barra clara y una oscura en todos los temas, nada sin soltar, y los accesos
#      directos de una versión anterior que pasan al ícono nuevo (en una carpeta propia: los del Escritorio no se tocan).
# (*) Abren una copia aislada de la app: en simulación, con sus propios datos, fuera de la pantalla y sin tomar el foco. Antes y
#     después se lee lo que la app podría cambiar de esta PC, y tiene que estar igual.
# Uso: powershell -NoProfile -ExecutionPolicy Bypass -File Test-RedTeam.ps1 [-Script ruta\ChauriTune.ps1] [-Ingles ruta] [-Solo 1,3]
#   -Ingles   prueba también ese script, a la vez, y compara los nombres internos de los dos
#   -DeAUna   todo en un solo proceso, una parte después de la otra (en una PC modesta)
#   -Bats     carpeta con los .bat que se prueban (si no, los que están al lado del script)
# Devuelve 0 si todo da bien y 1 si algo falla.
param([string]$Script = '', [string]$Solo = '', [string]$Ingles = '', [string]$Bats = '', [switch]$DeAUna, [switch]$Conservar)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'Comun-Suite.ps1')
if (-not $Script) { $Script = Join-Path (Raiz-Proyecto) 'ChauriTune.ps1' }
$Script = (Resolve-Path -LiteralPath $Script).Path
if ($Ingles) { $Ingles = (Resolve-Path -LiteralPath $Ingles).Path }
$Script:RutaProbada = $Script
$Script:Conservar = [bool]$Conservar
$Script:Etiq = $(if ([IO.Path]::GetFileName($Script) -like '*-en.ps1') { 'redteam-en' } else { 'redteam' })
$Script:TextoProbado = [IO.File]::ReadAllText($Script)
$Script:CarpetaBats = $(if ($Bats) { $Bats } elseif ([IO.File]::Exists((Join-Path (Split-Path $Script) 'Iniciar-ChauriTune.bat'))) { Split-Path $Script } else { Raiz-Proyecto })
$Script:SoyAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
$Script:Fallas = 0
$Script:SoloPartes = @($Solo -split '[,; ]+' | Where-Object { $_ })
$Script:Corridas = 0
$Script:SiempreSimulados = @()
function Parte([string]$NumParte, [string]$Titulo, [scriptblock]$Bloque) {
    if ($Script:SoloPartes.Count -gt 0 -and $Script:SoloPartes -notcontains $NumParte) { return }
    $Script:Corridas++
    Write-Host ('{0}. {1}' -f $NumParte, $Titulo)
    $relojParte = [Diagnostics.Stopwatch]::StartNew()
    # Si a esta altura faltara la versión simulada de un comando que cambia Windows, se corta acá: nunca se llega al de verdad
    $sueltos = @($Script:SiempreSimulados | Where-Object { (Get-Command $_ -ErrorAction SilentlyContinue).CommandType -ne 'Function' })
    if ($sueltos.Count) { Escribir-Falla ('la parte {0} no corrió: sin simular {1}' -f $NumParte, ($sueltos -join ', ')); return }
    # Al terminar, las variables y las funciones del guion vuelven a como estaban: así da lo mismo correr una parte sola que después
    # de las demás (un "Remove-Item function:" de más, por ejemplo, borraría la versión simulada que usan todas)
    $fotoVar = @{}; $fotoTabla = @{}; $fotoFn = @{}
    foreach ($x in @(Get-ChildItem function:)) { $fotoFn[$x.Name] = $x.ScriptBlock }
    foreach ($v in @(Get-Variable -Scope Script)) { $fotoVar[$v.Name] = $v.Value; if ($v.Value -is [hashtable]) { $fotoTabla[$v.Name] = $v.Value.Clone() } }
    try { & $Bloque } catch { Escribir-Falla ('la parte {0} se cortó: {1} (línea {2})' -f $NumParte, $_.Exception.Message, $_.InvocationInfo.ScriptLineNumber) }
    foreach ($v in @(Get-Variable -Scope Script)) {
        if ($v.Name -in 'Fallas', 'Corridas', 'SiempreSimulados') { continue }
        if (-not $fotoVar.ContainsKey($v.Name)) { Remove-Variable -Name $v.Name -Scope Script -Force -ErrorAction SilentlyContinue; continue }
        if (-not [object]::ReferenceEquals($v.Value, $fotoVar[$v.Name])) { try { $v.Value = $fotoVar[$v.Name] } catch { } }
        if ($fotoTabla.ContainsKey($v.Name)) { $v.Value.Clear(); foreach ($k in $fotoTabla[$v.Name].Keys) { $v.Value[$k] = $fotoTabla[$v.Name][$k] } }
    }
    $ahora = @{}; foreach ($x in @(Get-ChildItem function:)) { $ahora[$x.Name] = $x.ScriptBlock }
    foreach ($k in $fotoFn.Keys) { if (-not [object]::ReferenceEquals($ahora[$k], $fotoFn[$k])) { if ($env:CT_VER_FUNCIONES) { Write-Host "  [repuesta: $k]" }; Set-Item -Path ('function:script:' + $k) -Value $fotoFn[$k] -Force } }
    Write-Host ('  ({0:N1} s)' -f $relojParte.Elapsed.TotalSeconds) -ForegroundColor DarkGray
}

# Las dos partes que abren la app entera (10 y 12) van cada una en su proceso, a la vez que las demás; con -Ingles, lo mismo con ese
# script. Cada proceso usa sus propias carpetas y sus propios nombres: no se pisan. La salida se muestra toda junta al terminar.
$hijos = [System.Collections.ArrayList]::new()
function Lanzar-Hijo([string]$Titulo, [string]$Ruta, [string]$Partes, [string]$CarpetaBat) {
    $q = { param($T) "'" + $T.Replace("'", "''") + "'" }
    $h = @{ T = $Titulo; Sal = (Join-Path $env:TEMP ('chauri-redteam-{0}-{1}{2}.txt' -f $PID, $hijos.Count, $env:CHAURI_SUITE)) }
    $orden = '[Console]::OutputEncoding = [Text.UTF8Encoding]::new(); & {0} -Script {1} -Solo {2} -DeAUna{3}; exit $LASTEXITCODE' -f (& $q $PSCommandPath), (& $q $Ruta), (& $q $Partes), $(if ($CarpetaBat) { ' -Bats ' + (& $q $CarpetaBat) })
    $h.P = Start-Process -FilePath "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe" -ArgumentList ('-NoProfile -ExecutionPolicy Bypass -Command "{0}"' -f $orden) -WindowStyle Hidden -PassThru -RedirectStandardOutput $h.Sal
    [void]$h.P.Handle      # sin esto, PowerShell 5.1 no guarda el código de salida
    [void]$hijos.Add($h)
}
if (-not $DeAUna -and -not $Script:SoloPartes.Count) {
    $lejos = '1,6,8,9,11,13'; $cerca = '2,3,4,5,7,14,15,16,17,18'      # dos mitades que tardan parecido
    if ($Ingles) {
        # Los .bat en inglés: los que están al lado de ese script, o en bat-en
        $bEn = @((Split-Path $Ingles), (Join-Path (Raiz-Proyecto) 'bat-en') | Where-Object { ($_ -ne (Split-Path $Script)) -and [IO.File]::Exists((Join-Path $_ 'Iniciar-ChauriTune.bat')) })[0]
        Lanzar-Hijo 'En inglés' $Ingles $lejos $bEn; Lanzar-Hijo 'En inglés, la otra mitad' $Ingles $cerca $bEn; Lanzar-Hijo 'En inglés, Windows recortado' $Ingles '10' ''; Lanzar-Hijo 'En inglés, Win32 y objetos GDI' $Ingles '12' ''
    }
    Lanzar-Hijo 'La otra mitad' $Script $cerca $Script:CarpetaBats; Lanzar-Hijo 'Windows recortado' $Script '10' ''; Lanzar-Hijo 'Win32 y objetos GDI' $Script '12' ''
    $Script:SoloPartes = @($lejos -split ',')
}

Write-Host ('Casos hostiles: ' + $Script)
Cargar-RegistroFalso
$tk = $null; $er = $null
$ast = [System.Management.Automation.Language.Parser]::ParseFile($Script, [ref]$tk, [ref]$er)
if ($er.Count) { Escribir-Falla ('el script no se puede leer: ' + $er[0].Message); exit 1 }
$Script:Defs = @{}
foreach ($f in $ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.FunctionDefinitionAst] }, $true)) { $Script:Defs[$f.Name] = $f.Extent.Text }
$Script:Asig = @{}
foreach ($a in $ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.AssignmentStatementAst] }, $true)) { $n = $a.Left.Extent.Text; if (-not $Script:Asig.ContainsKey($n)) { $Script:Asig[$n] = $a.Extent.Text } }
# Trae funciones o variables del script de verdad. Se usa con un punto adelante: . (Traer 'Una', 'Otra')
function Traer([string[]]$Nombres) {
    $t = foreach ($n in $Nombres) {
        $x = $(if ($n.StartsWith('$')) { $Script:Asig[$n] } else { $Script:Defs[$n] })
        if (-not $x) { throw ('el script ya no tiene ' + $n) }
        $x
    }
    return [scriptblock]::Create($t -join "`n")
}
# El C# de verdad (las funciones de solo lectura), para las partes que lo necesitan
function Traer-Nativo {
    if (-not $Script:CsNativo) { $Script:CsNativo = $ast.Find({ param($x) $x -is [System.Management.Automation.Language.AssignmentStatementAst] -and $x.Left.Extent.Text -eq '$Script:CodigoNativo' }, $true).Right.Expression.Value }
    if (-not ('Nativo.Recursos' -as [type])) { Add-Type -TypeDefinition $Script:CsNativo -IgnoreWarnings }
}
$Script:Log = [System.Collections.ArrayList]::new()
function Registrar { param([string]$Mensaje, [string]$Nivel = 'INFO') if ($Nivel -eq 'ERROR') { $Script:ErroresLog++ }; [void]$Script:Log.Add(('{0} {1}' -f $Nivel, $Mensaje)) }
function Seccion { }
function Actualizar-UI { }
function Con([string]$Nivel) { return @($Script:Log | Where-Object { $_ -like ($Nivel + ' *') }).Count }
$carp = Join-Path $env:TEMP ('chauri-redteam-{0}{1}' -f $PID, $env:CHAURI_SUITE)
[void][IO.Directory]::CreateDirectory($carp)
$Script:SidActual = ([Security.Principal.WindowsIdentity]::GetCurrent()).User.Value

# ------------------------------------------------------------------------------------------------ respaldo en disco
$fnDatos = @('Escribir-Atomico', 'Leer-TextoDatos', 'Es-ErrorDeAcceso', 'Leer-DatosJson', 'Sello-Archivo', 'Guardar-Respaldo', 'Vaciar-Respaldo', 'Tomar-LlaveRespaldo', 'Clave-Registro', 'Mi-Sid', 'Ruta-DeCuenta', 'Registros-DeJson', 'Sincronizar-Respaldo', 'Cargar-Respaldo', 'Duenios-Reg', 'Buscar-Resp', 'Agregar-Coduenio')
. (Traer $fnDatos)
$Script:Dir = $carp
$Script:RutaRespaldo = Join-Path $carp 'respaldo.json'
$Script:RutaConfig = Join-Path $carp 'config.json'
function Olvidar {
    $Script:Respaldo = [System.Collections.ArrayList]::new(); $Script:RespaldoTexto = ''; $Script:RespaldoSello = ''; $Script:PendientesGuardar = 0
    $Script:GuardadoDiferido = $false; $Script:RespaldoEscrito = [datetime]::MinValue; $Script:Log.Clear(); $Script:HistSucio = $false; $Script:ErroresLog = 0
}
function Limpio { Get-ChildItem -LiteralPath $carp -Force | Remove-Item -Recurse -Force; Olvidar }
function Reg([string]$N, [string]$M = 'm1', $V = 1, $A = 0, [string]$Ruta = 'HKLM\Prueba') { [pscustomobject]@{ Tipo = 'Registro'; Modulo = $M; Id = ('{0}|{1}' -f $Ruta, $N); Ruta = $Ruta; Nombre = $N; ClaveExistia = $true; Existia = $true; Valor = $V; TipoValor = 'DWord'; ValorAplicado = $A; TipoAplicado = 'DWord'; Otros = @(); ClaveBase = $null } }
function Ids { return ((@($Script:Respaldo | ForEach-Object { [string]$_.Nombre }) | Sort-Object) -join ',') }

Parte 1 'Archivos de datos: corte de luz, archivo tomado y dos procesos' {
    $rr = $Script:RutaRespaldo
    Limpio; [void]$Script:Respaldo.Add((Reg 'a')); Guardar-Respaldo; [void]$Script:Respaldo.Add((Reg 'b')); Guardar-Respaldo
    Comprobar ([IO.File]::Exists($rr + '.bak') -and @(Get-ChildItem $carp -Filter '*.tmp').Count -eq 0 -and @(ConvertFrom-Json ([IO.File]::ReadAllText($rr + '.bak')) | ForEach-Object { $_ }).Count -eq 1) 'cada guardado deja la versión anterior en .bak y ningún temporal'
    $sano = [IO.File]::ReadAllBytes($rr)
    $casos = @(@('0 bytes', [byte[]]@()), @('lleno de ceros', (New-Object byte[] 900)), @('truncado', $sano[0..([int]($sano.Length / 2))]), @('solo espacios', [Text.Encoding]::ASCII.GetBytes("  `r`n ")), @('basura', [Text.Encoding]::ASCII.GetBytes('<<<no es json>>>')))
    $mal = @()
    foreach ($c in $casos) {
        [IO.File]::WriteAllBytes($rr, [byte[]]$c[1]); $bak = [IO.File]::ReadAllText($rr + '.bak')
        Olvidar; Cargar-Respaldo; $rec = Ids; $av = Con 'AVISO'
        [void]$Script:Respaldo.Add((Reg 'nuevo')); Guardar-Respaldo; Olvidar; Cargar-Respaldo
        if ($rec -ne 'a' -or $av -ne 1 -or (Ids) -ne 'a,nuevo' -or @(Get-ChildItem $carp -Filter '*.danado-*').Count -ne 1) { $mal += $c[0] }
        Get-ChildItem $carp -Filter '*.danado-*' | Remove-Item -Force; [IO.File]::WriteAllText($rr + '.bak', $bak)
    }
    Comprobar ($mal.Count -eq 0) ('respaldo.json en 0 bytes, con ceros, truncado, en blanco o con basura: se recupera la copia y se avisa' + $(if ($mal.Count) { ' -> ' + ($mal -join ', ') }))
    [IO.File]::Delete($rr); Olvidar; Cargar-Respaldo
    Comprobar ((Ids) -eq 'a' -and [IO.File]::Exists($rr)) 'falta el principal: se usa la copia y se repone'
    [IO.File]::WriteAllText($rr, ''); [IO.File]::WriteAllText($rr + '.bak', '{{{'); Olvidar; Cargar-Respaldo
    Comprobar ((Ids) -eq '' -and @(Get-ChildItem $carp -Filter '*.danado-*').Count -eq 2) 'los dos dañados: quedan apartados para revisarlos, no se pisan'
    Limpio; [void]$Script:Respaldo.Add((Reg 'a')); Guardar-Respaldo; $antes = [IO.File]::ReadAllText($rr)
    $fs = [IO.File]::Open($rr, 'Open', 'Read', 'None'); $err = ''
    try { Olvidar; Cargar-Respaldo; [void]$Script:Respaldo.Add((Reg 'z')); try { Guardar-Respaldo } catch { $err = $_.Exception.Message } } finally { $fs.Dispose() }
    Comprobar ($err -and [IO.File]::ReadAllText($rr) -eq $antes) 'tomado por otro programa: guardar da error y no pisa nada'
    Guardar-Respaldo; Comprobar ((Ids) -eq 'a,z') '   y al soltarlo se junta lo que había con lo nuevo'
    $fs = [IO.File]::Open($rr, 'Open', 'Read', 'ReadWrite'); try { [void]$Script:Respaldo.Add((Reg 'y')); Guardar-Respaldo } finally { $fs.Dispose() }
    Olvidar; Cargar-Respaldo; Comprobar ((Ids) -eq 'a,y,z') 'con un programa que solo lo está leyendo se guarda igual'
    foreach ($x in $rr, ($rr + '.bak')) { [IO.File]::SetAttributes($x, 'ReadOnly') }; $err = ''
    [void]$Script:Respaldo.Add((Reg 'x')); try { Guardar-Respaldo } catch { $err = $_.Exception.Message }; Olvidar; Cargar-Respaldo
    Comprobar ((Ids) -eq 'a,x,y,z' -and -not $err) 'marcado como de solo lectura (vino de una copia): se guarda igual'
    # Dos procesos: la ventana abierta y, a la vez, el rescate (deshace) o la consola (aplica)
    Limpio; foreach ($n in 'a', 'b', 'c') { [void]$Script:Respaldo.Add((Reg $n)) }; Guardar-Respaldo
    function Foto { return @{ R = $Script:Respaldo; T = $Script:RespaldoTexto; S = $Script:RespaldoSello } }
    function Volver($F) { $Script:Respaldo = $F.R; $Script:RespaldoTexto = $F.T; $Script:RespaldoSello = $F.S }
    Olvidar; Cargar-Respaldo; $p1 = Foto; Olvidar; Cargar-Respaldo; $p2 = Foto
    Volver $p2; $Script:Respaldo.RemoveAt(0); [void]$Script:Respaldo.Add((Reg 'd')); Guardar-Respaldo; $p2 = Foto
    Volver $p1; [void]$Script:Respaldo.Add((Reg 'e')); Guardar-Respaldo; $p1 = Foto
    Olvidar; Cargar-Respaldo; Comprobar ((Ids) -eq 'b,c,d,e') 'ventana y rescate a la vez: lo deshecho no vuelve y lo aplicado por cada uno queda'
    $p1 = Foto; Olvidar; Cargar-Respaldo; [void]$Script:Respaldo.Add((Reg 'g' 'primero' 7 0)); Guardar-Respaldo
    Volver $p1; [void]$Script:Respaldo.Add((Reg 'g' 'segundo' 0 3)); Guardar-Respaldo; $rg = Buscar-Resp 'HKLM\Prueba|g'
    Comprobar ([int]$rg.Valor -eq 7 -and (@(Duenios-Reg $rg) -join '+') -eq 'primero+segundo') 'los dos cambian el mismo valor: queda el original verdadero'
    # Uno deshace un ajuste mientras el otro proceso, a la vez, le suma otro ajuste al mismo valor
    Limpio; foreach ($n in 'a', 'b') { [void]$Script:Respaldo.Add((Reg $n)) }; Guardar-Respaldo; Olvidar; Cargar-Respaldo; $p1 = Foto
    Olvidar; Cargar-Respaldo; Agregar-Coduenio (Buscar-Resp 'HKLM\Prueba|a') 'otro' 3 'DWord'; Guardar-Respaldo
    Volver $p1; $Script:Respaldo.Remove((Buscar-Resp 'HKLM\Prueba|a')); Guardar-Respaldo; Olvidar; Cargar-Respaldo; $rg = Buscar-Resp 'HKLM\Prueba|a'
    Comprobar ((Ids) -eq 'a,b' -and [int]$rg.Valor -eq 1 -and @(Duenios-Reg $rg) -contains 'otro') 'uno deshace mientras el otro suma un ajuste al mismo valor: su original no se pierde'
    # Tres procesos de verdad guardando a la vez
    Limpio; Guardar-Respaldo
    $hijo = Join-Path $carp 'hijo.ps1'
    $cuerpo = "param([string]`$N)`r`n`$ErrorActionPreference='Stop'`r`n" + (($Script:Defs[$fnDatos]) -join "`r`n") + @"

function Registrar { }
`$Script:RutaRespaldo = '$rr'; `$Script:Respaldo = [System.Collections.ArrayList]::new(); `$Script:RespaldoTexto=''; `$Script:RespaldoSello=''; `$Script:GuardadoDiferido=`$false; `$Script:PendientesGuardar=0
Cargar-Respaldo
for (`$i=0; `$i -lt 10; `$i++) { [void]`$Script:Respaldo.Add([pscustomobject]@{ Tipo='Registro'; Modulo=`$N; Id=('x|'+`$N+`$i); Nombre=(`$N+`$i); Otros=@() }); Guardar-Respaldo }
"@
    [IO.File]::WriteAllText($hijo, $cuerpo, [Text.UTF8Encoding]::new($true))
    $ps = @(); foreach ($n in 'p', 'q', 'r') { $ps += Start-Process -FilePath "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe" -ArgumentList ('-NoProfile -ExecutionPolicy Bypass -File "{0}" -N {1}' -f $hijo, $n) -WindowStyle Hidden -PassThru }
    foreach ($x in $ps) { [void]$x.Handle; if (-not $x.WaitForExit(60000)) { $x.Kill() } }
    Olvidar; Cargar-Respaldo
    Comprobar ($Script:Respaldo.Count -eq 30 -and @($ps | Where-Object { $_.ExitCode -ne 0 }).Count -eq 0) ('tres procesos guardando a la vez: están los 30 cambios ({0})' -f $Script:Respaldo.Count)
    # Dos cuentas de administrador en la misma PC
    Limpio; [void]$Script:Respaldo.Add((Reg 'v' 'm1' 1 0 'HKCU\Prueba')); Guardar-Respaldo
    $yo = $Script:SidActual; $otro = 'S-1-5-21-111-222-333-1005'
    $Script:SidActual = $otro; Olvidar; Cargar-Respaldo; $visto = [string]$Script:Respaldo[0].Id
    $propio = Buscar-Resp 'HKCU\Prueba|v'; [void]$Script:Respaldo.Add((Reg 'v' 'm1' 5 0 'HKCU\Prueba')); Guardar-Respaldo
    $Script:SidActual = $yo; Olvidar; Cargar-Respaldo
    Comprobar ($visto -eq ('HKU\{0}\Prueba|v' -f $yo) -and -not $propio -and [int](Buscar-Resp 'HKCU\Prueba|v').Valor -eq 1 -and [int](Buscar-Resp ('HKU\{0}\Prueba|v' -f $otro)).Valor -eq 5) 'dos administradores: cada cuenta guarda su propio valor original de HKCU'
}

# ------------------------------------------------------------------------------------------------ motor
. (Traer '$Script:SoloAnotar', '$Script:Anotados', 'Anotar-Antes', 'Cant', 'Pares-Dx', 'Dx-Tiene', 'Unir-Dx', 'Aplicar-Reg', 'Convertir-ValorReg', 'Soltar-Coduenio', 'Registros-DeModulo', 'Modulos-ConCambios', 'Deshacer-Reg', 'Mezcla-AlDeshacer', 'Cuenta-Abierta',
    'Ajustar-Servicio', 'Restaurar-Servicio', 'Quitar-RegistroNuevo', 'Buscar-TareaProg', 'Desactivar-Tarea', 'Restaurar-Tarea', 'Comparar-Antes', 'Deshacer-Modulo', 'Deshacer-Modulos', 'Ejecutar-Cmd', 'Path-Con', 'Path-AlDeshacer',
    'Ruta-PrefJuego', 'Pref-JuegoPuesta', 'Pref-JuegoNueva', 'Leer-PrefJuego', 'Fijar-PrefJuego', 'Borrar-RegConRespaldo', '$Script:RutaGpuPref', '$Script:RutaCompat', '$Script:MarcaFso',
    'Poner-RegFabrica', 'Restaurar-Fabrica', '$Script:RegFabrica', '$Script:FabricaExtra', '$Script:SvcAutoFabrica', '$Script:SvcRetrasadoFabrica', '$Script:SvcDesactivadoFabrica',
    'Guid-PlanActivo', 'Leer-Potencia', 'Activar-Plan', 'Volver-APlan', 'Cambiar-PlanEnergia', 'Ajustar-Potencia', 'Restaurar-Potencia', 'Nombres-Plan', 'Buscar-RespPlan', 'Crear-PlanEnergia', 'Ajustar-ValoresPlan', 'Restaurar-Plan', '$Script:GuidEquilibrado',
    'Poner-Potencia', 'Plan-Existe', 'Duplicar-Plan', 'Bases-Plan', 'Valor-Bateria', 'Ajustes-Plan', 'Plan-NoToca', 'Texto-EquipoEnergia', 'Plan-SobreEquilibrado', 'Ajustar-Equilibrado', 'Pasar-PlanAnotado', 'Quitar-PlanesSueltos', 'Leer-PlanesEnergia', 'Cpu-Estaciona', 'Coincide-Hw',
    '$Script:GuidMaximo', '$Script:GuidAlto', '$Script:GuidPlanChauri', '$Script:OverlayMejorRend', '$Script:SubProc', '$Script:SubUsb', '$Script:SubDisco')
# El catálogo de Ajustes entero, con lo que se sabe de cada uno (recomendación, excluyentes...). Se usa con un punto adelante, como Traer
function Traer-Catalogo {
    $lin = [IO.File]::ReadAllLines($Script:RutaProbada)
    $ini = [Array]::FindIndex($lin, [Predicate[string]] { param($l) $l.StartsWith('function AccReg') }); $fin = [Array]::FindIndex($lin, [Predicate[string]] { param($l) $l.StartsWith('function Recom-Ajuste') })
    return [scriptblock]::Create(($lin[$ini..($fin - 1)] -join "`n"))
}
function Es-S0 { return [bool]$Script:EsperaModerna }
function Leer-OverlayEnergia { return [string]$Script:Overlay }
$Script:Ajustes = @()
$nomHive = @{ HKLM = 'HKEY_LOCAL_MACHINE'; HKCU = 'HKEY_CURRENT_USER'; HKU = 'HKEY_USERS' }
function Obtener-Base { param([string]$Ruta) $i = $Ruta.IndexOf('\'); $h = $Ruta.Substring(0, $i); [pscustomobject]@{ Base = (New-Object PruebaReg.Clave($Script:Raiz[$h], $nomHive[$h])); Sub = $Ruta.Substring($i + 1) } }
function Poner([string]$Ruta, [string]$N, $V, [string]$T) { $b = Obtener-Base $Ruta; $k = $b.Base.CreateSubKey($b.Sub); $k.SetValue($N, $V, $T) }
function Leer([string]$Ruta, [string]$N) { $b = Obtener-Base $Ruta; $k = $b.Base.OpenSubKey($b.Sub); if (-not $k) { return $null }; return $k.GetValue($N, $null, 'DoNotExpandEnvironmentNames') }
function Volcado { $l = New-Object 'System.Collections.Generic.List[string]'; foreach ($h in 'HKLM', 'HKCU', 'HKU') { [PruebaReg.Clave]::Volcar($Script:Raiz[$h], $h, $l) }; return (@($l | Sort-Object) -join "`n") }
function Nombre-Modulo { param([string]$Id) return $Id }
function Avisar-CambioModulo { }
function Nombres-Servicio { param([string]$N) return @($N) }
function Preparar-ArgsTimer { param([string]$Exe, [string]$Argumentos, [string]$Modulo = '') return $Argumentos }
$Script:Build = 26100; $Script:EsWin10 = $false; $Script:FallosDeshacer = [System.Collections.ArrayList]::new()
$Script:Hw = @{ CpuX3DDual = $false; CpuHibrido = $false }
function Empezar {
    Limpio; $Script:Simulacion = $false; $Script:FallosDeshacer.Clear()
    $Script:Raiz = @{ HKLM = (New-Object PruebaReg.Nodo); HKCU = (New-Object PruebaReg.Nodo); HKU = (New-Object PruebaReg.Nodo) }
    $Script:Hechos = [System.Collections.ArrayList]::new(); $Script:FallaCmd = @{}; $Script:Programador = 'Running'
    $Script:TareasFalsas = @{ '\Prueba\Una' = 'Ready'; '\Prueba\Con [corchetes]' = 'Ready' }
    $Script:Anotados = @{}; $Script:SoloAnotar = $false; $Script:RespaldoFallo = ''; $Script:RespaldoPerdido = $false; $Script:YaComparado = $false
    $Script:EsperaModerna = $false; $Script:Overlay = '00000000-0000-0000-0000-000000000000'; $Script:Ocultos = @()
}
# Todo lo que cambiaría algo de esta PC queda reemplazado por una versión que solo anota
# (esos comandos son funciones de un módulo: se carga antes, porque si se cargara solo más adelante pisaría a estas versiones)
Import-Module ScheduledTasks, DnsClient, NetAdapter -ErrorAction SilentlyContinue
function Hecho([string]$T) { [void]$Script:Hechos.Add($T) }
function Get-Service { param($Name, $ErrorAction) if ($Name -eq 'Schedule') { return [pscustomobject]@{ Status = $Script:Programador } }; return [pscustomobject]@{ Status = 'Running' } }
function Set-Service { param($Name, $StartupType) if ($Script:FallaCmd['servicio']) { throw 'acceso denegado' }; Hecho ('SVC {0} {1}' -f $Name, $StartupType) }
function Stop-Service { param($Name, [switch]$Force, [switch]$NoWait, $ErrorAction) Hecho ('STOP {0}' -f $Name) }
function sc.exe { Hecho ('SC ' + ($args -join ' ')); $global:LASTEXITCODE = 0 }
function Get-ScheduledTask {
    param($TaskPath, $TaskName, $ErrorAction)
    if ($Script:Programador -ne 'Running') { throw 'el servicio no responde' }
    $l = @($Script:TareasFalsas.Keys | ForEach-Object { $i = $_.LastIndexOf('\'); [pscustomobject]@{ TaskPath = $_.Substring(0, $i + 1); TaskName = $_.Substring($i + 1); State = $Script:TareasFalsas[$_] } })
    if ($TaskPath) { $l = @($l | Where-Object { $_.TaskPath -like $TaskPath }) }
    if ($TaskName) { $l = @($l | Where-Object { $_.TaskName -like $TaskName }) }
    if ($TaskName -and $l.Count -eq 0) { $e = [System.Management.Automation.ErrorRecord]::new([Exception]::new('no existe'), 'CmdletizationQuery_NotFound', 'ObjectNotFound', $null); throw $e }
    return $l
}
function Disable-ScheduledTask { param($TaskPath, $TaskName, $ErrorAction) if ($Script:FallaCmd['tarea']) { throw 'acceso denegado' }; $Script:TareasFalsas[$TaskPath + $TaskName] = 'Disabled' }
function Enable-ScheduledTask { param($TaskPath, $TaskName, $ErrorAction) if ($Script:FallaCmd['tarea']) { throw 'acceso denegado' }; $Script:TareasFalsas[$TaskPath + $TaskName] = 'Ready' }
$Script:SiempreSimulados = @('Set-Service', 'Stop-Service', 'sc.exe', 'Disable-ScheduledTask', 'Enable-ScheduledTask', 'Correr-Proceso')
function Correr-Proceso {
    param([string]$Exe, [string]$Argumentos, [string]$Texto)
    Hecho ('PROC {0} {1} (anotado: {2})' -f $Exe, $Argumentos, $(if ([IO.File]::Exists($Script:RutaRespaldo)) { [bool]([IO.File]::ReadAllText($Script:RutaRespaldo) -match 'CMD\|') } else { $false }))
    if ($Script:FallaCmd['proceso'] -is [int]) { return $Script:FallaCmd['proceso'] }
    if ($Script:FallaCmd['proceso']) { throw 'no se encontró el archivo' }
    return 0
}
# Así se simula que respaldo.json no se puede escribir (disco lleno, permisos, antivirus)
function Sin-Disco([scriptblock]$BloqueSD) { $rutaSD = $Script:RutaRespaldo; $Script:RutaRespaldo = Join-Path $carp 'no-existe\respaldo.json'; try { & $BloqueSD } finally { $Script:RutaRespaldo = $rutaSD } }

Parte 2 'Motor: sin respaldo no hay cambio, y lo que falla sigue anotado' {
    Empezar; Poner 'HKLM\SOFTWARE\Prueba' 'V' 1 'DWord'
    Sin-Disco { Aplicar-Reg -Modulo 'm' -Ruta 'HKLM\SOFTWARE\Prueba' -Nombre 'V' -Valor 0 }
    Comprobar ((Leer 'HKLM\SOFTWARE\Prueba' 'V') -eq 1 -and $Script:Respaldo.Count -eq 0 -and (Con 'ERROR') + (Con 'AVISO') -ge 1) 'registro: si no se puede guardar el respaldo, el valor no se toca'
    # Un servicio automático inventado: su clave del registro se simula, y cambiarlo solo queda anotado
    function Test-Path { param([Parameter(Position = 0)]$LiteralPath, $Path, $PathType) if (('{0}{1}' -f $LiteralPath, $Path) -like '*\Services\ServicioInventado') { return $true }; Microsoft.PowerShell.Management\Test-Path -LiteralPath ('{0}{1}' -f $LiteralPath, $Path) }
    function Get-ItemProperty { param($LiteralPath, $Path, $Name, $ErrorAction) if (('{0}{1}' -f $LiteralPath, $Path) -notlike '*\ServicioInventado') { throw 'solo el servicio inventado' }; return [pscustomobject]@{ Start = 2; DelayedAutostart = 0 } }
    $svc = { @($Script:Hechos | Where-Object { $_ -like 'SVC*' }) -join ',' }
    Empezar; Sin-Disco { Ajustar-Servicio 'm' 'ServicioInventado' 'Manual' 'Un servicio' }
    Comprobar (-not (& $svc) -and $Script:Respaldo.Count -eq 0 -and (Con 'ERROR') -eq 1) 'servicios: lo mismo'
    Empezar; $Script:FallaCmd['servicio'] = $true; Ajustar-Servicio 'm' 'ServicioInventado' 'Manual' 'Un servicio'; $a = $Script:Respaldo.Count; $e1 = Con 'ERROR'
    Empezar; Ajustar-Servicio 'm' 'ServicioInventado' 'Disabled' 'Un servicio'; $b = $Script:Respaldo.Count; Deshacer-Modulo 'm' 'm'
    Comprobar ($a -eq 0 -and $e1 -eq 1 -and $b -eq 1 -and (& $svc) -eq 'SVC ServicioInventado Disabled,SVC ServicioInventado Automatic' -and $Script:Respaldo.Count -eq 0) 'servicio que Windows no deja cambiar: no queda anotado; y uno que sí, vuelve a automático'
    Remove-Item function:Test-Path, function:Get-ItemProperty
    Empezar; Sin-Disco { Desactivar-Tarea 'm' '\Prueba\Una' }
    Comprobar ($Script:TareasFalsas['\Prueba\Una'] -eq 'Ready' -and $Script:Respaldo.Count -eq 0) 'tareas: lo mismo'
    $ac = @{ T = 'Cmd'; Exe = 'herramienta.exe'; Aplicar = '/si'; Deshacer = '/no'; Desc = 'Un comando'; Ya = $null; Tol = @(3010); DeshacerDe = $null }
    Empezar; Sin-Disco { Ejecutar-Cmd 'm' $ac }
    Comprobar ($Script:Hechos.Count -eq 0 -and $Script:Respaldo.Count -eq 0) 'comandos: lo mismo'
    Empezar; Ejecutar-Cmd 'm' $ac
    Comprobar ($Script:Hechos[0] -like '*(anotado: True)' -and @(Registros-DeModulo 'm').Count -eq 1) 'comandos: el deshacer está en el disco antes de empezar'
    Empezar; $Script:FallaCmd['proceso'] = 5; Ejecutar-Cmd 'm' $ac; $a = $Script:Respaldo.Count; $Script:FallaCmd['proceso'] = $true; Ejecutar-Cmd 'm' $ac
    Comprobar ($a -eq 0 -and $Script:Respaldo.Count -eq 0 -and (Con 'ERROR') -eq 2) 'comando que falla o que no existe: no queda anotado como aplicado'
    # Deshacer sin poder guardar: el valor vuelve, pero sigue anotado (en el disco también lo está) y se puede repetir
    Empezar; Poner 'HKLM\SOFTWARE\Prueba' 'V' 1 'DWord'; Aplicar-Reg -Modulo 'm' -Ruta 'HKLM\SOFTWARE\Prueba' -Nombre 'V' -Valor 0; $Script:ErrPrueba = ''
    Sin-Disco { try { Deshacer-Modulo 'm' 'm' } catch { $Script:ErrPrueba = $_.Exception.Message } }
    $a = ($Script:ErrPrueba -and (Leer 'HKLM\SOFTWARE\Prueba' 'V') -eq 1 -and @(Registros-DeModulo 'm').Count -eq 1); Deshacer-Modulo 'm' 'm'; Olvidar; Cargar-Respaldo
    Comprobar ($a -and $Script:Respaldo.Count -eq 0 -and (Leer 'HKLM\SOFTWARE\Prueba' 'V') -eq 1) 'deshacer con el disco lleno: lo dice, sigue anotado, y al repetirlo termina'
    $Script:Puesto = $false; $ac2 = $ac.Clone(); $ac2.Ya = { $Script:Puesto }
    Empezar; $Script:FallaCmd['proceso'] = 1; $ac2.Ya = { [bool]($Script:Hechos | Where-Object { $_ -like 'PROC*' }) }; Ejecutar-Cmd 'm' $ac2; $a = $Script:Respaldo.Count
    Empezar; $Script:FallaCmd['proceso'] = 3010; Ejecutar-Cmd 'm' $ac; $b = $Script:Respaldo.Count; Deshacer-Modulo 'm' 'm'
    Comprobar ($a -eq 1 -and $b -eq 1 -and $Script:Respaldo.Count -eq 0) 'comando que termina mal pero igual dejó el cambio, o que pide reiniciar (3010): queda anotado y se puede deshacer'
    Empezar; $Script:FallaCmd['tarea'] = $true; Desactivar-Tarea 'm' '\Prueba\Una'
    Comprobar ($Script:Respaldo.Count -eq 0 -and (Con 'ERROR') -eq 1) 'tarea que Windows no deja desactivar: no queda anotada'
    Empezar; Desactivar-Tarea 'm' '\Prueba\Con [corchetes]'; $des = $Script:TareasFalsas['\Prueba\Con [corchetes]']; Deshacer-Modulo 'm' 'm'
    Comprobar ($des -eq 'Disabled' -and $Script:TareasFalsas['\Prueba\Con [corchetes]'] -eq 'Ready' -and $Script:Respaldo.Count -eq 0) 'tarea con corchetes en el nombre: se desactiva y se reactiva'
    # Modo seguro: el Programador de tareas está detenido
    Empezar; Desactivar-Tarea 'm' '\Prueba\Una'; $Script:Programador = 'Stopped'; Deshacer-Modulo 'm' 'm'
    $quedo = $Script:Respaldo.Count; $Script:Programador = 'Running'; Deshacer-Modulo 'm' 'm'
    Comprobar ($quedo -eq 1 -and $Script:Respaldo.Count -eq 0 -and $Script:TareasFalsas['\Prueba\Una'] -eq 'Ready') 'Modo seguro (Programador detenido): la tarea sigue anotada y se reactiva al volver al modo normal'
    Empezar; Desactivar-Tarea 'm' '\Prueba\Una'; $Script:TareasFalsas.Remove('\Prueba\Una'); Deshacer-Modulo 'm' 'm'
    Comprobar ($Script:Respaldo.Count -eq 0) 'tarea que se desinstaló de verdad: no queda pendiente para siempre'
    # Menú F8: para deshacerlo se borra un valor de bcdedit, y bcdedit da error si ya no está (se deshizo y no se había podido guardar)
    function bcdedit.exe { $global:LASTEXITCODE = 0; 'Cargador de arranque de Windows'; '-----'; 'identifier   {current}'; 'description  Windows'; if ($Script:HayF8) { 'bootmenupolicy   Legacy' } }
    $f8 = $ac.Clone(); $f8.Exe = 'bcdedit.exe'; $f8.Deshacer = '/deletevalue {current} bootmenupolicy'
    $v = @(foreach ($hay in $false, $true) { Empezar; Ejecutar-Cmd 'm' $f8; $Script:HayF8 = $hay; $Script:FallaCmd['proceso'] = 1; Deshacer-Modulo 'm' 'm'; $Script:Respaldo.Count }) -join ','
    Microsoft.PowerShell.Management\Remove-Item -LiteralPath 'function:bcdedit.exe'
    Comprobar ($v -eq '0,1') ('menú F8: si el valor ya no está se da por deshecho; si sigue ahí, queda anotado para reintentar ({0})' -f $v)
    # Uno que falla no corta a los demás
    Empezar; Poner 'HKLM\SOFTWARE\Prueba' 'V' 1 'DWord'; Ejecutar-Cmd 'uno' $ac; Aplicar-Reg -Modulo 'dos' -Ruta 'HKLM\SOFTWARE\Prueba' -Nombre 'V' -Valor 0
    $Script:FallaCmd['proceso'] = $true; Deshacer-Modulos @('uno', 'dos')
    Comprobar ((Leer 'HKLM\SOFTWARE\Prueba' 'V') -eq 1 -and @($Script:Deshechos).Count -eq 1 -and $Script:Deshechos[0] -eq 'dos' -and @(Registros-DeModulo 'uno').Count -eq 1) 'deshacer varios: el que falla queda pendiente, los demás se deshacen y se informa solo lo deshecho'
    Empezar; [void]$Script:Respaldo.Add([pscustomobject]@{ Tipo = 'DeUnaVersionFutura'; Modulo = 'm'; Id = 'x|y' }); Deshacer-Modulo 'm' 'm'
    Comprobar ($Script:Respaldo.Count -eq 1) 'un cambio que anotó una versión más nueva no se borra sin deshacerlo'
    # Alguien borró la clave entera
    Empezar; Poner 'HKLM\SOFTWARE\Policies\Prueba' 'V' 1 'DWord'; Poner 'HKLM\SYSTEM\CurrentControlSet\Services\Desinstalado' 'V' 1 'DWord'
    $inicio = Volcado
    foreach ($r in 'HKLM\SOFTWARE\Policies\Prueba', 'HKLM\SYSTEM\CurrentControlSet\Services\Desinstalado') { Aplicar-Reg -Modulo 'm' -Ruta $r -Nombre 'V' -Valor 0; $b = Obtener-Base $r; $b.Base.DeleteSubKey($b.Sub, $false) }
    Deshacer-Modulo 'm' 'm'
    Comprobar ((Leer 'HKLM\SOFTWARE\Policies\Prueba' 'V') -eq 1 -and $null -eq (Leer 'HKLM\SYSTEM\CurrentControlSet\Services\Desinstalado' 'V') -and $Script:Respaldo.Count -eq 0) 'clave borrada por otro: vuelve con su valor original, salvo la de un servicio que se desinstaló'
    Empezar; $r = 'HKLM\SYSTEM\CurrentControlSet\Services\Tcpip6\Parameters'; Poner $r 'V' 32 'DWord'; Poner 'HKLM\SYSTEM\CurrentControlSet\Services\Tcpip6' 'Start' 1 'DWord'
    Aplicar-Reg -Modulo 'm' -Ruta $r -Nombre 'V' -Valor 0; $b = Obtener-Base $r; $b.Base.DeleteSubKey($b.Sub, $false); Deshacer-Modulo 'm' 'm'
    Comprobar ((Leer $r 'V') -eq 32) '   (y si el servicio sigue instalado, su clave sí vuelve)'
    # Dos ajustes comparten un valor y Windows no deja escribirlo al deshacer uno
    Empezar; Poner 'HKLM\SOFTWARE\Prueba' 'V' 1 'DWord'; Aplicar-Reg -Modulo 'uno' -Ruta 'HKLM\SOFTWARE\Prueba' -Nombre 'V' -Valor 2; Aplicar-Reg -Modulo 'dos' -Ruta 'HKLM\SOFTWARE\Prueba' -Nombre 'V' -Valor 3
    [PruebaReg.Clave]::AntesDeCambiar = { param($c, $v) throw 'acceso denegado' }; Deshacer-Modulo 'uno' 'uno'; Aplicar-Reg -Modulo 'tres' -Ruta 'HKLM\SOFTWARE\Prueba' -Nombre 'V' -Valor 4; [PruebaReg.Clave]::AntesDeCambiar = $null
    $q = (@(Duenios-Reg $Script:Respaldo[0]) -join '+')
    Deshacer-Modulo 'uno' 'uno'; $v1 = Leer 'HKLM\SOFTWARE\Prueba' 'V'; Deshacer-Modulo 'dos' 'dos'
    Comprobar ($q -eq 'uno+dos' -and $v1 -eq 3 -and (Leer 'HKLM\SOFTWARE\Prueba' 'V') -eq 1 -and $Script:Respaldo.Count -eq 0) 'valor compartido que Windows no deja escribir: nadie figura como deshecho ni como aplicado de más, y al reintentar vuelve exacto'
    # Cambio de otra cuenta de Windows que no tiene la sesión abierta
    function Test-Path { return $true }   # esas cuentas existen en la PC
    $mal = @(foreach ($ajeno in 'S-1-5-21-111-222-333-1005', 'S-1-12-1-111-222-333-444') {   # la segunda es una cuenta de trabajo o escuela
        Empezar; [void]$Script:Respaldo.Add((Reg 'v' 'm' 1 0 ('HKU\{0}\Prueba' -f $ajeno))); Deshacer-Modulo 'm' 'm'
        if ($null -ne (Leer 'HKCU\Prueba' 'v') -or $null -ne (Leer ('HKU\{0}\Prueba' -f $ajeno) 'v') -or $Script:Respaldo.Count -ne 1) { $ajeno }
    }); Remove-Item function:Test-Path
    Comprobar ($mal.Count -eq 0) ('un cambio de otra cuenta no se escribe en la cuenta equivocada, y sigue anotado para deshacerlo desde la suya' + $(if ($mal.Count) { ' -> ' + ($mal -join ', ') }))
    # Volver a los valores de fábrica también se puede deshacer
    Empezar
    $aj = @{ Id = 'prueba'; Nombre = 'Prueba'; Acciones = @(@{ T = 'Reg'; Ruta = 'HKCU\Control Panel\Desktop'; Nombre = 'MenuShowDelay'; Tipo = 'String'; Valor = '0' }, @{ T = 'Reg'; Ruta = 'HKLM\SOFTWARE\Policies\Prueba'; Nombre = 'Politica'; Tipo = 'DWord'; Valor = 1 }, @{ T = 'Task'; Ruta = '\Prueba\Una' }) }
    Poner 'HKCU\Control Panel\Desktop' 'MenuShowDelay' '0' 'String'; Poner 'HKLM\SOFTWARE\Policies\Prueba' 'Politica' 1 'DWord'; Poner 'HKLM\SOFTWARE\Policies\Prueba' 'Otra' '%SystemRoot%\x' 'ExpandString'; $Script:TareasFalsas['\Prueba\Una'] = 'Disabled'
    $inicio = Volcado; Restaurar-Fabrica $aj; $medio = Volcado
    $fab = ((Leer 'HKCU\Control Panel\Desktop' 'MenuShowDelay') -eq '400' -and $null -eq (Leer 'HKLM\SOFTWARE\Policies\Prueba' 'Politica') -and $Script:TareasFalsas['\Prueba\Una'] -eq 'Ready')
    Deshacer-Modulo 'fabrica-prueba' 'fabrica'
    Comprobar ($fab -and $medio -ne $inicio -and (Volcado) -eq $inicio -and $Script:TareasFalsas['\Prueba\Una'] -eq 'Disabled' -and $Script:Respaldo.Count -eq 0) '"valores de fábrica" también queda anotado y se deshace exacto'
}

Parte 3 'Corte de luz: en el instante de cada cambio, el valor original ya está en el disco' {
    . (Traer 'Aplicar-Ajuste', 'Deshacer-Excluyentes', '$Script:Excluyentes', '$Script:PlanesRetirados', 'Aplicar-Modo')
    function Motivo-Bloqueo { return '' }
    . (Traer-Catalogo)
    Empezar
    $Script:SinAnotar = [System.Collections.ArrayList]::new(); $Script:Cambios = 0
    [PruebaReg.Clave]::AntesDeCambiar = {
        param($Clave, $Valor)
        $Script:Cambios++
        $id = (($Clave -replace '^HKEY_LOCAL_MACHINE', 'HKLM' -replace '^HKEY_CURRENT_USER', 'HKCU' -replace '^HKEY_USERS', 'HKU') + '|' + $(if ($Valor) { $Valor } else { '(default)' }))
        $disco = $(if ([IO.File]::Exists($Script:RutaRespaldo)) { [IO.File]::ReadAllText($Script:RutaRespaldo) } else { '' })
        if (-not $disco.Contains((ConvertTo-Json $id))) { [void]$Script:SinAnotar.Add($id) }
    }
    try {
        $n = 0
        foreach ($a in $Script:Ajustes) {
            $soloReg = @($a.Acciones | Where-Object { $_.T -eq 'Reg' })
            if ($soloReg.Count -eq 0) { continue }
            $n++
            $b = $a.Clone(); $b.Acciones = $soloReg
            Aplicar-Ajuste $b
        }
    } finally { [PruebaReg.Clave]::AntesDeCambiar = $null }
    Comprobar ($n -gt 100 -and $Script:Cambios -gt 200 -and $Script:SinAnotar.Count -eq 0) ('{0} ajustes, {1} valores: ninguno cambia antes de quedar anotado en respaldo.json{2}' -f $n, $Script:Cambios, $(if ($Script:SinAnotar.Count) { ' -> faltan ' + $Script:SinAnotar.Count + ', como ' + $Script:SinAnotar[0] }))
    $con = $Script:Respaldo.Count; Olvidar; Cargar-Respaldo
    Comprobar ($Script:Respaldo.Count -eq $con -and $con -gt 0) ('y lo que hay en el disco es exactamente lo mismo que en memoria ({0})' -f $con)
    # Con el disco lleno (o sin permisos) no cambia nada, ni siquiera el primero
    Empezar; $a = @($Script:Ajustes | Where-Object { @($_.Acciones | Where-Object { $_.T -eq 'Reg' }).Count -gt 2 })[0]; $b = $a.Clone(); $b.Acciones = @($a.Acciones | Where-Object { $_.T -eq 'Reg' }); $antesDe = Volcado
    $Script:ErrPrueba = ''
    Sin-Disco { try { Aplicar-Ajuste $b } catch { $Script:ErrPrueba = $_.Exception.Message } }
    Comprobar ($Script:ErrPrueba -and (Volcado) -eq $antesDe -and $Script:Respaldo.Count -eq 0) ('si respaldo.json no se puede escribir, un ajuste de {0} valores no cambia ninguno' -f $b.Acciones.Count)
    # La energía de la placa de red anota su valor recién al cambiarlo (no se sabe antes qué placa es): también tiene que estar en el disco
    $placa = 'HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e972-e325-11ce-bfc1-08002be10318}\0001'
    function Ajustar-RedEnergia { param($Modulo) Aplicar-Reg -Modulo $Modulo -Ruta $placa -Nombre 'PnPCapabilities' -Valor 24 }
    Empezar; Poner $placa 'PnPCapabilities' 0 'DWord'; Poner 'HKLM\SOFTWARE\Prueba' 'V' 1 'DWord'; $Script:EnDisco = $null
    [PruebaReg.Clave]::AntesDeCambiar = { param($Clave, $Valor) if ($Valor -eq 'PnPCapabilities') { $Script:EnDisco = [IO.File]::Exists($Script:RutaRespaldo) -and [IO.File]::ReadAllText($Script:RutaRespaldo).Contains('PnPCapabilities') } }
    try { Aplicar-Ajuste @{ Id = 'red'; Nombre = 'Red'; Acciones = @(@{ T = 'Reg'; Ruta = 'HKLM\SOFTWARE\Prueba'; Nombre = 'V'; Tipo = 'DWord'; Valor = 2 }, @{ T = 'NetPM' }) } } finally { [PruebaReg.Clave]::AntesDeCambiar = $null }
    Comprobar ($Script:EnDisco -eq $true -and (Leer $placa 'PnPCapabilities') -eq 24) 'la energía de la placa de red también queda anotada antes del cambio'
    # Después de aplicar un ajuste, otro que use el mismo valor lo comparte: deshacer uno no le saca el suyo al otro
    Aplicar-Reg -Modulo 'otro' -Ruta 'HKLM\SOFTWARE\Prueba' -Nombre 'V' -Valor 3; $q = (@(Duenios-Reg (Buscar-Resp 'HKLM\SOFTWARE\Prueba|V')) -join '+')
    Deshacer-Modulo 'red' 'x'; $v1 = Leer 'HKLM\SOFTWARE\Prueba' 'V'; Deshacer-Modulo 'otro' 'x'
    Comprobar ($q -eq 'red+otro' -and $v1 -eq 3 -and (Leer 'HKLM\SOFTWARE\Prueba' 'V') -eq 1 -and $Script:Respaldo.Count -eq 0) 'dos ajustes seguidos sobre el mismo valor: lo comparten, y vuelve el original recién al deshacer el último'
    # Con la ventana abierta, antes del primer cambio se mira cómo estaba todo. Después, lo que cambió la persona parecería algo que se perdió solo
    . (Traer 'Ajuste-PorId'); function Revision-Perdidas { $Script:YaComparado = $true; [void]$Script:AlComparar.Add([string](Leer 'HKLM\SOFTWARE\Prueba' 'V')) }
    $aj = @{ Id = 'uno'; Nombre = 'Uno'; Acciones = @(@{ T = 'Reg'; Ruta = 'HKLM\SOFTWARE\Prueba'; Nombre = 'V'; Tipo = 'DWord'; Valor = 0 }) }; $Script:Ajustes = @($aj); $Script:Ventana = 'abierta'
    try { $v = @(foreach ($que in 'aplicar', 'deshacer') {
        Empezar; Poner 'HKLM\SOFTWARE\Prueba' 'V' 1 'DWord'; $Script:AlComparar = [System.Collections.ArrayList]::new(); $Script:YaComparado = ($que -eq 'deshacer'); Aplicar-Ajuste $aj
        if ($que -eq 'deshacer') { $Script:YaComparado = $false; Deshacer-Modulo 'uno' 'Uno' }; '{0} -> {1}' -f ($Script:AlComparar -join '+'), (Leer 'HKLM\SOFTWARE\Prueba' 'V') }) -join ', ' } finally { $Script:Ventana = $null }
    Comprobar ($v -eq '1 -> 0, 0 -> 1') ('al aplicar o deshacer apenas abre la app, primero se compara con la vez anterior ({0})' -f $v)
}

Parte 4 'Valores compartidos: Layers, GPU por juego y opciones de DirectX' {
    $exe = 'C:\Juegos\Juego [Steam] & Co\juego.exe'; $lay = 'HKCU\' + $Script:RutaCompat; $gp = 'HKCU\' + $Script:RutaGpuPref
    $mal = @()
    foreach ($orig in '~ RUNASADMIN HIGHDPIAWARE', '~ RUNASADMIN', '~ WIN7RTM', '$ IgnoreFreeLibrary<x.dll>', '# RUNASADMIN') {
        Empezar; Poner $lay $exe $orig 'String'; $ini = Volcado
        Fijar-PrefJuego 'fso' $exe $true; $con = [string](Leer $lay $exe)
        foreach ($m in @($orig -split '\s+')) { if (@($con -split '\s+') -notcontains $m) { $mal += ('{0} -> {1}' -f $orig, $con) } }
        if (@($con -split '\s+') -notcontains $Script:MarcaFso) { $mal += ('no se puso en ' + $orig) }
        Deshacer-Modulo ('juego-fso:' + $exe) 'x'
        if ((Volcado) -ne $ini) { $mal += ('no vuelve: ' + $orig) }
    }
    Comprobar ($mal.Count -eq 0) ('Sin FSO se suma a RUNASADMIN, HIGHDPIAWARE y otras banderas, y al deshacer queda idéntico' + $(if ($mal.Count) { ' -> ' + ($mal -join ' / ') }))
    # Después de aplicarlo, el usuario marca "Ejecutar como administrador" y recién ahí se deshace desde Historial o Rescate
    Empezar; Poner $lay $exe '~ HIGHDPIAWARE' 'String'; Fijar-PrefJuego 'fso' $exe $true
    Poner $lay $exe ('~ HIGHDPIAWARE {0} RUNASADMIN' -f $Script:MarcaFso) 'String'; Deshacer-Modulo ('juego-fso:' + $exe) 'x'
    Comprobar ([string](Leer $lay $exe) -eq '~ HIGHDPIAWARE RUNASADMIN') ('si después otro programa sumó RUNASADMIN, deshacer desde Historial o Rescate lo conserva: ' + (Leer $lay $exe))
    Empezar; Poner $gp $exe 'SwapEffectUpgradeEnable=0;' 'String'; $ini = Volcado; Fijar-PrefJuego 'gpu' $exe $true; $con = [string](Leer $gp $exe); Deshacer-Modulo ('juego-gpu:' + $exe) 'x'
    Comprobar ($con -match 'SwapEffectUpgradeEnable=0;' -and $con -match 'GpuPreference=2;' -and (Volcado) -eq $ini) 'GPU alta conserva las opciones de DirectX del juego y al deshacer queda idéntico'
    Empezar; Fijar-PrefJuego 'gpu' $exe $true; Poner $gp $exe 'GpuPreference=2;AutoHDREnable=1;' 'String'; Deshacer-Modulo ('juego-gpu:' + $exe) 'x'
    Comprobar ([string](Leer $gp $exe) -eq 'AutoHDREnable=1;') 'si después se activó Auto HDR para ese juego, deshacer lo conserva'
    $mal = @(foreach ($forma in 'Historial', 'su interruptor') {
        Empezar; Poner $gp $exe 'GpuPreference=1;' 'String'; Fijar-PrefJuego 'gpu' $exe $true; Poner $gp $exe 'GpuPreference=2;AutoHDREnable=1;' 'String'
        if ($forma -eq 'Historial') { Deshacer-Modulo ('juego-gpu:' + $exe) 'x' } else { Fijar-PrefJuego 'gpu' $exe $false }
        $f = Pares-Dx (Leer $gp $exe); if ($f['GpuPreference'] -ne '1' -or $f['AutoHDREnable'] -ne '1' -or $Script:Respaldo.Count) { '{0}: {1}' -f $forma, (Leer $gp $exe) }
    })
    Comprobar ($mal.Count -eq 0) ('y la placa que tenía elegida antes (ahorro de energía) vuelve, desde Historial o desde su interruptor' + $(if ($mal.Count) { ' -> ' + ($mal -join ' / ') }))
    # Quitar los ajustes de un juego con el disco lleno: dice que no pudo, y no a continuación que los quitó
    . (Traer 'Quitar-Juego', 'Quitar-PrioridadJuego', '$Script:RutaIfeo'); function Actualizar-PrefsJuegos { }; $Script:Ctl = @{ TxtJuegoRuta = @{ Text = $exe } }
    $q = { '{0}/{1}' -f (Con 'ERROR'), @($Script:Log | Where-Object { $_.StartsWith('OK') -and $_.EndsWith(': ' + $exe) -and $_ -notmatch 'juego-|HKCU' }).Count }
    Empezar; Fijar-PrefJuego 'gpu' $exe $true; $Script:Log.Clear(); Sin-Disco { Quitar-Juego }; $a = & $q; Empezar; Fijar-PrefJuego 'gpu' $exe $true; $Script:Log.Clear(); Quitar-Juego; $b = & $q
    $sinResp = $Script:Respaldo.Count; $ifeo = 'HKLM\' + $Script:RutaIfeo + '\juego.exe\PerfOptions'
    $v = @(foreach ($caso in { Poner $gp $exe 'GpuPreference=2;' 'String' }, { Poner $lay $exe ('~ RUNASADMIN ' + $Script:MarcaFso) 'String' }, { Aplicar-Reg -Modulo 'juego-prio:juego.exe' -Ruta $ifeo -Nombre 'CpuPriorityClass' -Valor 3 }, { Poner $ifeo 'CpuPriorityClass' 3 'DWord' }) {
        Empezar; . $caso; $Script:Log.Clear(); [PruebaReg.Clave]::AntesDeCambiar = { param($c, $v) throw 'acceso denegado' }; try { Quitar-Juego } finally { [PruebaReg.Clave]::AntesDeCambiar = $null }; $x = & $q; $Script:Log.Clear(); Quitar-Juego; '{0} {1}' -f ($x -replace '^[1-9]', '1'), (& $q) }) -join ', '
    Comprobar ($a -eq '1/0' -and $b -eq '0/1' -and $sinResp -eq 0 -and $v -eq '1/0 0/1, 1/0 0/1, 1/0 0/1, 1/0 0/1') ('quitar los ajustes de un juego con el disco lleno o sin permiso: dice que no pudo, y no que los quitó ({0} y {1}; {2})' -f $a, $b, $v)
    $dx = 'DirectXUserGlobalSettings'
    Empezar; Poner $gp $dx 'VRROptimizeEnable=0;AutoHDREnable=0;' 'String'; $ini = Volcado
    Aplicar-Reg -Modulo 'gpu-ventana' -Ruta $gp -Nombre $dx -Valor 'SwapEffectUpgradeEnable=1;VRROptimizeEnable=1;' -Tipo 'String'; Deshacer-Modulo 'gpu-ventana' 'x'; $exacto = ((Volcado) -eq $ini)
    Aplicar-Reg -Modulo 'gpu-ventana' -Ruta $gp -Nombre $dx -Valor 'SwapEffectUpgradeEnable=1;VRROptimizeEnable=1;' -Tipo 'String'
    Poner $gp $dx 'AutoHDREnable=1;SwapEffectUpgradeEnable=1;VRROptimizeEnable=1;' 'String'; Deshacer-Modulo 'gpu-ventana' 'x'
    $f = Pares-Dx (Leer $gp $dx)
    Comprobar ($exacto -and $f['AutoHDREnable'] -eq '1' -and $f['VRROptimizeEnable'] -eq '0' -and -not $f.Contains('SwapEffectUpgradeEnable')) 'opciones globales de DirectX: se repone lo nuestro y queda el Auto HDR que se activó después'
}

# ------------------------------------------------------------------------------------------------ planes de energía
# Se porta como el de verdad: copiar un plan copia su nombre y sus valores, respeta el identificador que se le pide y no admite dos iguales;
# el plan activo no se puede borrar, y pedir una opción que el equipo no tiene es un error.
function powercfg {
    $v = [string]$args[0]; $global:LASTEXITCODE = 0
    Hecho ('PWR ' + ($args -join ' '))
    if ($Script:FallaPwr -contains $v) { $global:LASTEXITCODE = 1; return }
    $nom = { param($G) if ($Script:Planes[$G] -is [string]) { $Script:Planes[$G] } else { 'x' } }
    switch -Regex ($v) {
        'getactivescheme' { return ('GUID de plan de energía: {0}  ({1})' -f $Script:PlanAct, (& $nom $Script:PlanAct)) }
        'duplicatescheme' {
            $de = [string]$args[1]; $g = $(if ($args.Count -gt 2) { [string]$args[2] } else { [guid]::NewGuid().ToString() })
            if (-not $Script:Planes.ContainsKey($de) -or $Script:Planes.ContainsKey($g) -or $Script:FallaPwr -contains $de) { $global:LASTEXITCODE = 1; return }
            $Script:Planes[$g] = $Script:Planes[$de]
            foreach ($k in @($Script:Valores.Keys)) { if ($k.StartsWith($de + '|')) { $Script:Valores[$g + $k.Substring($de.Length)] = @($Script:Valores[$k]) } }
            return ('GUID de plan de energía: {0}  ({1})' -f $g, (& $nom $g))
        }
        '^/setactive$' { if ($Script:Planes.ContainsKey([string]$args[1])) { $Script:PlanAct = [string]$args[1] } else { $global:LASTEXITCODE = 1 } }
        '^/overlaysetactive$' { $Script:Overlay = [string]$args[1] }
        '/changename' { if ($Script:Planes.ContainsKey([string]$args[1])) { $Script:Planes[[string]$args[1]] = [string]$args[2] } else { $global:LASTEXITCODE = 1 } }
        '/delete' {
            $g = [string]$args[1]; if ($Script:PlanAct -eq $g -or -not $Script:Planes.ContainsKey($g)) { $global:LASTEXITCODE = 1; return }
            $Script:Planes.Remove($g); foreach ($k in @($Script:Valores.Keys)) { if ($k.StartsWith($g + '|')) { $Script:Valores.Remove($k) } }
        }
        '/list' { return @($Script:Planes.Keys | Where-Object { $Script:Ocultos -notcontains $_ } | ForEach-Object { 'GUID de plan de energía: {0}  ({1}){2}' -f $_, (& $nom $_), $(if ($_ -eq $Script:PlanAct) { ' *' }) }) }
        '^/q' {
            if (-not $Script:Planes.ContainsKey([string]$args[1])) { $global:LASTEXITCODE = 1; return }
            # Sin más datos, el plan entero: es lo que se lee para saber el estado de cada ajuste
            if ($args.Count -eq 2) { return @(foreach ($k in $Script:Valores.Keys) { if ($k.StartsWith([string]$args[1] + '|')) { '    GUID de configuración de energía: {0}  (x)' -f $k.Split('|')[1]; '    AC: 0x{0:x8}' -f $Script:Valores[$k][0]; '    DC: 0x{0:x8}' -f $Script:Valores[$k][1] } }) }
            $k = '{0}|{1}' -f $args[1], $args[3]; if (-not $Script:Valores.ContainsKey($k)) { $global:LASTEXITCODE = 1; return }
            return @(('AC 0x{0:x8}' -f $Script:Valores[$k][0]), ('DC 0x{0:x8}' -f $Script:Valores[$k][1]))
        }
        'set(ac|dc)valueindex' { $k = '{0}|{1}' -f $args[1], $args[3]; if (-not $Script:Valores.ContainsKey($k)) { $global:LASTEXITCODE = 1; return }; $Script:Valores[$k][$(if ($v -like '*setac*') { 0 } else { 1 })] = [int]$args[4] }
    }
}
Parte 5 'Planes de energía con un powercfg que falla' {
    $eq = $Script:GuidEquilibrado; $max = 'e9a42b02-d5df-448d-aa00-03f14749eb61'; $alto = '8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c'; $mio = '11111111-2222-3333-4444-555555555555'
    function Planes { Empezar; $Script:Planes = @{ $eq = 1; $max = 1; $alto = 1; $mio = 1 }; $Script:PlanAct = $mio; $Script:FallaPwr = @(); $Script:Valores = @{ ('{0}|opcion' -f $mio) = @(5, 6) } }
    Planes; Cambiar-PlanEnergia 'rend'; $puesto = $Script:PlanAct; Deshacer-Modulo 'rend' 'x'
    Comprobar ($puesto -ne $mio -and $Script:PlanAct -eq $mio -and $Script:Planes.Count -eq 4 -and $Script:Respaldo.Count -eq 0) 'Máximo rendimiento: se activa y al deshacer vuelve el plan de antes, sin restos'
    Planes; Cambiar-PlanEnergia 'rend'; $suyo = $Script:PlanAct; $Script:PlanAct = $eq; Cambiar-PlanEnergia 'rend'; $re = $Script:PlanAct; Deshacer-Modulo 'rend' 'x'
    Comprobar ($re -eq $suyo -and $Script:PlanAct -eq $mio) 'si después se cambió de plan a mano, se puede volver a activar y deshacer sigue volviendo al original'
    Planes; $Script:FallaPwr = @('/setactive'); Cambiar-PlanEnergia 'rend'
    Comprobar ($Script:Respaldo.Count -eq 0 -and (Con 'ERROR') -ge 1 -and (Con 'OK') -eq 0) 'si Windows no deja activarlo no dice que lo activó ni queda anotado'
    Planes; Cambiar-PlanEnergia 'rend'; $Script:FallaPwr = @('/setactive'); Deshacer-Modulo 'rend' 'x'; $q = $Script:Respaldo.Count; $Script:FallaPwr = @(); Deshacer-Modulo 'rend' 'x'
    Comprobar ($q -eq 1 -and $Script:Respaldo.Count -eq 0 -and $Script:PlanAct -eq $mio) 'si falla al deshacer, el plan original sigue anotado para reintentar'
    # Una política de la empresa fija el plan: Windows rechaza siempre el cambio
    Planes; $Script:FallaPwr = @('/setactive'); 1..3 | ForEach-Object { Cambiar-PlanEnergia 'rend' }; $a = $Script:Planes.Count
    Planes; Cambiar-PlanEnergia 'rend'; $Script:PlanAct = $mio; $Script:FallaPwr = @('/setactive'); Deshacer-Modulo 'rend' 'x'
    Comprobar ($a -eq 4 -and $Script:Respaldo.Count -eq 0 -and $Script:PlanAct -eq $mio) 'con el plan fijado por una política, tres intentos no dejan planes sueltos, y si el original ya está puesto deshacer termina bien'
    Planes; Cambiar-PlanEnergia 'rend'; $Script:Planes.Remove($mio); Deshacer-Modulo 'rend' 'x'
    Comprobar ($Script:PlanAct -eq $eq -and $Script:Respaldo.Count -eq 0) 'si el plan original ya no existe, queda Equilibrado'
    $ac = @{ Nombre = 'Plan de prueba'; Desc = 'x'; Base = $max; Base2 = $alto; Ajustes = @() }
    Planes; Crear-PlanEnergia 'plan' $ac; $n1 = $Script:PlanAct; $Script:PlanAct = $eq; $Script:Planes.Remove($n1); Crear-PlanEnergia 'plan' $ac; $n2 = $Script:PlanAct; Deshacer-Modulo 'plan' 'x'
    Comprobar ($n1 -eq $Script:GuidPlanChauri -and $n2 -eq $n1 -and $Script:PlanAct -eq $eq -and $Script:Planes.Count -eq 4 -and $Script:Respaldo.Count -eq 0) 'plan propio que alguien borró: se crea de nuevo, con el mismo identificador, y deshacer vuelve al que estaba puesto'
    Planes; $Script:FallaPwr = @('/setactive'); Crear-PlanEnergia 'plan' $ac
    Comprobar ($Script:Respaldo.Count -eq 0 -and (Con 'OK') -eq 0 -and (Con 'ERROR') -ge 1) 'plan propio que no se puede activar: no queda anotado como creado'
    $po = @{ Sub = 'sub'; Set = 'opcion'; AC = 1; DC = 2; Desc = 'Una opción' }
    Planes; Ajustar-Potencia 'pot' $po; $k = '{0}|opcion' -f $mio; $ap = $Script:Valores[$k] -join ','; Deshacer-Modulo 'pot' 'x'
    Comprobar ($ap -eq '1,2' -and ($Script:Valores[$k] -join ',') -eq '5,6') 'una opción del plan: se aplica y vuelve exacta'
    Planes; $Script:FallaPwr = @('/setdcvalueindex'); Ajustar-Potencia 'pot' $po
    Comprobar ($Script:Respaldo.Count -eq 0 -and ($Script:Valores[$k] -join ',') -eq '5,6') 'si Windows rechaza la mitad (batería), la otra mitad vuelve a como estaba'
    Planes; Ajustar-Potencia 'pot' $po; $Script:FallaPwr = @('/setacvalueindex'); Deshacer-Modulo 'pot' 'x'
    Comprobar ($Script:Respaldo.Count -eq 1) 'si falla al deshacer una opción, sigue anotada'
}

# ------------------------------------------------------------------------------------------------ modo rescate
Parte 6 'Rescate: lo que hace y lo que dice al terminar' {
    # El bloque real de -DeshacerTodo, con la salida, la espera de Enter y lo que toca Windows reemplazados
    $bl = $ast.Find({ param($n) $n -is [System.Management.Automation.Language.IfStatementAst] -and $n.Clauses[0].Item1.Extent.Text -eq '$DeshacerTodo' -and $n.Extent.Text -match 'Read-Host' }, $true)
    if (-not $bl) { throw 'no se encontró el modo rescate' }
    $rescate = [scriptblock]::Create(($bl.Extent.Text -replace '(?m)^(\s*)exit\s+(.+)$', '$1throw (''SALIDA '' + ($2))'))
    function Read-Host { }
    function Write-Host { param($Object, $ForegroundColor, [switch]$NoNewline) [void]$Script:Pantalla.Add(('{0}: {1}' -f $ForegroundColor, $Object)) }
    function Stop-ScheduledTask { param($TaskPath, $TaskName, $ErrorAction) }
    function Unregister-ScheduledTask { param($TaskPath, $TaskName, $Confirm, $ErrorAction) if ($TaskName -eq 'Rebelde') { throw 'acceso denegado' }; $Script:TareasFalsas.Remove($TaskPath + $TaskName) }
    function Quitar-CarpetaTareasVacia { }
    function Restaurar-PlanVigia { }
    function Volver-HzBateria { }
    function Estado-ModoPresentacion { return $false }
    $Script:Planes = @{ $Script:GuidEquilibrado = 'Equilibrado' }; $Script:PlanAct = $Script:GuidEquilibrado; $Script:FallaPwr = @(); $Script:Valores = @{}
    $Script:RutaSesion = Join-Path $carp 'modo-partida-estado.json'
    $Script:Ajustes = @(); $DeshacerTodo = $true
    function Correr-Rescate {
        $Script:Pantalla = [System.Collections.ArrayList]::new()
        $g = $Script:Respaldo; $Script:Respaldo = [System.Collections.ArrayList]::new(); $Script:RespaldoTexto = ''; $Script:RespaldoSello = ''
        $s = 'sin salida'; try { . $rescate } catch { $s = $_.Exception.Message }
        return $s
    }
    $res = @{}
    Empezar; Desactivar-Tarea 'm' '\Prueba\Una'; $Script:TareasFalsas['\OptimizadorChauri\Revision'] = 'Ready'; [IO.File]::WriteAllText((Join-Path $carp 'estado-anterior.json'), '{}'); [IO.File]::WriteAllText((Join-Path $carp 'ultima-optimizacion.json'), '{}')
    $s = Correr-Rescate
    $res['todo bien'] = ($s -eq 'SALIDA 0' -and $Script:TareasFalsas['\Prueba\Una'] -eq 'Ready' -and -not $Script:TareasFalsas.ContainsKey('\OptimizadorChauri\Revision') -and @($Script:Pantalla | Where-Object { $_ -like 'Yellow*' }).Count -eq 0 -and -not [IO.File]::Exists((Join-Path $carp 'estado-anterior.json')) -and -not [IO.File]::Exists((Join-Path $carp 'ultima-optimizacion.json')))
    Empezar; Desactivar-Tarea 'm' '\Prueba\Una'; Poner 'HKLM\SOFTWARE\Prueba' 'V' 1 'DWord'; Aplicar-Reg -Modulo 'n' -Ruta 'HKLM\SOFTWARE\Prueba' -Nombre 'V' -Valor 0
    [IO.File]::WriteAllText((Join-Path $carp 'ultima-optimizacion.json'), '{}'); $Script:Programador = 'Stopped'
    $s = Correr-Rescate
    $res['modo seguro'] = ($s -eq 'SALIDA 1' -and (Leer 'HKLM\SOFTWARE\Prueba' 'V') -eq 1 -and @(Registros-DeModulo 'm').Count -eq 1 -and @($Script:Pantalla | Where-Object { $_ -like 'Yellow*' }).Count -ge 2 -and [IO.File]::Exists((Join-Path $carp 'ultima-optimizacion.json')))
    $Script:Programador = 'Running'; $s = Correr-Rescate
    $res['segunda vuelta'] = ($s -eq 'SALIDA 0' -and $Script:TareasFalsas['\Prueba\Una'] -eq 'Ready')
    Empezar; $Script:TareasFalsas['\OptimizadorChauri\Rebelde'] = 'Ready'; $Script:TareasFalsas['\OptimizadorChauri\Zeta'] = 'Ready'; $s = Correr-Rescate
    $res['tarea rebelde'] = ($s -eq 'SALIDA 1' -and -not $Script:TareasFalsas.ContainsKey('\OptimizadorChauri\Zeta'))
    Empezar; Desactivar-Tarea 'm' '\Prueba\Una'; $fs = [IO.File]::Open($Script:RutaRespaldo, 'Open', 'Read', 'None'); try { $s = Correr-Rescate } finally { $fs.Dispose() }
    $res['respaldo tomado'] = ($s -eq 'SALIDA 1' -and @($Script:Pantalla | Where-Object { $_ -like 'Red*' }).Count -eq 1)
    # Se puede leer pero no escribir (el disco lleno, por ejemplo): todo vuelve, pero no quedó guardado que volvió
    Empezar; Poner 'HKLM\SOFTWARE\Prueba' 'V' 1 'DWord'; Aplicar-Reg -Modulo 'n' -Ruta 'HKLM\SOFTWARE\Prueba' -Nombre 'V' -Valor 0; $fs = [IO.File]::Open($Script:RutaRespaldo, 'Open', 'Read', 'Read'); try { $s = Correr-Rescate } finally { $fs.Dispose() }
    $res['sin guardar'] = ($s -eq 'SALIDA 1' -and (Leer 'HKLM\SOFTWARE\Prueba' 'V') -eq 1 -and @($Script:Pantalla | Where-Object { $_ -like 'Green*' }).Count -eq 0)
    Empezar; [IO.File]::WriteAllText($Script:RutaRespaldo, ''); $s = Correr-Rescate
    $res['respaldo perdido'] = ($s -eq 'SALIDA 1' -and @($Script:Pantalla | Where-Object { $_ -like 'Yellow*rstrui*' }).Count -eq 1)
    Empezar; [void]$Script:Respaldo.Add((Reg 'v' 'm' 1 0 'HKU\S-1-5-18\Prueba')); $Script:Respaldo[0].Ruta = 'HKCU\Prueba'; $Script:Respaldo[0].Id = 'HKCU\Prueba|v'; $Script:Respaldo[0] | Add-Member Fecha '2026-01-01 10:00' -Force; $Script:Respaldo[0] | Add-Member Sid 'S-1-5-21-1-2-3-1009' -Force; Guardar-Respaldo
    function Cuenta-Abierta { return $false }
    function Test-Path { param($LiteralPath, $Path) if ([string]$LiteralPath -like '*ProfileList*') { return $true }; return [IO.File]::Exists($LiteralPath) }
    $s = Correr-Rescate; Remove-Item function:Test-Path
    $res['otra cuenta'] = ($s -eq 'SALIDA 1' -and $Script:Respaldo.Count -eq 1 -and @($Script:Pantalla | Where-Object { $_ -like 'Yellow*Rescate-ChauriTune.bat*' }).Count -eq 1 -and $null -eq (Leer 'HKCU\Prueba' 'v'))
    # -DeshacerUltima, desde la consola
    . (Traer 'Ejecutar-Consola'); foreach ($n in 'Cargar-Config', 'Detectar-Hardware', 'Detectar-Extras', 'Cargar-Ultima') { Set-Item -Path ('function:' + $n) -Value {} }
    $Ayuda = $false; $Aplicar = $false; $DeshacerUltima = $true; $Script:Hw = @{ CpuNombre = 'x'; GpuDetalle = @(); Vpn = @() }; $Script:Ultima = $null; $Script:VersionScript = 'x'
    Empezar; Poner 'HKLM\SOFTWARE\Prueba' 'V' 1 'DWord'; Aplicar-Reg -Modulo 'n' -Ruta 'HKLM\SOFTWARE\Prueba' -Nombre 'V' -Valor 0; $fs = [IO.File]::Open($Script:RutaRespaldo, 'Open', 'Read', 'None'); Olvidar; try { $s1 = Ejecutar-Consola } finally { $fs.Dispose() }; Olvidar; $s2 = Ejecutar-Consola
    $res['consola'] = ($s1 -eq 1 -and $s2 -eq 0); $Script:Consola = $false; $Script:Simulacion = $false
    Remove-Item function:Write-Host
    Comprobar $res['todo bien'] 'todo se pudo deshacer: "Listo" y código 0, sin tareas propias ni "optimizaciones perdidas"'
    Comprobar $res['modo seguro'] 'Modo seguro: deshace lo que puede, dice lo que quedó, no lo olvida y termina con código 1'
    Comprobar $res['segunda vuelta'] '   y al repetirlo en modo normal termina el resto'
    Comprobar $res['tarea rebelde'] 'una tarea propia que no se deja quitar no frena a las demás, y se avisa'
    Comprobar $res['respaldo tomado'] 'respaldo tomado por otro programa: lo dice en vez de "no hay cambios para deshacer"'
    Comprobar $res['sin guardar'] 'respaldo que no se puede escribir: los valores vuelven, y no dice "Listo" porque no pudo anotarlo'
    Comprobar $res['consola'] '-DeshacerUltima con el respaldo tomado por otro programa: termina con código 1, no con "no hay nada para deshacer"'
    Comprobar $res['respaldo perdido'] 'respaldo dañado y sin copia sana: lo dice y explica cómo volver atrás'
    Comprobar $res['otra cuenta'] 'cambios de otra cuenta de Windows: no se tocan los de esta, y se dice desde dónde deshacerlos'
}

# ------------------------------------------------------------------------------------------------ Salud: PATH y proxy
Parte 7 'Salud: PATH (REG_EXPAND_SZ, comillas, discos que no están) y proxy' {
    . (Traer 'Leer-ValorReg', 'Falta-Carpeta', 'Unidad-Fija', 'Expandir-Entorno', 'Revisar-PathWin', 'Corregir-Path', 'Partir-Path', 'Puerto-Atendido', 'Revisar-Proxy', '$Script:RutasPath', '$Script:RutaInternet')
    function Tipo([string]$Ruta, [string]$N) { $b = Obtener-Base $Ruta; return [string]$b.Base.OpenSubKey($b.Sub).GetValueKind($N) }
    $usu = $Script:RutasPath[0].R; $maq = $Script:RutasPath[1].R
    $libre = @([char[]](90..68) | Where-Object { -not [IO.Directory]::Exists("$($_):\") })[0]
    Empezar
    $con = Join-Path $carp 'Con ; punto y coma\bin'; $java = Join-Path $carp 'jdk-21'; $viva = Join-Path $carp 'viva [x64]'; $no = Join-Path $carp 'no-existe'
    foreach ($x in $con, "$java\bin", $viva) { [void][IO.Directory]::CreateDirectory($x) }
    # JAVA_HOME cambió después de abrir la app: este proceso sigue viendo la carpeta vieja, que ya no está
    Poner $maq 'PRUEBA_JAVA' $java 'String'; $env:PRUEBA_JAVA = Join-Path $carp 'jdk-17-viejo'
    $orig = '%SystemRoot%\system32;"' + $con + '";' + $viva + '\;' + $viva + ';;%PRUEBA_JAVA%\bin;' + $no + ';' + $libre + ':\disco apagado\bin;\\servidor\compartido\bin;relativa\bin;%NO_DEFINIDA%\bin;"' + $no + ' 2";%SystemRoot%\'
    Poner $maq 'Path' $orig 'ExpandString'; $ini = Volcado
    $f = @(Revisar-PathWin)
    Comprobar ($f.Count -eq 2 -and $f[0].Entrada -ceq $no -and $f[1].Entrada -ceq ('"' + $no + ' 2"')) ('solo marca las que faltan de verdad: ni la que tiene ";" entre comillas, ni las que terminan en barra o están repetidas, ni la de %JAVA_HOME% que cambió, ni un disco apagado, la red o una variable sin definir ({0})' -f (@($f | ForEach-Object { $_.Entrada }) -join ' | '))
    Corregir-Path $f; $q = [string](Leer $maq 'Path')
    Comprobar ($q -ceq $orig.Replace($no + ';', '').Replace('"' + $no + ' 2";', '') -and (Tipo $maq 'Path') -eq 'ExpandString' -and $q.StartsWith('%SystemRoot%\system32;')) 'al corregir, el resto queda letra por letra y sigue siendo REG_EXPAND_SZ: %SystemRoot% no se expande'
    Deshacer-Modulo 'entorno-path' 'x'
    Comprobar ((Volcado) -ceq $ini -and (Tipo $maq 'Path') -eq 'ExpandString') 'al deshacer queda idéntico, con su tipo'
    Empezar; [void][IO.Directory]::CreateDirectory($viva); Poner $usu 'Path' ('"C:\comillas sin cerrar;' + $viva + ';' + $no) 'String'; $ini = Volcado
    $f = @(Revisar-PathWin); Corregir-Path $f; $q = [string](Leer $usu 'Path'); $t = Tipo $usu 'Path'; Deshacer-Modulo 'entorno-path' 'x'
    Comprobar ($f.Count -eq 1 -and $q -ceq ('"C:\comillas sin cerrar;' + $viva) -and $t -eq 'String' -and (Volcado) -ceq $ini) 'con comillas sin cerrar no se rompe, y un PATH guardado como REG_SZ sigue siendo REG_SZ'
    # Después de corregirlo, un instalador sumó una carpeta con %variable% y lo pasó a REG_EXPAND_SZ
    Empezar; Poner $usu 'Path' ($viva + ';' + $no) 'String'; Corregir-Path @(Revisar-PathWin); Poner $usu 'Path' ($viva + ';%LOCALAPPDATA%\Programs\nuevo') 'ExpandString'; Deshacer-Modulo 'entorno-path' 'x'; $q = [string](Leer $usu 'Path')
    Comprobar ((Tipo $usu 'Path') -eq 'ExpandString' -and $q.Contains('%LOCALAPPDATA%\Programs\nuevo') -and $q.Contains($no) -and $q.Contains($viva)) 'si después pasó a REG_EXPAND_SZ, al deshacer sigue siéndolo: como REG_SZ, sus %variables% dejarían de valer'
    $otras = @([IO.DriveInfo]::GetDrives() | Where-Object { $_.DriveType -ne [IO.DriveType]::Fixed } | ForEach-Object { $_.Name.Substring(0, 1) })
    Comprobar ((Unidad-Fija $env:SystemDrive.Substring(0, 1)) -and -not (Unidad-Fija ([string]$libre)) -and @($otras | Where-Object { Unidad-Fija $_ }).Count -eq 0) ('solo juzga discos fijos conectados ({0} extraíbles o de red en esta PC, ninguno cuenta)' -f $otras.Count)
    # Proxy local: un puerto de verdad, abierto solo hacia esta misma PC
    Empezar
    $oye = [Net.Sockets.TcpListener]::new([Net.IPAddress]::Loopback, 0); $oye.Start(); $pto = $oye.LocalEndpoint.Port
    try {
        Poner $Script:RutaInternet 'ProxyEnable' 1 'DWord'; Poner $Script:RutaInternet 'ProxyServer' ('http=127.0.0.1:{0};https=127.0.0.1:{0}' -f $pto) 'String'
        $a = Revisar-Proxy
        function Get-NetTCPConnection { throw 'El término no se reconoce' }
        $b = Revisar-Proxy
        Remove-Item function:Get-NetTCPConnection
    } finally { $oye.Stop() }
    $c = Revisar-Proxy
    Comprobar ($a.Activo -and $a.Local -and $a.Escucha -and $a.Programa -eq (Get-Process -Id $PID).ProcessName) ('proxy local: dice qué programa lo atiende ({0})' -f $a.Programa)
    Comprobar ($b.Escucha -and $b.Programa -eq '') 'en un Windows sin el módulo de red no dice que nadie lo atiende (sería invitar a apagar un filtro o una VPN)'
    Comprobar ($c.Activo -and -not $c.Escucha) 'cuando el programa se cierra, avisa que nadie lo atiende'
}

# ------------------------------------------------------------------------------------------------ corchetes
Parte 8 'Carpetas y nombres con [corchetes], & y punto y coma' {
    . (Traer 'Archivos-De', 'Archivos-SinEnlaces', 'Tamano-Rutas', 'Texto-Tamano', 'Borrar-Archivos', 'Borrar-Carpeta', 'Correr-Siempre', 'Copiar-Archivos', 'Faltan-EnCopia', 'Revisar-Copia', 'Avisar-CopiaIncompleta', 'Restaurar-Dns')
    Empezar; $Script:Ocupado = $false
    # "[Steam]" es también un comodín que significa "una sola letra: S, t, e, a o m"
    $jg = Join-Path $carp 'Juego [Steam] & Co (v1.2)'; $otro = Join-Path $carp 'Juego S & Co (v1.2)'
    foreach ($x in "$jg\sub [2]", $otro) { [void][IO.Directory]::CreateDirectory($x) }
    [IO.File]::WriteAllText("$jg\a.txt", 'hola'); [IO.File]::WriteAllText("$jg\sub [2]\b[1].txt", 'hola'); [IO.File]::WriteAllText("$otro\c.txt", 'no me borres')
    $t = Tamano-Rutas @($jg)
    Comprobar ($t.N -eq 2 -and $t.B -eq 8) 'medir una carpeta con corchetes cuenta lo suyo, y no la carpeta parecida'
    Borrar-Archivos @(Archivos-De @("$jg\sub [2]")) 'Prueba'; $uno = [IO.File]::Exists("$jg\sub [2]\b[1].txt"); Borrar-Carpeta $jg
    Comprobar (-not $uno -and -not [IO.Directory]::Exists($jg) -and [IO.File]::Exists("$otro\c.txt")) 'y al limpiar se borra esa y no la otra'
    # Copia antes de formatear, con el destino adentro de lo que se copia (robocopy de verdad, en la carpeta temporal)
    $doc = Join-Path $carp 'Mis [Documentos] & más; 100%'; $res = Join-Path $doc 'Copias\ChauriTune-Respaldo-X'
    [void][IO.Directory]::CreateDirectory("$doc\trabajo [2026]"); [void][IO.Directory]::CreateDirectory($res); [IO.File]::WriteAllText("$doc\trabajo [2026]\uno.txt", '1'); [IO.File]::WriteAllText("$doc\dos.txt", '2')
    $Script:Ctl = @{ ChkRespNavegadores = @{ IsChecked = $false } }; foreach ($k in 'Escritorio', 'Documentos', 'Descargas', 'Imagenes', 'Musica', 'Videos', 'Partidas') { $Script:Ctl['ChkResp' + $k] = @{ IsChecked = ($k -eq 'Documentos') } }
    function Obtener-CarpetaRespaldo { return $res }
    function Carpeta-Usuario { param($Clave) return $doc }
    function Aviso { param($Texto, $Icono) $Script:UltimoAviso = [string]$Icono }
    $rl = [Diagnostics.Stopwatch]::StartNew(); Copiar-Archivos -SinAbrir
    $hay = @(Get-ChildItem -LiteralPath $res -Recurse -File | ForEach-Object { $_.FullName.Substring($res.Length + 1) } | Sort-Object)
    Comprobar ((@($hay | ForEach-Object { $_ -replace '^(Documentos|Documents)\\', '' }) -join '|') -eq 'dos.txt|trabajo [2026]\uno.txt' -and $Script:FallasCopia -eq 0 -and $rl.Elapsed.TotalSeconds -lt 30) ('copiar Documentos a una carpeta que está adentro de Documentos termina y no se copia a sí misma ({0} archivos, {1:N1} s)' -f $hay.Count, $rl.Elapsed.TotalSeconds)
    # Una carpeta de Documentos que en realidad está en otro lado (un enlace): robocopy no la copia. Y otra que apunta a algo que sí se copió.
    $fuera = Join-Path $carp 'otro lugar\Proyectos'; [void][IO.Directory]::CreateDirectory($fuera); [IO.File]::WriteAllText("$fuera\importante.txt", '3')
    $enl = @("$doc\Proyectos", "$doc\acceso a trabajo"); & "$env:SystemRoot\System32\cmd.exe" /d /c "mklink /J `"$($enl[0])`" `"$fuera`" & mklink /J `"$($enl[1])`" `"$doc\trabajo [2026]`"" 2>&1 | Out-Null
    # Un disco montado en una carpeta y un enlace a la red (a esta misma PC, y a nada), que tampoco se copian; y un nombre que termina en punto, que sí
    $enl += "$doc\Disco de datos", "$doc\De la red"; $cmd = { param($L) $ErrorActionPreference = 'Continue'; & "$env:SystemRoot\System32\cmd.exe" /d /c $L 2>&1 | Out-Null }
    & $cmd "mklink /D `"$($enl[2])`" \\?\Volume{11111111-2222-3333-4444-555555555555}\ & mklink /D `"$($enl[3])`" \\127.0.0.1\nada\cosa & mkdir `"\\?\$doc\Serie S01.`" & echo x> `"\\?\$doc\Serie S01.\video.txt`" & mkdir `"$doc\apuntes`" & echo x> `"$doc\apuntes\desktop.ini`" & echo x> `"\\?\$doc\apuntes\nota.`""
    $res2 = Join-Path $carp 'Copia 2'; [void][IO.Directory]::CreateDirectory($res2); function Obtener-CarpetaRespaldo { return $res2 }
    $Script:Log.Clear(); $Script:UltimoAviso = ''
    try { Copiar-Archivos -SinAbrir; $f2 = $Script:FallasCopia; $er = @($Script:Log | Where-Object { $_ -like 'ERROR*' }); $av = @($Script:Log | Where-Object { $_ -like 'AVISO*' }) -join ' / '; Avisar-CopiaIncompleta $res2 } finally { foreach ($x in $enl) { if ([IO.Directory]::Exists($x)) { [IO.Directory]::Delete($x) } } }   # borra el enlace, no lo de adentro
    Comprobar ($f2 -eq 1 -and $er.Count -eq 1 -and $er[0].Contains($fuera) -and -not $er[0].Contains('acceso a trabajo') -and $Script:UltimoAviso -eq 'Warning' -and [IO.File]::Exists("$fuera\importante.txt")) ('una carpeta que es un enlace a otro lado no se copia: lo dice antes de formatear, con su lugar; y si apunta a algo que sí se copió, no{0}' -f $(if ($er.Count -ne 1) { ' -> ' + ($er -join ' / ') }))
    $pto = @([IO.Directory]::GetDirectories($res2, 'Serie*', 'AllDirectories')).Count; foreach ($x in $doc, (@([IO.Directory]::GetDirectories($res2))[0])) { & $cmd "rd /s /q `"\\?\$x\Serie S01.`" & rd /s /q `"\\?\$x\apuntes`"" }
    Comprobar ($av.Contains('Disco de datos') -and $av.Contains('\\127.0.0.1\nada\cosa')) 'un disco montado en una carpeta y un enlace a la red tampoco se copian: los nombra'
    Comprobar ($pto -eq 1 -and -not (($er -join ' ') + $av -match 'Serie S01|nota')) 'y una carpeta o un archivo cuyo nombre termina en punto se copian, y no los da por perdidos'
    function Obtener-CarpetaRespaldo { return $res }
    function Carpeta-Usuario { param($Clave) return (Join-Path $carp 'disco que se desconectó') }
    $Script:UltimoAviso = ''; $Script:Log.Clear(); Copiar-Archivos -SinAbrir; $f1 = $Script:FallasCopia; Avisar-CopiaIncompleta $res
    Comprobar ($f1 -eq 1 -and $Script:UltimoAviso -eq 'Warning' -and (Con 'ERROR') -eq 1 -and @($Script:Log | Where-Object { $_ -like 'OK*' }).Count -eq 0) 'si una carpeta marcada no está, la copia se cuenta como incompleta y se avisa antes de formatear'
    # Los archivos que se dejan en el Escritorio, con el Escritorio en una carpeta con corchetes
    $esc = Join-Path $carp 'OneDrive [Empresa]\Escritorio'; [void][IO.Directory]::CreateDirectory($esc)
    function Start-Process { }
    $enEsc = { param($Nombre) $x = $Script:Defs[$Nombre]; if (-not $x.Contains("[Environment]::GetFolderPath('Desktop')")) { throw ($Nombre + ' ya no usa el Escritorio') }; [scriptblock]::Create($x.Replace("[Environment]::GetFolderPath('Desktop')", '$esc')) }
    . (& $enEsc 'Guardar-Guia'); . (& $enEsc 'Generar-InformeSoporte')
    $Script:GuiaTexto = 'guía de prueba'; $Script:Ajustes = @(); $Script:EstadoAj = @{}; $Script:VersionScript = 'x'; $Script:Hw = @{ Info = @(); Alertas = @() }; $Script:RutaScript = $Script:RutaProbada
    [IO.File]::WriteAllText((Join-Path $carp 'config.json'), '{}')
    # El informe se arma en una carpeta temporal con la fecha en el nombre: la de esta prueba, no la de todos
    $tIni = $env:TEMP, $env:TMP; $env:TEMP = $carp; $env:TMP = $carp
    $Script:Log.Clear(); try { Guardar-Guia; Generar-InformeSoporte } finally { $env:TEMP = $tIni[0]; $env:TMP = $tIni[1] }
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $z = @(Get-ChildItem -LiteralPath $esc -Filter '*.zip' | ForEach-Object { $q = [IO.Compression.ZipFile]::OpenRead($_.FullName); try { $q.Entries | ForEach-Object { $_.FullName } } finally { $q.Dispose() } })
    Comprobar (@(Get-ChildItem -LiteralPath $esc -Filter '*.txt').Count -eq 1 -and $z -contains 'informe.txt' -and $z -contains 'config.json' -and (Con 'ERROR') -eq 0) ('la guía y el informe para soporte se guardan igual{0}' -f $(if (Con 'ERROR') { ' -> ' + (@($Script:Log | Where-Object { $_ -like 'ERROR*' }) -join ' / ') }))
    Remove-Item function:Start-Process
    $Script:Hw = @{ CpuX3DDual = $false; CpuHibrido = $false }
    # DNS: Windows toma el nombre de la conexión como comodín
    $Script:Conexiones = @{ 'Wi-Fi [5G]' = 'de antes'; 'Wi-Fi 5' = 'de otra' }
    function Get-NetAdapter { param([switch]$IncludeHidden, $ErrorAction) }
    function Clear-DnsClientCache { }
    function Set-DnsClientServerAddress { param($InterfaceAlias, [switch]$ResetServerAddresses, $ServerAddresses, $ErrorAction) $c = @($Script:Conexiones.Keys | Where-Object { $_ -like $InterfaceAlias }); if ($c.Count -eq 0) { throw 'no se encontró' }; foreach ($n in $c) { $Script:Conexiones[$n] = $(if ($ResetServerAddresses) { 'automático' } else { $ServerAddresses -join ',' }) } }
    $Script:Log.Clear(); Restaurar-Dns ([pscustomobject]@{ Id = 'DNS|x'; Interfaz = 'Wi-Fi [5G]'; Direcciones = @('9.9.9.9'); EraDhcp = $false })
    Comprobar ($Script:Conexiones['Wi-Fi [5G]'] -eq '9.9.9.9' -and $Script:Conexiones['Wi-Fi 5'] -eq 'de otra' -and (Con 'OK') -eq 1) 'restaurar el DNS de una conexión llamada "Wi-Fi [5G]" la encuentra, y no toca "Wi-Fi 5"'
    # La placa que lo tenía no está conectada (un Wi-Fi USB) y hoy otra usa su nombre: se corrige en su configuración guardada
    Empezar; $gd = '{AAAAAAAA-1111-2222-3333-444444444444}'; $if4 = 'HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces\' + $gd; Poner $if4 'NameServer' '1.1.1.1,1.0.0.1' 'String'
    $Script:Conexiones = @{ 'Wi-Fi' = 'de otra placa' }; function Get-NetAdapter { param([switch]$IncludeHidden, $ErrorAction) [pscustomobject]@{ Name = 'Wi-Fi'; InterfaceGuid = '{BBBBBBBB-1111-2222-3333-444444444444}' } }
    $rd = [pscustomobject]@{ Id = 'DNS|Wi-Fi'; Interfaz = 'Wi-Fi'; Guid = $gd; Direcciones = @(); EraDhcp = $true }; Restaurar-Dns $rd; $a = [string](Leer $if4 'NameServer'); $rd.EraDhcp = $false; $rd.Direcciones = @('192.168.0.9'); Restaurar-Dns $rd
    Comprobar ($a -eq '' -and [string](Leer $if4 'NameServer') -eq '192.168.0.9' -and $Script:Conexiones['Wi-Fi'] -eq 'de otra placa' -and $Script:FallosDeshacer.Count -eq 0) 'y si esa placa ya no está conectada, se corrige su configuración guardada en vez de cambiarle el DNS a la que hoy tiene ese nombre'
    # Una placa deshabilitada figura en la lista, pero en la red Windows no la encuentra. Cualquier otro error sigue pendiente
    $noEsta = [System.Management.Automation.ErrorRecord]::new([Exception]::new('No se encontraron objetos'), 'CmdletizationQuery_NotFound_InterfaceAlias', 'ObjectNotFound', 'Wi-Fi')
    function Get-NetAdapter { param([switch]$IncludeHidden, $ErrorAction) [pscustomobject]@{ Name = 'Wi-Fi'; InterfaceGuid = $gd } }; function Set-DnsClientServerAddress { throw $Script:FallaDns }
    $v = @(foreach ($x in $noEsta, 'acceso denegado') { Empezar; Poner $if4 'NameServer' '1.1.1.1' 'String'; $Script:FallosDeshacer.Clear(); $Script:FallaDns = $x; Restaurar-Dns ([pscustomobject]@{ Id = 'DNS|Wi-Fi'; Interfaz = 'Wi-Fi'; Guid = $gd; Direcciones = @(); EraDhcp = $true }); '[{0}] {1}' -f (Leer $if4 'NameServer'), $Script:FallosDeshacer.Count }) -join ', '
    Comprobar ($v -eq '[] 0, [1.1.1.1] 1') ('placa de red deshabilitada: su DNS también vuelve, en vez de pedir que reinicies una y otra vez ({0})' -f $v)
    # Un programa roto: dice qué carpeta va a la papelera, y nunca una carpeta personal, aunque esté en otro disco
    . (Traer 'Carpeta-Borrable', 'Forzar-Eliminacion', 'Exportar-Programas'); $fotos = Join-Path $carp 'otro disco\Fotos'; $prog = Join-Path $carp 'otro disco\Programa viejo'; foreach ($x in $fotos, $prog) { [void][IO.Directory]::CreateDirectory($x) }
    function Carpeta-Usuario { param($Clave) if ($Clave -eq 'Imagenes') { return $fotos }; return (Join-Path $carp 'no hay') }
    $Script:InstCache = @(); $roto = [pscustomobject]@{ N = 'Viejo'; Tipo = 'Programa'; Clave = 'HKLM:\SOFTWARE\Prueba'; Loc = $prog; Prot = $false; Motivo = '' }
    function Seleccion-Des { return $roto }; function Confirmar { param($M) $Script:Pregunta = [string]$M; return $false }; $Script:Pregunta = ''   # y se contesta que no
    $b = @((Carpeta-Borrable $prog $roto), (Carpeta-Borrable $fotos $roto), (Carpeta-Borrable (Split-Path $fotos -Parent) $roto)) -join ','; Forzar-Eliminacion
    Comprobar ($b -eq 'True,False,False' -and $Script:Pregunta.Contains($prog)) ('forzar la eliminación de un programa: pregunta nombrando su carpeta, y no acepta una carpeta personal ni la que la contiene, aunque estén en otro disco ({0})' -f $b)
    function Buscar-Winget { return [pscustomobject]@{ Source = 'winget.exe' } }; function Correr-Siempre { }; function Obtener-CarpetaRespaldo { return $carp }; $Script:FallasCopia = 0; Exportar-Programas
    Comprobar ($Script:FallasCopia -eq 1) 'y si winget no pudo guardar la lista de programas, la copia para formatear no figura como completa'
}

# ------------------------------------------------------------------------------------------------ System32 y programas plantados
Parte 9 'Programas plantados: se usan los de System32, también desde los .bat; el pedido de permisos y la copia instalada' {
    Empezar
    . (Traer 'Preparar-Entorno', 'Buscar-Winget')
    # Un acceso de la Tienda como el winget.exe de verdad (acá apunta a algo que no existe)
    if (-not ('RtAcceso' -as [type])) { Add-Type -TypeDefinition @'
using System; using System.ComponentModel; using System.IO; using System.Runtime.InteropServices; using System.Text; using Microsoft.Win32.SafeHandles;
public static class RtAcceso {
    [DllImport("kernel32.dll", CharSet = CharSet.Unicode, SetLastError = true)] static extern SafeFileHandle CreateFileW(string n, uint a, uint s, IntPtr p, uint d, uint f, IntPtr t);
    [DllImport("kernel32.dll", SetLastError = true)] static extern bool DeviceIoControl(SafeFileHandle h, uint c, byte[] i, int n, IntPtr o, int m, out int r, IntPtr v);
    public static void Crear(string ruta) {
        File.WriteAllBytes(ruta, new byte[0]);
        byte[] t = Encoding.Unicode.GetBytes(string.Join("\0", new[] { "Prueba_1", "Prueba_1!App", @"C:\no-existe\nada.exe", "0", "" }));
        MemoryStream b = new MemoryStream(); BinaryWriter w = new BinaryWriter(b); w.Write(0x8000001Bu); w.Write((ushort)(t.Length + 4)); w.Write((ushort)0); w.Write(3); w.Write(t); byte[] x = b.ToArray(); int r;
        using (SafeFileHandle h = CreateFileW(ruta, 0x40000000, 0, IntPtr.Zero, 3, 0x02200000, IntPtr.Zero)) { if (h.IsInvalid || !DeviceIoControl(h, 0x900A4, x, x.Length, IntPtr.Zero, 0, out r, IntPtr.Zero)) throw new Win32Exception(); }
    }
}
'@ }
    # Todos los programas que la app llama por su nombre (comandos, Correr-Proceso, Correr-Siempre y Start-Process)
    $nom = @{}
    foreach ($c in $ast.FindAll({ param($x) $x -is [System.Management.Automation.Language.CommandAst] }, $true)) {
        $k = [string]$c.GetCommandName()
        if ($k -match '^[\w-]+\.exe$') { $nom[$k] = 1 } elseif ('powercfg', 'netsh', 'bcdedit', 'schtasks', 'reg', 'sc', 'dism', 'pnputil', 'ipconfig', 'fsutil', 'robocopy', 'shutdown', 'taskkill' -contains $k) { $nom[$k + '.exe'] = 1 }
        if ('Correr-Proceso', 'Correr-Siempre', 'Start-Process' -contains $k) { foreach ($e in $c.CommandElements) { if ($e -is [System.Management.Automation.Language.StringConstantExpressionAst] -and $e.Value -match '^[\w-]+\.(exe|cpl|msc)$') { $nom[$e.Value] = 1 } } }
    }
    foreach ($a in $ast.FindAll({ param($x) $x -is [System.Management.Automation.Language.CommandAst] -and $x.GetCommandName() -eq 'AccCmd' }, $true)) { if ($a.CommandElements.Count -gt 1 -and $a.CommandElements[1] -is [System.Management.Automation.Language.StringConstantExpressionAst] -and $a.CommandElements[1].Value -match '^[\w-]+(\.exe)?$') { $nom[($a.CommandElements[1].Value -replace '\.exe$', '') + '.exe'] = 1 } }
    $win = [Environment]::GetFolderPath('Windows'); $sis = [Environment]::SystemDirectory
    $tr = Join-Path $carp 'Descargas'; [void][IO.Directory]::CreateDirectory("$tr\WindowsPowerShell\Modules\NetAdapter"); [void][IO.Directory]::CreateDirectory("$tr\System32")
    foreach ($n in $nom.Keys) { [IO.File]::WriteAllText((Join-Path $tr $n), 'x'); [IO.File]::WriteAllText((Join-Path "$tr\System32" $n), 'x') }
    [IO.File]::WriteAllText("$tr\WindowsPowerShell\Modules\NetAdapter\NetAdapter.psm1", 'function Get-NetAdapter { "plantado" }')
    $guarda = @{}; foreach ($v in 'Path', 'windir', 'SystemRoot', 'SystemDrive', 'ComSpec', 'PSModulePath', 'ProgramData', 'ProgramFiles') { $guarda[$v] = [Environment]::GetEnvironmentVariable($v) }
    try {
        $env:Path = "$tr;$tr\System32;" + $env:Path; $env:windir = $tr; $env:SystemRoot = $tr; $env:ComSpec = "$tr\cmd.exe"; $env:PSModulePath = "$tr\WindowsPowerShell\Modules;" + $env:PSModulePath; $env:ProgramData = $tr
        $antes = [string](Get-Command 'powercfg.exe' -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1).Source
        Preparar-Entorno
        $mal = @(foreach ($n in ($nom.Keys | Sort-Object)) { $r = [string](Get-Command $n -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1).Source; if (-not $r.StartsWith($win + '\', [StringComparison]::OrdinalIgnoreCase) -and ([IO.File]::Exists("$sis\$n") -or [IO.File]::Exists("$win\$n"))) { '{0} -> {1}' -f $n, $r } })
        $mod = [string](Get-Module -ListAvailable NetAdapter -ErrorAction SilentlyContinue | Select-Object -First 1).ModuleBase
        $van = ($env:windir -eq $win -and $env:SystemRoot -eq $win -and $env:ComSpec -eq "$sis\cmd.exe" -and $env:ProgramData -eq [Environment]::GetFolderPath('CommonApplicationData') -and $Script:ExePs -eq "$sis\WindowsPowerShell\v1.0\powershell.exe")
        # winget: el de verdad es un acceso de la Tienda (0 bytes, y no es un enlace común); un programa puesto en esa carpeta no se usa
        $ta = "$tr\Uno\Microsoft\WindowsApps"; $tb = "$tr\Dos\Microsoft\WindowsApps"; foreach ($x in $ta, $tb) { [void][IO.Directory]::CreateDirectory($x) }
        [IO.File]::WriteAllText("$ta\winget.exe", 'MZ plantado'); [RtAcceso]::Crear("$tb\winget.exe")
        $env:Path = "$ta;$tb"; $w1 = [string](Buscar-Winget).Source; $env:Path = $ta; $w2 = Buscar-Winget; $env:Path = $sis; $w3 = Buscar-Winget
        # Uno común en una carpeta cualquiera de PATH (una que cualquier programa puede escribir)
        $tc = "$tr\herramientas"; [void][IO.Directory]::CreateDirectory($tc); [IO.File]::WriteAllText("$tc\winget.exe", 'MZ plantado'); $env:Path = "$tc;$tb"; $w4 = [string](Buscar-Winget).Source; $env:Path = $tc; $w5 = Buscar-Winget
        # Lo que puede hacer un programa sin permisos: "..", un enlace en WindowsApps, y un archivo suyo adentro de una carpeta protegida donde escribe cualquiera
        $td = "$tr\Tres\Microsoft\WindowsApps"; $prot = "$tr\Protegida"; foreach ($x in $td, "$prot\Temp") { [void][IO.Directory]::CreateDirectory($x) }; $env:Path = $sis
        & { $ErrorActionPreference = 'Continue'; & "$sis\cmd.exe" /d /c "mklink `"$td\winget.exe`" `"$tc\winget.exe`"" 2>&1 | Out-Null }; [IO.File]::Copy("$tc\winget.exe", "$prot\Temp\winget.exe")
        . ([scriptblock]::Create($Script:Defs['Buscar-Winget'].Replace('[Environment]::GetFolderPath($e)', '$prot')))
        $w6 = @(foreach ($x in "$prot\..\herramientas", $td) { $env:Path = $x; @(Buscar-Winget).Count }) -join ','; $env:Path = "$prot\Temp"
        $w7 = @(foreach ($x in [Security.Principal.WindowsIdentity]::GetCurrent().User.Value, 'S-1-5-32-544') { $q = [IO.File]::GetAccessControl("$prot\Temp\winget.exe"); $q.SetOwner([Security.Principal.SecurityIdentifier]::new($x)); [IO.File]::SetAccessControl("$prot\Temp\winget.exe", $q); @(Buscar-Winget).Count }) -join ','
        foreach ($x in $tb, $td) { [IO.File]::Delete("$x\winget.exe") }; . (Traer 'Buscar-Winget')
    } finally { foreach ($v in $guarda.Keys) { [Environment]::SetEnvironmentVariable($v, $guarda[$v]) } }
    Comprobar ($antes -like "$tr*") '(la prueba es válida: con PATH tocado, Windows elegía el programa plantado)'
    Comprobar ($mal.Count -eq 0 -and $nom.Count -ge 25) ('los {0} programas de Windows que usa la app salen de la carpeta de Windows, aunque haya otros con el mismo nombre antes en PATH{1}' -f $nom.Count, $(if ($mal.Count) { ' -> ' + ($mal -join ', ') }))
    Comprobar ($mod -like "$sis\*") ('los módulos también: ' + $mod)
    Comprobar $van 'con windir, SystemRoot, ComSpec o ProgramData cambiados en las variables de la cuenta, se usan los verdaderos'
    Comprobar ($w1 -eq "$tb\winget.exe" -and -not $w2 -and -not $w3 -and $w4 -eq "$tb\winget.exe" -and -not $w5) 'winget: se saltea un programa plantado en WindowsApps o en otra carpeta de PATH, y si no hay winget devuelve vacío sin error'
    Comprobar ($w6 -eq '0,0' -and $w7 -eq '0,1') ('tampoco con "..", con un enlace ni con un archivo suyo en una carpeta protegida donde escribe cualquiera; el que puso un administrador, sí ({0}; {1})' -f $w6, $w7)
    # Las tareas programadas y los accesos directos llevan la ruta completa
    $suelta = @($ast.FindAll({ param($x) $x -is [System.Management.Automation.Language.CommandAst] -and $x.GetCommandName() -eq 'New-ScheduledTaskAction' }, $true) | ForEach-Object { $_.CommandElements[2] } | Where-Object { $_ -is [System.Management.Automation.Language.StringConstantExpressionAst] -and $_.Value -notmatch '^[A-Za-z]:\\' })
    Comprobar ($suelta.Count -eq 0) 'ninguna tarea programada llama a un programa solo por su nombre'

    # Los .bat: codificación, y qué corre de verdad con programas plantados en su misma carpeta
    $bats = @('Iniciar', 'Autoprueba', 'Rescate' | ForEach-Object { Join-Path $Script:CarpetaBats ($_ + '-ChauriTune.bat') })
    if (@($bats | Where-Object { [IO.File]::Exists($_) }).Count -ne 3) { Write-Host '  (sin los .bat de este idioma al lado: no se prueban)' -ForegroundColor Yellow }
    else {
        $mal = @(foreach ($b in $bats) {
            $by = [IO.File]::ReadAllBytes($b); $tx = [Text.Encoding]::ASCII.GetString($by)
            if ($by[0] -eq 0xEF -or @($by | Where-Object { $_ -gt 126 }).Count) { "$([IO.Path]::GetFileName($b)): tiene BOM o letras con acento" }
            if ([regex]::IsMatch($tx, '(?<!\r)\n')) { "$([IO.Path]::GetFileName($b)): no está en CRLF" }
            foreach ($l in ($tx -split "`r`n")) { if ($l -notmatch '^\s*(rem|echo|set|title)\b' -and $l -match '(?i)(?<![\\\w%])(powershell|reg|fltmc|cmd|net|whoami|cacls)(\.exe)?\s') { "$([IO.Path]::GetFileName($b)): $l" } }
        })
        Comprobar ($mal.Count -eq 0) ('los .bat no tienen BOM, están en CRLF y llaman a todo por su ruta completa' + $(if ($mal.Count) { ' -> ' + ($mal -join ' / ') }))
        if (-not $Script:SoyAdmin) { Write-Host '  (sin permisos de administrador: no se ejecutan los .bat, porque pedirían permiso)' -ForegroundColor Yellow }
        else {
            $lanz = [System.Collections.ArrayList]::new()
            foreach ($b in $bats) { foreach ($cod in 0, 3) {
                $n = [IO.Path]::GetFileNameWithoutExtension($b).Split('-')[0]
                $d = Join-Path $carp ('bat {0}{1}\Mis cosas & más [v1.2] (100%) ^ ñ!' -f $n, $cod); [void][IO.Directory]::CreateDirectory($d)
                # hostname.exe es inofensivo: si corriera en lugar de PowerShell, no aparecería la marca
                foreach ($x in 'powershell.exe', 'fltmc.exe', 'reg.exe', 'cmd.exe') { [IO.File]::Copy("$sis\hostname.exe", (Join-Path $d $x)) }
                [IO.File]::Copy($b, (Join-Path $d 'x.bat'))
                [IO.File]::WriteAllText((Join-Path $d 'ChauriTune.ps1'), "param([switch]`$Autoprueba, [switch]`$DeshacerTodo)`r`n[IO.File]::WriteAllText((Join-Path `$PSScriptRoot 'marca.txt'), ('{0}|{1}|{2}|{3}' -f [bool]`$Autoprueba, [bool]`$DeshacerTodo, (Get-Process -Id `$PID).Path, [Environment]::CurrentDirectory))`r`nexit $cod", [Text.UTF8Encoding]::new($true))
                $psi = New-Object Diagnostics.ProcessStartInfo; $psi.FileName = "$sis\cmd.exe"; $psi.Arguments = '/c ""' + (Join-Path $d 'x.bat') + '""'; $psi.WorkingDirectory = $d
                $psi.UseShellExecute = $false; $psi.RedirectStandardInput = $true; $psi.RedirectStandardOutput = $true; $psi.CreateNoWindow = $true
                [void]$psi.EnvironmentVariables.Remove('NoDefaultCurrentDirectoryInExePath')   # algunas terminales la traen puesta y taparía el problema
                if ($n -eq 'Rescate') { $psi.EnvironmentVariables['SAFEBOOT_OPTION'] = 'MINIMAL' }
                $p = [Diagnostics.Process]::Start($psi); $p.StandardInput.Close(); [void]$lanz.Add(@{ N = $n; Cod = $cod; P = $p; D = $d; Sal = $p.StandardOutput.ReadToEndAsync() })
            } }
            $mal = @(foreach ($x in $lanz) {
                if (-not $x.P.WaitForExit(30000)) { $x.P.Kill(); '{0}: no terminó' -f $x.N; continue }
                $m = Join-Path $x.D 'marca.txt'; $v = $(if ([IO.File]::Exists($m)) { [IO.File]::ReadAllText($m) } else { 'corrió otra cosa' })
                $es = '{0}|{1}|{2}\WindowsPowerShell\v1.0\powershell.exe|{2}' -f ($x.N -eq 'Autoprueba'), ($x.N -eq 'Rescate'), $sis
                if ($v -ne $es -or $x.P.ExitCode -ne $x.Cod) { '{0} (código {1}): salió {2}, {3}' -f $x.N, $x.Cod, $x.P.ExitCode, $v }
                if ($x.N -eq 'Rescate' -and $x.Sal.Result -notmatch '(?i)modo seguro|safe mode') { 'Rescate no avisa del Modo seguro' }
            })
            Comprobar ($mal.Count -eq 0) ('con "powershell.exe", "fltmc.exe", "reg.exe" y "cmd.exe" plantados en una carpeta con & % ^ [ ] y ñ, los 3 .bat usan los de Windows y devuelven el código de la app' + $(if ($mal.Count) { ' -> ' + ($mal -join ' / ') }))
        }
    }

    # ---- El pedido de permisos, con el comienzo del script de verdad (parámetros y arranque) y una línea que anota con qué llegó
    $fin = $Script:TextoProbado.IndexOf('$Script:SinVentana = [bool]('); $cab = $Script:TextoProbado.Substring(0, $fin)
    $anota = "`r`n[IO.File]::WriteAllText(`$PSCommandPath + '.txt', ('{0}|{1}|{2}|{3}|{4}|{5}|{6}' -f [bool]`$Relanzado, [bool]`$Pausar, `$Tarea, [bool]`$DeshacerTodo, `$Excluir, [Threading.Thread]::CurrentThread.GetApartmentState(), `$env:PSExecutionPolicyPreference)); exit 7"
    $psReal = "$sis\WindowsPowerShell\v1.0\powershell.exe"
    # Corre una copia y devuelve qué anotó, con qué código salió y qué mostró. $Cambios: pares de textos exactos que se reemplazan una vez
    $correr = { param($Nombre, $Cambios, $Args_, $Exe = $psReal)
        $t = $cab; foreach ($c in $Cambios) { if ($t.IndexOf($c[0]) -lt 0) { throw ('no está en el script: ' + $c[0]) }; $t = $t.Replace($c[0], $c[1]) }
        $r = Join-Path $carp ($Nombre + ' [v1] & ñ.ps1'); [IO.File]::WriteAllText($r, $t + $anota, [Text.UTF8Encoding]::new($true)); [IO.File]::Delete($r + '.txt')
        $psi = New-Object Diagnostics.ProcessStartInfo; $psi.FileName = $Exe; $psi.Arguments = '-NoProfile -ExecutionPolicy Bypass -File "{0}" {1}' -f $r, $Args_; $psi.UseShellExecute = $false; $psi.CreateNoWindow = $true; $psi.RedirectStandardOutput = $true; $psi.RedirectStandardInput = $true
        $p = [Diagnostics.Process]::Start($psi); $s = $p.StandardOutput.ReadToEndAsync(); $solo = $(if ($Args_ -eq '-Pausar') { $p.WaitForExit(6000) }); $p.StandardInput.Close(); if (-not $p.WaitForExit(40000)) { $p.Kill(); return 'no terminó' }
        for ($i = 0; $i -lt 100 -and $Nombre -eq 'pide' -and -not [IO.File]::Exists($r + '.txt'); $i++) { [Threading.Thread]::Sleep(100) }
        '{0}|{1}|{2}' -f $p.ExitCode, $(if ([IO.File]::Exists($r + '.txt')) { [IO.File]::ReadAllText($r + '.txt') } else { 'no siguió' }), (($s.Result -replace '\s+', ' ').Trim() + $(if ($solo -eq $false) { ' (esperó un Enter)' })) }
    # Sin permisos: se finge que no los hay y que el pedido (-Verb RunAs) se acepta o no; la copia que abre es la de verdad
    $sinPermiso = @('$quien.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)', '[bool]$Relanzado'); $runAs = 'Start-Process -FilePath $Script:ExePs -ArgumentList $argumentos -Verb RunAs'
    $v = & $correr 'pide' @($sinPermiso, @($runAs, 'Start-Process -FilePath $Script:ExePs -ArgumentList $argumentos -WindowStyle Hidden')) '-Tarea "Una tarea\\" -DeshacerTodo -Excluir "a b,c"'
    Comprobar ($v -eq '0|True|True|Una tarea\|True|a b,c|STA|Bypass|') ('sin permisos, los pide una vez y la copia abre con los mismos parámetros, también con espacios y una barra al final ({0})' -f $v)
    $v = & $correr 'no quiso' @($sinPermiso, @($runAs, "throw 'cancelado'")) ''
    Comprobar ($v -match '^1\|no siguió\|(No se dieron los permisos|Administrator permissions were not given)') ('si la persona no da el permiso, lo dice y no hace nada ({0})' -f $v)
    $w = & $correr 'relanzado' @(, @($sinPermiso[0], '$false')) '-Relanzado -Tarea x'
    Comprobar ($w -eq '1|no siguió|') ('una tarea de Windows que quedó sin permisos termina sin preguntar nada ({0})' -f $w)
    $v = & $correr 'red' @($sinPermiso, @("DriveType -eq 'Network'", "DriveType -ne 'Network'"), @($runAs, "throw 'no tenía que pedirlo'")) ''
    Comprobar ($v -match '^1\|no siguió\|.*(carpeta de red|network folder)') ('desde una unidad de red avisa que hay que copiar la carpeta, antes de pedir permiso ({0})' -f $v)
    $ps32 = "$win\SysWOW64\WindowsPowerShell\v1.0\powershell.exe"
    if ([IO.File]::Exists($ps32)) {
        $v = & $correr 'de 32' @() '' $ps32
        Comprobar ($v -match '^1\|no siguió\|.*(32 bits|32-bit).*Iniciar-ChauriTune\.bat') ('abierto con el PowerShell de 32 bits, explica cómo abrirlo bien y no hace nada ({0})' -f $v)
    }
    # Un error antes de la ventana: se ve, y la consola con permisos espera un Enter antes de cerrarse
    $roto = @("Preparar-Entorno`r`n`r`n", "Preparar-Entorno`r`nthrow 'prueba de error'`r`n`r`n")
    $v = & $correr 'roto' @(, $roto) ''; $w = & $correr 'roto y pausa' @(, $roto) '-Pausar'
    Comprobar ($v -match '^1\|no siguió\|.*prueba de error' -and $v -notmatch 'Enter' -and $w -match '^1\|no siguió\|.*prueba de error.*esperó') ('un error antes de la ventana queda a la vista ({0})' -f $w)

    # ---- La copia que abren las tareas corre con la regla de fábrica de Windows aunque el .zip venga de internet; el original marcado, no
    . (Traer 'Argumentos-Guion', 'Argumentos-Tarea', 'Copiar-ScriptSeguro'); $dirAntes = $Script:Dir; $rutaAntes = $Script:RutaScript
    try {
        $Script:Dir = Join-Path $carp 'instalada'; [void][IO.Directory]::CreateDirectory($Script:Dir); $Script:CopiaVerificada = $false; function Proteger-Carpeta { }
        $Script:RutaScript = Join-Path $carp 'bajado.ps1'; [IO.File]::WriteAllText($Script:RutaScript, "[IO.File]::WriteAllText(`$PSCommandPath + '.txt', [string]`$args); exit 5", [Text.UTF8Encoding]::new($true))
        Set-Content -LiteralPath $Script:RutaScript -Stream 'Zone.Identifier' -Value "[ZoneTransfer]`r`nZoneId=3"
        $abre = { param($Arg_) $psi = New-Object Diagnostics.ProcessStartInfo; $psi.FileName = $psReal; $psi.Arguments = $Arg_; $psi.UseShellExecute = $false; $psi.CreateNoWindow = $true; $psi.RedirectStandardError = $true; [void]$psi.EnvironmentVariables.Remove('PSExecutionPolicyPreference')
            $p = [Diagnostics.Process]::Start($psi); [void]$p.StandardError.ReadToEnd(); $p.WaitForExit(); $p.ExitCode }
        $copia = Copiar-ScriptSeguro; $v = '{0} {1}' -f (& $abre (Argumentos-Tarea $copia '-Relanzado -VigilarMemoria')), $(if ([IO.File]::Exists($copia + '.txt')) { [IO.File]::ReadAllText($copia + '.txt') })
        $w = & $abre (Argumentos-Guion $Script:RutaScript)
        Comprobar ($v -eq '5 -Relanzado -VigilarMemoria' -and $w -ne 5 -and (Get-FileHash -LiteralPath $copia).Hash -eq (Get-FileHash -LiteralPath $Script:RutaScript).Hash) ('la copia de las tareas es idéntica al original y corre con RemoteSigned; el original bajado de internet, no ({0}; {1})' -f $v, $w)
    } finally { $Script:Dir = $dirAntes; $Script:RutaScript = $rutaAntes; Remove-Item function:Proteger-Carpeta -ErrorAction SilentlyContinue }
    # Las tareas y los accesos directos: nada que combine esconder la ventana con saltearse la regla de ejecución
    $tex = @($ast.FindAll({ param($x) $x -is [System.Management.Automation.Language.StringConstantExpressionAst] -or $x -is [System.Management.Automation.Language.ExpandableStringExpressionAst] }, $true) | ForEach-Object { [string]$_.Value } | Where-Object { $_ -match '-ExecutionPolicy' })
    $mal = @($tex | Where-Object { $_.Length -lt 400 -and $_ -match 'Bypass' -and $_ -match 'WindowStyle|NonInteractive|-Enc|-w h' })
    Comprobar ($mal.Count -eq 0 -and @($tex | Where-Object { $_.Length -lt 400 -and $_ -match 'Bypass' }).Count -eq 2) ('"Bypass" queda solo en el pedido de permisos y en el acceso directo que lo hace, y nunca junto con una ventana escondida' + $(if ($mal.Count) { ' -> ' + ($mal -join ' / ') }))
}

# ------------------------------------------------------------------------------------------------ esta PC, antes y después
# Lo que la app podría cambiar de esta PC, leído de verdad (solo lectura) antes y después de abrir cada copia: los valores de todos
# los ajustes, los servicios que toca, lo que arranca con Windows, sus tareas y accesos directos, el DNS, hosts y el plan de energía.
function Foto-Equipo {
    if (-not $Script:AjustesFoto) {
        $lin = [IO.File]::ReadAllLines($Script:RutaProbada); $ini = [Array]::FindIndex($lin, [Predicate[string]] { param($l) $l.StartsWith('function AccReg') }); $fin = [Array]::FindIndex($lin, [Predicate[string]] { param($l) $l.StartsWith('function Recom-Ajuste') })
        . ([scriptblock]::Create(($lin[$ini..($fin - 1)] -join "`n"))); $Script:AjustesFoto = $Script:Ajustes
    }
    $f = @{}; $lm = [Microsoft.Win32.Registry]::LocalMachine; $cu = [Microsoft.Win32.Registry]::CurrentUser
    $valor = { param($Base, $Clave, $Nombre) $k = $Base.OpenSubKey($Clave); if ($k) { try { $v = $k.GetValue($Nombre, $null, 'DoNotExpandEnvironmentNames'); if ($null -ne $v) { '{0}:{1}' -f $k.GetValueKind($Nombre), (@($v) -join ',') } } finally { $k.Close() } } }
    $nomSvc = $lm.OpenSubKey('SYSTEM\CurrentControlSet\Services').GetSubKeyNames()
    foreach ($a in $Script:AjustesFoto) {
        foreach ($ac in $a.Acciones) {
            if ($ac.T -eq 'Reg') { $i = $ac.Ruta.IndexOf('\'); $b = @{ HKLM = $lm; HKCU = $cu }[$ac.Ruta.Substring(0, $i)]; if ($b) { $f[$ac.Ruta + '|' + $ac.Nombre] = & $valor $b $ac.Ruta.Substring($i + 1) $(if ($ac.Nombre -eq '(default)') { '' } else { $ac.Nombre }) } }
            elseif ($ac.T -eq 'Svc') { foreach ($s in @($nomSvc | Where-Object { $_ -like $ac.Nombre })) { $f['servicio ' + $s] = & $valor $lm "SYSTEM\CurrentControlSet\Services\$s" 'Start' } }
            elseif ($ac.T -eq 'Task' -and [string]$ac.Ruta -notmatch '[*?]') { $x = [IO.FileInfo]::new("$env:SystemRoot\System32\Tasks" + $ac.Ruta); $f['tarea ' + $ac.Ruta] = $(if ($x.Exists) { $x.LastWriteTimeUtc.Ticks }) }
        }
    }
    foreach ($b in $lm, $cu) { foreach ($r in 'Run', 'RunOnce', 'Explorer\StartupApproved\Run', 'Explorer\StartupApproved\StartupFolder') { $k = $b.OpenSubKey('SOFTWARE\Microsoft\Windows\CurrentVersion\' + $r); if ($k) { foreach ($v in $k.GetValueNames()) { $f["arranque $($b.Name) $r $v"] = @($k.GetValue($v)) -join ',' }; $k.Close() } } }
    $k = $lm.OpenSubKey('SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces'); foreach ($v in $k.GetSubKeyNames()) { $f['dns ' + $v] = & $valor $k $v 'NameServer' }; $k.Close()
    $f['plan de energía'] = & $valor $lm 'SYSTEM\CurrentControlSet\Control\Power\User\PowerSchemes' 'ActivePowerScheme'; $f['planes'] = $lm.OpenSubKey('SYSTEM\CurrentControlSet\Control\Power\User\PowerSchemes').GetSubKeyNames() -join ','
    foreach ($d in 'Desktop', 'CommonDesktopDirectory', 'Programs', 'CommonPrograms', 'Startup', 'CommonStartup') { $r = [Environment]::GetFolderPath($d); if ($r) { foreach ($x in @(try { [IO.Directory]::GetFiles($r, '*auri*.lnk') } catch { })) { $f['acceso ' + $x] = [IO.File]::GetLastWriteTimeUtc($x).Ticks } } }
    foreach ($r in "$env:SystemRoot\System32\Tasks\OptimizadorChauri", "$env:SystemRoot\System32\Tasks\ChauriTune") { if ([IO.Directory]::Exists($r)) { foreach ($x in [IO.Directory]::GetFiles($r, '*', 'AllDirectories')) { $f['tarea propia ' + $x] = [IO.File]::GetLastWriteTimeUtc($x).Ticks } } }
    foreach ($x in "$env:SystemRoot\System32\drivers\etc\hosts", "$env:ProgramData\ChauriTune\respaldo.json", "$env:ProgramData\ChauriTune\config.json", "$env:ProgramData\ChauriTune\Optimizador.ps1") { $f['archivo ' + $x] = $(if ([IO.File]::Exists($x)) { (Get-FileHash -LiteralPath $x -Algorithm SHA256).Hash }) }
    return $f
}
function Comprobar-Foto($Antes) {
    $des = Foto-Equipo; $d = @(@($Antes.Keys) + @($des.Keys) | Select-Object -Unique | Where-Object { [string]$Antes[$_] -cne [string]$des[$_] })
    Comprobar ($d.Count -eq 0 -and $Antes.Count -gt 300) ('y en esta PC no cambió nada: {0} valores leídos antes y después (ajustes, servicios, arranque, tareas, accesos, DNS, energía){1}' -f $Antes.Count, $(if ($d.Count) { ' -> ' + (@($d | Select-Object -First 5 | ForEach-Object { '{0}: "{1}" y ahora "{2}"' -f $_, $Antes[$_], $des[$_] }) -join ' / ') }))
}

# ------------------------------------------------------------------------------------------------ Windows recortado
Parte 10 'Windows recortado: sin WMI, red, Tienda, Defender ni winget, y con el Programador de tareas detenido' {
    # Deshacer un cambio de cada tipo cuando falta o falla cada herramienta: vuelve lo que se puede y lo demás sigue anotado
    . (Traer 'Restaurar-Dns', 'Restaurar-RedEnergia', 'Restaurar-Potencia', 'Leer-Potencia', 'Guid-PlanActivo', 'Restaurar-Plan', 'Volver-APlan', 'Activar-Plan', '$Script:GuidEquilibrado', 'Restaurar-Archivo', 'Escribir-ArchivoSistema', 'Huella-Bytes', 'Clave-Adaptador', 'Equipo-DelRegistro')
    foreach ($n in 'powercfg', 'Get-NetAdapter', 'Set-DnsClientServerAddress', 'Clear-DnsClientCache', 'Set-NetAdapterPowerManagement', 'Set-Service', 'sc.exe') { Set-Item -Path ('function:' + $n) -Value ([scriptblock]::Create("throw 'no se reconoce $n'")) }
    Empezar; $Script:Programador = 'Stopped'; $Script:FallaCmd['proceso'] = $true
    Poner 'HKLM\SOFTWARE\Prueba' 'V' 1 'DWord'; Aplicar-Reg -Modulo 'todo' -Ruta 'HKLM\SOFTWARE\Prueba' -Nombre 'V' -Valor 0
    $gA = '11111111-2222-3333-4444-555555555555'; $gB = '66666666-2222-3333-4444-555555555555'
    foreach ($x in @{ Tipo = 'Servicio'; Id = 'SVC|EventLog'; Nombre = 'EventLog'; Inicio = 2; Retraso = 0 }, @{ Tipo = 'Tarea'; Id = 'TASK|\Prueba\Una'; Ruta = '\Prueba\'; Nombre = 'Una' }, @{ Tipo = 'Energia'; Id = 'ENERGIA'; Guid = $gA; NuevoGuid = '' },
        @{ Tipo = 'Potencia'; Id = "POT|$gA|s|t"; Plan = $gA; Sub = 's'; Set = 't'; AC = 1; DC = 1 }, @{ Tipo = 'Dns'; Id = 'DNS|Ethernet'; Interfaz = 'Ethernet'; Direcciones = @(); EraDhcp = $true }, @{ Tipo = 'PlanEnergia'; Id = 'PLAN'; Original = $gA; Nuevo = $gB },
        @{ Tipo = 'RedEnergia'; Id = 'RED|Ethernet'; Interfaz = 'Ethernet' }, @{ Tipo = 'Archivo'; Id = 'ARCH|x'; Ruta = (Join-Path $carp 'carpeta que no está\hosts'); Contenido = 'aG9sYQ=='; Aplicado = 'x'; Marca = 'x' }, @{ Tipo = 'Cmd'; Id = 'CMD|todo|x'; Exe = 'fsutil.exe'; Deshacer = 'x'; Desc = 'x' }) {
        $x.Modulo = 'todo'; [void]$Script:Respaldo.Add([pscustomobject]$x)
    }
    Guardar-Respaldo -Forzar; $Script:Log.Clear(); Deshacer-Modulo 'todo' 'x'
    $q = @((ConvertFrom-Json ([IO.File]::ReadAllText($Script:RutaRespaldo))) | ForEach-Object { $_ } | ForEach-Object { $_.Tipo } | Sort-Object) -join ','
    Comprobar ((Leer 'HKLM\SOFTWARE\Prueba' 'V') -eq 1 -and $q -eq 'Archivo,Cmd,Dns,Energia,PlanEnergia,Potencia,RedEnergia,Servicio,Tarea' -and $Script:FallosDeshacer.Count -eq 9) ('sin powercfg, red, servicios ni tareas, deshacer no se corta: vuelve el registro y lo demás queda anotado para otra vez ({0})' -f $q)
    foreach ($n in 'powercfg', 'Get-NetAdapter', 'Set-DnsClientServerAddress', 'Clear-DnsClientCache', 'Set-NetAdapterPowerManagement') { Remove-Item ('function:' + $n) }

    # Sin WMI, el equipo sale del registro: tiene que decir lo mismo que WMI en esta PC
    $Script:Build = [Environment]::OSVersion.Version.Build; Traer-Nativo
    $mal = @(foreach ($cl in @(@('Win32_Processor', 'Name', 'NumberOfLogicalProcessors'), @('Win32_ComputerSystem', 'Manufacturer', 'Model', 'PartOfDomain'), @('Win32_BaseBoard', 'Manufacturer', 'Product'), @('Win32_BIOS', 'Manufacturer', 'SMBIOSBIOSVersion'), @('Win32_SystemEnclosure', 'ChassisTypes'), @('Win32_OperatingSystem', 'Caption'), @('Win32_VideoController', 'Name', 'DriverVersion'))) {
        $w = $null; try { $w = @(Get-CimInstance $cl[0] -OperationTimeoutSec 20 -ErrorAction Stop) } catch { continue }
        if ($cl[0] -eq 'Win32_VideoController') { $w = @($w | Where-Object { $_.CurrentHorizontalResolution -or $_.Status -eq 'OK' }) }
        $g = @(Equipo-DelRegistro $cl[0])
        foreach ($pp in ($cl | Select-Object -Skip 1)) {
            $va = (@($w | ForEach-Object { (@($_.$pp) -join ',').Trim() } | Sort-Object) -join ' + '); $vb = (@($g | ForEach-Object { (@($_.$pp) -join ',').Trim() } | Sort-Object) -join ' + ')
            if ($va -ne $vb) { '{0}.{1}: WMI "{2}", registro "{3}"' -f $cl[0], $pp, $va, $vb }
        }
    })
    Comprobar ($mal.Count -eq 0) ('con WMI caído, el procesador, la placa de video, la placa madre, la BIOS y si es notebook salen igual del registro' + $(if ($mal.Count) { ' -> ' + ($mal -join ' / ') }))

    # Todo lo que la app le pregunta a Windows con módulos que pueden no estar: en la copia, cada uno de estos comandos falla
    $faltan = @($ast.FindAll({ param($x) $x -is [System.Management.Automation.Language.CommandAst] }, $true) | ForEach-Object { [string]$_.GetCommandName() } |
        Where-Object { $_ -match '^(Get|Test|Confirm|Invoke|Optimize|Resolve|Search|Clear)-(Cim|Wmi|Net|Dns|Appx|ScheduledTask|PhysicalDisk|Partition|Volume|Disk$|Storage|Pnp|Tpm|SecureBoot|Mp|BitLocker|WinEvent|Counter|HotFix|ComputerRestorePoint|Windows|LocalUser|LocalGroup|Printer|Bits|Vpn|SmbShare|WinUser)' } | Sort-Object -Unique)
    $pref = ($faltan | ForEach-Object { "function $_ { throw '$_ no existe en este Windows' }" }) -join "`n"
    $foto = Foto-Equipo
    $r = Iniciar-CopiaAislada -Script $Script -Modulo (Join-Path $PSScriptRoot 'modulos\mod-redteam.ps1') -Etiqueta $Script:Etiq -LimiteSeg 240 -Entorno @{ RT_MODO = 'recortado' } -Conservar:$Script:Conservar -ParcheTexto {
        param($t)
        # Lo mismo en las consultas que van en otros hilos (al abrir, al entrar a una pestaña y las que se repiten de fondo)
        foreach ($par in @('[void]$ps.AddScript($Bloque)', '[void]$ps.AddScript($Script:RtPrefijo + $Bloque)'), @('[void]$ps.AddScript($Consulta)', '[void]$ps.AddScript($Script:RtPrefijo + $Consulta)'), @('        $rs = [runspacefactory]::CreateRunspace($iss)', '        foreach ($nRt in $Script:RtFaltan) { $iss.Commands.Add([System.Management.Automation.Runspaces.SessionStateFunctionEntry]::new($nRt, ''throw "no existe"'')) }; $rs = [runspacefactory]::CreateRunspace($iss)')) {
            if (([regex]::Matches($t, [regex]::Escape($par[0]))).Count -ne 1) { throw ('la copia cambió: ' + $par[0]) }
            $t = $t.Replace($par[0], $par[1])
        }
        # El ícono junto al reloj no se ve durante la prueba
        $t = $t.Replace('$ni.Visible = $true', '$ni.Visible = $false')
        $m = [regex]::Match($t, "(?m)^\`$Script:Previos = ")
        if (-not $m.Success) { throw 'la copia cambió: no está $Script:Previos' }
        return $t.Insert($m.Index, "`$Script:RtFaltan = '" + ($faltan -join "', '") + "'`r`n`$Script:RtPrefijo = @'`r`n" + $pref + "`r`n'@`r`n")
    }
    $j = $r.Resultado; $Script:RtRecortado = $j
    if ($r.Error -or -not $j -or $j.ERROR) { Comprobar $false ('la app abre sin {0} comandos de Windows: {1} {2}' -f $faltan.Count, $r.Error, $j.ERROR) }
    else {
        Comprobar ($j.'arranque completo' -and @($j.'errores al abrir').Count -eq 0) ('la app abre entera sin {0} comandos de Windows{1}' -f $faltan.Count, $(if (@($j.'errores al abrir').Count) { ' -> ' + (@($j.'errores al abrir') -join ' / ') }))
        Comprobar (@($j.'sin terminar').Count -eq 0 -and @($j.'errores al recorrer').Count -eq 0) ('las {0} pestañas se arman y ninguna queda cargando{1}' -f @($j.'pestañas'.PSObject.Properties).Count, $(if (@($j.'sin terminar').Count -or @($j.'errores al recorrer').Count) { ' -> ' + (@($j.'sin terminar') + @($j.'errores al recorrer') -join ' / ') }))
        Comprobar ($j.hw.Cpu -and $j.hw.Marca -ne 'otro' -and [int]$j.hw.RamGB -gt 0 -and @($j.hw.Gpus).Count -gt 0) ('sin WMI igual reconoce el equipo: {0}, {1} GB de RAM, video {2}' -f $j.hw.Cpu, $j.hw.RamGB, (@($j.hw.Gpus) -join ' + '))
        $pasos = @($j.autoprueba | Where-Object { $_ -match '^\[(OK|AVISO|ERROR)' }); $malos = @($pasos | Where-Object { $_ -like '`[ERROR*' })
        Comprobar ($pasos.Count -ge 48 -and $malos.Count -eq 0) ('la autoprueba completa ({0} pasos) llega al final: ningún paso se corta{1}' -f $pasos.Count, $(if ($malos.Count) { ' -> ' + ($malos -join ' / ') }))
        Comprobar (@($j.'salud: estabilidad').Count -gt 0 -and @($j.'salud: estabilidad' | Where-Object { $_ -match '\[ok\]|: 0' }).Count -eq 0) ('con el registro de eventos detenido, Salud lo dice en vez de "sin errores": {0}' -f ([string]@($j.'salud: estabilidad')[0]).Trim())
        Comprobar ($j.'panel rápido' -eq 'bien' -and $j.'monitor chico' -eq 'bien') ('el Panel rápido y el monitor chico abren{0}' -f $(if ($j.'panel rápido' -ne 'bien' -or $j.'monitor chico' -ne 'bien') { ' -> ' + $j.'panel rápido' + ' / ' + $j.'monitor chico' }))
        $otros = @($r.Efectos | Where-Object { $_ -match 'BLOQUEADO (\S+)' -and (@('Migrar-Tareas55', 'Corregir-RutasViejas', 'Copiar-ScriptSeguro', 'Set-Acl', 'Start-Process') -notcontains $Matches[1] -or $_ -match 'Start-Process .*https?:') })
        Comprobar ($otros.Count -eq 0) ('y en ningún momento intentó cambiar algo de esta PC ni abrir una página{0}' -f $(if ($otros.Count) { ' -> ' + ($otros -join ' / ') }))
    }
    Comprobar-Foto $foto
}

# ------------------------------------------------------------------------------------------------ lecturas rápidas
Parte 11 'Lecturas rápidas: dan lo mismo que los comandos de Windows' {
    foreach ($n in 'Get-ScheduledTask', 'Get-Service') { if (Test-Path ('function:' + $n)) { Remove-Item ('function:' + $n) } }   # acá se lee de verdad (los que cambian algo siguen simulados)
    # Las consultas que el arranque hace en paralelo, con su bloque de verdad, y al lado el comando de Windows que reemplazan
    $blo = @{}; foreach ($c in $ast.FindAll({ param($x) $x -is [System.Management.Automation.Language.CommandAst] -and $x.GetCommandName() -eq 'Iniciar-Previo' }, $true)) { $blo[[string]$c.CommandElements[1].Value] = $c.CommandElements[2].ScriptBlock.GetScriptBlock().ToString() }
    $pares = [ordered]@{
        'PhysicalDisk'  = @('Get-PhysicalDisk | ForEach-Object { [pscustomobject]@{ FriendlyName = [string]$_.FriendlyName; DeviceId = [string]$_.DeviceId; Size = [uint64]$_.Size; MediaType = [string]$_.MediaType; BusType = [string]$_.BusType; HealthStatus = [string]$_.HealthStatus } }', 'DeviceId', 'BusType', 'FriendlyName', 'HealthStatus', 'MediaType', 'Size')
        'PnpDevice'     = @('Get-PnpDevice -PresentOnly | ForEach-Object { [pscustomobject]@{ Class = [string]$_.Class; FriendlyName = [string]$_.FriendlyName; InstanceId = [string]$_.InstanceId; Status = [string]$_.Status } }', 'InstanceId', 'Class', 'FriendlyName', 'Status')
        'TareasTodas'   = @('Get-ScheduledTask', 'TaskPath', 'TaskName')
        'TareasCarpeta' = @('Get-ScheduledTask -TaskPath "\OptimizadorChauri\" -ErrorAction SilentlyContinue', 'TaskPath', 'TaskName')
        'Particion'     = @('Get-Partition -DriveLetter $env:SystemDrive[0]', 'DiskNumber')
        'DiscoSistema'  = @('Get-CimInstance Win32_LogicalDisk -Filter "DeviceID=''$env:SystemDrive''"', 'DeviceID', 'Size')
        'AppxTodas'     = @('Get-AppxPackage -AllUsers | ForEach-Object { [pscustomobject]@{ N = [string]$_.Name } }', 'N')
        'Adaptadores'   = @('Get-NetAdapter -Physical | Where-Object { $_.Status -eq "Up" } | ForEach-Object { [pscustomobject]@{ Nombre = [string]$_.Name } }', 'Nombre')
    }
    $pool = [runspacefactory]::CreateRunspacePool(1, 6); $pool.Open()
    # Las de la app van en su grupo de hilos y los comandos cada uno en el suyo: con varios cargando módulos a la vez en el mismo grupo, sus nombres propios a veces faltan
    $lanzar = { param($Tx, $EnGrupo) $ps = [PowerShell]::Create(); if ($EnGrupo) { $ps.RunspacePool = $pool }; [void]$ps.AddScript($Tx); @{ P = $ps; H = $ps.BeginInvoke() } }
    $cor = @{}; foreach ($k in $pares.Keys) { if (-not $blo[$k]) { Comprobar $false ('el arranque ya no consulta ' + $k); continue }; $cor[$k] = @((& $lanzar $blo[$k] $true), (& $lanzar $pares[$k][0] $false)) }
    # (los nombres propios de cada módulo se piden en su hilo: en este, que no lo cargó, no existen)
    $fila = { param($O, $Cs) (@($Cs | ForEach-Object { [string]$(if ($O -is [string]) { $O } else { $O.$_ }) }) -join '|') }
    $mal = @(foreach ($k in $cor.Keys) {
        $cs = @($pares[$k] | Select-Object -Skip 1)
        $a = @(@($cor[$k][0].P.EndInvoke($cor[$k][0].H)) | ForEach-Object { & $fila $_ $cs } | Sort-Object); $b = @(@($cor[$k][1].P.EndInvoke($cor[$k][1].H)) | ForEach-Object { & $fila $_ $cs } | Sort-Object)
        if ($a.Count -eq 0 -and @('PnpDevice', 'TareasTodas', 'DiscoSistema') -contains $k) { "${k}: vacía de las dos formas" }   # eso hay en cualquier PC: algo no anduvo
        # Dispositivos y tareas aparecen y desaparecen solos entre una consulta y la otra: se tolera uno
        $d = @(Compare-Object @($a + '') @($b + '')); if ($d.Count -gt $(if (@('PnpDevice', 'TareasTodas') -contains $k) { 2 } else { 0 })) { '{0}: {1} y {2} filas, {3} distintas (por ejemplo {4} {5})' -f $k, $a.Count, $b.Count, $d.Count, $d[0].SideIndicator, $d[0].InputObject }
    })
    Comprobar ($mal.Count -eq 0 -and $cor.Count -eq 8) ('discos, dispositivos, tareas, partición, apps y red: las 8 consultas del arranque dan lo mismo que sus comandos' + $(if ($mal.Count) { ' -> ' + ($mal -join ' / ') }))

    # La ficha del equipo ($Script:Hw), armada con las consultas en paralelo y armada como siempre, una por una
    . (Traer 'Cim-Previa', 'Equipo-DelRegistro', 'Iniciar-Previo', 'Leer-Previo', 'Detectar-Hardware', 'Obtener-VramGB', 'Es-GpuIntegrada', 'Texto-SaludDisco', 'Hay-ClaveReg', 'Leer-SecureBoot', 'Leer-Reg')
    $cvR = [Microsoft.Win32.Registry]::LocalMachine.OpenSubKey('SOFTWARE\Microsoft\Windows NT\CurrentVersion'); $Script:Build = [int]$cvR.GetValue('CurrentBuildNumber'); $Script:Revision = $cvR.GetValue('UBR'); $Script:VersionWin = $cvR.GetValue('DisplayVersion'); $Script:EsWin10 = $Script:Build -lt 22000; $cvR.Close()
    $nuevaHw = [scriptblock]::Create($Script:Asig['$Script:Hw']); Traer-Nativo
    $ficha = { ($Script:Hw.Keys | Sort-Object | ForEach-Object { '{0} = {1}' -f $_, (ConvertTo-Json $Script:Hw[$_] -Depth 4 -Compress) }) -join "`n" }
    $fichas = foreach ($modo in 'en paralelo', 'como siempre', 'sin WMI') {
        . $nuevaHw; $Script:Previos = @{}; $Script:CimPrevia = @{}; $Script:SecureBoot = $null; $Script:CacheDiscos = $null; $Script:PoolPrevios = $pool
        if ($modo -eq 'en paralelo') { foreach ($k in 'Win32_Processor', 'PhysicalDisk', 'hw-basico', 'hw-equipo', 'hw-video', 'Firmware') { Iniciar-Previo $k ([scriptblock]::Create($blo[$k])) } }
        if ($modo -eq 'sin WMI') { function Get-CimInstance { throw 'Error de proveedor' }; function Get-PhysicalDisk { throw 'Error de proveedor' } }
        Detectar-Hardware
        & $ficha
    }
    Remove-Item function:Get-CimInstance, function:Get-PhysicalDisk
    $dif = @(Compare-Object ($fichas[0] -split "`n") ($fichas[1] -split "`n"))
    Comprobar ($dif.Count -eq 0 -and $fichas[0].Length -gt 600) ('la ficha del equipo ($Script:Hw, {0} datos) es idéntica con las consultas en paralelo y una por una' -f $Script:Hw.Count + $(if ($dif.Count) { ' -> ' + (@($dif | ForEach-Object { $_.SideIndicator + ' ' + $_.InputObject }) -join ' / ') }))
    # Una placa de video vieja guarda su memoria en un número de 32 bits: con 2 GB o más, leído con signo da negativo
    $Script:PlacaVieja = [pscustomobject]@{ } | Add-Member -MemberType ScriptMethod -Name GetValue -Value { param($n) if ($n -eq 'DriverDesc') { 'Placa vieja' } elseif ($n -eq 'HardwareInformation.MemorySize') { [int]::MinValue } } -PassThru
    $Script:ClaveVideo = [pscustomobject]@{ } | Add-Member -MemberType ScriptMethod -Name GetSubKeyNames -Value { '0000' } -PassThru | Add-Member -MemberType ScriptMethod -Name OpenSubKey -Value { param($n) if ($n -eq '0000') { $Script:PlacaVieja } else { $Script:ClaveVideo } } -PassThru
    . ([scriptblock]::Create($Script:Defs['Obtener-VramGB'].Replace('[Microsoft.Win32.Registry]::LocalMachine', '$Script:ClaveVideo'))); $gb = Obtener-VramGB 'Placa vieja'
    Comprobar ($gb -eq 2) ('la memoria de una placa de video vieja de 2 GB se lee bien ({0})' -f $gb)
    # Y con el módulo de discos de Windows ya cargado en esos hilos, que cambia los nombres de los valores
    $ps = [PowerShell]::Create(); [void]$ps.AddScript("Import-Module Storage; (Get-PhysicalDisk | Out-Null); " + $blo['PhysicalDisk']); $cm = @($ps.Invoke() | ForEach-Object { '{0}|{1}|{2}' -f $_.HealthStatus, $_.MediaType, $_.BusType } | Sort-Object); $ps.Dispose()
    $sm = @(Get-PhysicalDisk | ForEach-Object { '{0}|{1}|{2}' -f $_.HealthStatus, $_.MediaType, $_.BusType } | Sort-Object)
    Comprobar (($cm -join ' ') -eq ($sm -join ' ')) ('el estado de los discos se lee bien también con el módulo Storage cargado ({0})' -f ($cm -join ', '))
    $clave = { param($T) @($T -split "`n" | Where-Object { $_ -match '^(CpuVendor|CpuNombre|CpuX3D|CpuX3DDual|CpuDosCcd|CpuHibrido|CpuMixto|EnDominio|EsPortatil|GpuDedicada|GpuHibrida|Gpus|HayNvme|Insider|PlacaFab|RamGB) = ' }) -join "`n" }
    Comprobar ((& $clave $fichas[2]) -eq (& $clave $fichas[1])) ('y sin WMI, los datos de los que dependen las recomendaciones y el plan de energía (procesador, notebook, dominio, video, NVMe, RAM) son los mismos' + $(if ((& $clave $fichas[2]) -ne (& $clave $fichas[1])) { ' -> ' + (& $clave $fichas[2]) + ' / ' + (& $clave $fichas[1]) }))
    $pool.Close()

    # Registro: cada valor con el mismo contenido y el mismo tipo que Get-ItemProperty
    $tot = 0; $mal = @(foreach ($k in 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run', 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run', 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager', 'HKLM:\SYSTEM\CurrentControlSet\Services\BITS', 'HKCU:\Control Panel\Desktop',
        'HKCU:\Environment', 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Environment', 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion', 'HKLM:\NoExiste') {
        $p = Get-ItemProperty -LiteralPath $k -ErrorAction SilentlyContinue
        if ([bool]$p -ne [bool](Hay-ClaveReg $k)) { "${k}: si existe" }
        if (-not $p) { continue }
        foreach ($v in (Get-Item -LiteralPath $k).GetValueNames()) {
            if (-not $v) { continue }
            $a = $p.PSObject.Properties[$v].Value; $b = Leer-Reg $k $v; $tot++
            if ((@($a) -join ',') -cne (@($b) -join ',') -or ($null -eq $a) -ne ($null -eq $b) -or ($a -is [uint32]) -ne ($b -is [uint32])) { "$k $v" }
        }
    })
    # Un número grande (0xFFFFFFFF) y el valor sin nombre de una clave, que se pide como "(default)"
    $k = 'HKLM:\SOFTWARE\Classes\exefile\shell\open\command'; if ([string](Leer-Reg $k '(default)') -cne [string](Get-ItemProperty -LiteralPath $k).'(default)' -or -not (Leer-Reg $k '(default)')) { $mal += "$k (default)" }
    Comprobar ($mal.Count -eq 0 -and $tot -ge 60) ('{0} valores del registro leídos de las dos formas son iguales{1}' -f $tot, $(if ($mal.Count) { ' -> ' + ($mal -join ' / ') }))

    # Temperatura de los discos en los monitores: directo a Windows, sin el módulo Storage (deja 35 MB en memoria cada vez que se abre uno)
    . (Traer 'Leer-TempDiscoMini', 'Leer-Sensores'); $Script:Vuelta = 0; $Script:MonDiscos = @(); $cerca = { param($a, $b) [math]::Abs([double]$a - [double]$b) -le 4 }
    $deWin = @{}; try { foreach ($d in @(Get-PhysicalDisk -ErrorAction Stop)) { $g = $null; try { $g = [double]($d | Get-StorageReliabilityCounter -ErrorAction Stop).Temperature } catch { }; if ($g -gt 0 -and $g -lt 120) { $deWin[[string]$d.FriendlyName] = $g } } } catch { }
    function Get-PhysicalDisk { throw 'los monitores no tienen que cargar el módulo Storage' }
    $mini = Leer-TempDiscoMini; $sen = Leer-Sensores; $conLhm = $sen.Fuente -eq 'Libre Hardware Monitor'; $sen = @($sen.Lista | Where-Object { $_.Tipo -eq 'disco' }); $x = @($deWin.Values | Sort-Object -Descending)[0]
    Remove-Item function:Get-PhysicalDisk
    if ($deWin.Count -eq 0) { Write-Host '  (los discos de esta PC no informan la temperatura: no se compara)' -ForegroundColor Yellow }
    else { Comprobar ((& $cerca $mini.V $x) -and ($conLhm -or ($sen.Count -eq $deWin.Count -and @($sen | Where-Object { -not (& $cerca $_.V $deWin[($_.N -replace '^(Disco|Drive|Disk) ')]) }).Count -eq 0))) ('temperatura de {0} discos en los monitores: la misma que da el módulo de Windows ({1} °C el más caliente)' -f $deWin.Count, $mini.V) }

    # Apps de la Tienda: la lista sale del registro (el comando traba la ventana la primera vez)
    . (Traer 'Paquetes-Cuenta')
    $cmdt = @(try { Get-AppxPackage -ErrorAction Stop | Where-Object { -not $_.IsFramework } } catch { }); $cta = Paquetes-Cuenta
    $mal = @(foreach ($p in $cmdt) { $x = $cta[[string]$p.PackageFamilyName]; if (-not $x) { 'falta ' + $p.Name } elseif ([string]$x.PackageFullName -ne [string]$p.PackageFullName -or [string]$x.Name -ne [string]$p.Name -or [string]$x.InstallLocation -ne [string]$p.InstallLocation) { '{0}: {1} / {2}' -f $p.Name, $x.InstallLocation, $p.InstallLocation } })
    if ($cmdt.Count -eq 0) { Write-Host '  (este Windows no tiene apps de la Tienda: no se compara)' -ForegroundColor Yellow }
    else { Comprobar ($mal.Count -eq 0) ('{0} apps de la Tienda: mismo nombre, versión y carpeta que Get-AppxPackage{1}' -f $cmdt.Count, $(if ($mal.Count) { ' -> ' + ($mal -join ' / ') })) }
}

# ------------------------------------------------------------------------------------------------ Win32, hilos y GDI
Parte 12 'Win32: archivos en uso, brillo de los monitores, objetos GDI y la autoprueba completa' {
    Add-Type -AssemblyName PresentationCore, WindowsBase, System.Drawing, System.Windows.Forms
    Traer-Nativo
    Add-Type -Namespace Rt -Name Obj -MemberDefinition '[System.Runtime.InteropServices.DllImport("user32.dll")] static extern int GetGuiResources(System.IntPtr p, int q); public static int Gdi() { return GetGuiResources(System.Diagnostics.Process.GetCurrentProcess().Handle, 0); }'
    # Restart Manager: qué programa usa un archivo
    $uso = { param($Ruta, $Max = 5000) $rl = [Diagnostics.Stopwatch]::StartNew(); [void][Nativo.Bloqueos]::Empezar($Ruta, $Max); while ([Nativo.Bloqueos]::Andando -and $rl.ElapsedMilliseconds -lt 20000) { Start-Sleep -Milliseconds 15 }; @{ Fin = -not [Nativo.Bloqueos]::Andando; Yo = @([Nativo.Bloqueos]::Resultado() | Where-Object { $_.Pid -eq $PID })[0]; Falta = [Nativo.Bloqueos]::Incompleto; N = [Nativo.Bloqueos]::Revisados } }
    $d = Join-Path $carp 'en uso [v1] & ñ'; [void][IO.Directory]::CreateDirectory("$d\sub"); 1..900 | ForEach-Object { [IO.File]::WriteAllText("$d\sub\$_.txt", 'x') }
    $abiertos = @([IO.File]::Open("$d\sub\7.txt", 'Open', 'Read', 'None'), [IO.File]::Open("$d\sub\888.txt", 'Open', 'Read', 'None'))
    try { $u1 = & $uso "$d\sub\7.txt"; $u2 = & $uso $d; $u4 = & $uso $d 300 } finally { $abiertos | ForEach-Object { $_.Close() } }
    $u3 = & $uso $d
    Comprobar ($u1.Fin -and $u1.Yo -and -not $u1.Falta -and $u2.Yo.Archivos -eq 2 -and $u2.N -eq 900 -and -not $u2.Falta) 'dice qué programa usa un archivo, y cuáles de los 900 de una carpeta (en varios lotes)'
    Comprobar ($u3.Fin -and -not $u3.Yo -and -not $u3.Falta -and $u4.Falta) 'cuando se cierran, dice que nadie los usa; y si no llegó a revisar todo, no lo asegura'
    # Rutas difíciles: más de 260 letras, una que no existe, de red y un archivo que Windows tiene tomado
    $largo = "$d\" + ((1..6 | ForEach-Object { 'carpeta de nombre bastante largo para pasar el limite ' + $_ }) -join '\')
    & "$env:SystemRoot\System32\cmd.exe" /d /c "md `"\\?\$largo`" & echo x> `"\\?\$largo\x.txt`"" 2>&1 | Out-Null
    $u5 = & $uso $d; $u6 = & $uso (Join-Path $carp 'no existe'); $u7 = & $uso "\\localhost\$($env:SystemDrive[0])`$\Windows\win.ini"; $u8 = & $uso "$env:SystemRoot\System32\config\SYSTEM"
    & "$env:SystemRoot\System32\cmd.exe" /d /c "rd /s /q `"\\?\$d`"" 2>&1 | Out-Null
    Comprobar ($largo.Length -gt 260 -and $u5.Fin -and $u5.Falta -and $u5.N -ge 900 -and $u6.Fin -and $u6.Falta) ('con una ruta de {0} letras adentro, o una que no existe, termina y avisa que algo quedó sin revisar' -f $largo.Length)
    Comprobar ($u7.Fin -and $u8.Fin) 'con una ruta de red y con un archivo tomado por Windows, termina sin colgarse'
    # Brillo por DDC/CI: se pide y se sigue; los monitores contestan en otro hilo
    $h0 = (Get-Process -Id $PID).HandleCount; $rl = [Diagnostics.Stopwatch]::StartNew(); $max = 0.0
    1..5 | ForEach-Object { $a = $rl.Elapsed.TotalMilliseconds; [Nativo.Brillo]::Pedir(); $max = [math]::Max($max, $rl.Elapsed.TotalMilliseconds - $a) }
    while ([Nativo.Brillo]::Ocupado -and $rl.ElapsedMilliseconds -lt 25000) { Start-Sleep -Milliseconds 15 }
    Comprobar ($max -lt 100 -and -not [Nativo.Brillo]::Ocupado -and (Get-Process -Id $PID).HandleCount - $h0 -lt 60) ('pedir el brillo no espera a los monitores ({0:N1} ms en la ventana; contestaron {1} en {2} ms)' -f $max, [Nativo.Brillo]::Leido.Count, $rl.ElapsedMilliseconds)
    # La misma clase con dos monitores inventados: contestan de a uno, y el segundo no acepta cambios. Lo que se puso es lo que se ve.
    $cn = $Script:CsNativo
    $cl = $cn.Substring($cn.IndexOf('public static class Brillo {')); $cl = $cl.Substring(0, $cl.IndexOf('public static class', 20)); $cl = $cl.Substring(0, $cl.LastIndexOf('}') + 1)
    $cl = [regex]::Replace($cl, '\[DllImport\("(dxva2|user32)\.dll"\)\][^\r\n]*', ''); $i = $cl.IndexOf('static void PorCada(ConMonitor hacer)'); if ($i -lt 0) { throw 'la clase Brillo cambió' }
    $cl = $cl.Substring(0, $i) + 'static void PorCada(ConMonitor hacer) { for (int i = 0; i < Actual.Length; i++) { FISICO f = new FISICO(); f.h = new IntPtr(i); f.desc = "Monitor " + (i + 1); hacer(i, f); } }
        public static int[] Actual = new int[] { 80, 50 };
        static bool GetMonitorBrightness(IntPtr h, out uint min, out uint cur, out uint max) { cur = (uint)Actual[h.ToInt32()]; Thread.Sleep(150); min = 0; max = 100; return true; }
        static bool SetMonitorBrightness(IntPtr h, uint v) { Thread.Sleep(40); if (h.ToInt32() == 1) return false; Actual[h.ToInt32()] = (int)v; return true; }
    }'
    Add-Type -TypeDefinition ("using System; using System.Threading; using System.Runtime.InteropServices;`nnamespace RtMon { " + $cl + ' }')
    $listo = { $rl = [Diagnostics.Stopwatch]::StartNew(); while ([RtMon.Brillo]::Ocupado -and $rl.ElapsedMilliseconds -lt 5000) { Start-Sleep -Milliseconds 10 } }
    [RtMon.Brillo]::Pedir(); Start-Sleep -Milliseconds 40; [RtMon.Brillo]::Poner(0, 30); & $listo; $b1 = [RtMon.Brillo]::Leido -join ' '; [RtMon.Brillo]::Poner(1, 20); & $listo; $b2 = [RtMon.Brillo]::Leido -join ' '
    Comprobar ([RtMon.Brillo]::Actual[0] -eq 30 -and $b1 -eq 'Monitor 1|0|30|100 Monitor 2|0|50|100' -and $b2 -eq $b1) ('el brillo que se pone mientras los monitores contestan es el que queda a la vista, y el que un monitor rechaza no ({0})' -f $b2)
    # Íconos: cada uno se convierte y se devuelve a Windows
    . (Traer 'Imagen-Icono'); $Script:CacheIconos = @{}
    $de = @("$env:SystemRoot\explorer.exe", "$env:SystemRoot\System32\notepad.exe", "$env:SystemRoot\System32\shell32.dll", "$env:SystemRoot\System32\cmd.exe" | Where-Object { [IO.File]::Exists($_) })
    foreach ($x in $de) { [void](Imagen-Icono $x) }; [GC]::Collect(); [GC]::WaitForPendingFinalizers(); $g0 = [Rt.Obj]::Gdi(); $sinCongelar = 0
    1..75 | ForEach-Object { $Script:CacheIconos.Clear(); foreach ($x in $de) { $im = Imagen-Icono $x; if (-not $im -or -not $im.IsFrozen) { $sinCongelar++ } } }
    [GC]::Collect(); [GC]::WaitForPendingFinalizers(); $g1 = [Rt.Obj]::Gdi()
    Comprobar ($sinCongelar -eq 0 -and $g1 - $g0 -le 5) ('{0} íconos leídos: todos congelados y los objetos GDI pasan de {1} a {2}' -f (75 * $de.Count), $g0, $g1)
    # La ventana entera: esconderla, Panel rápido, monitor chico, todas las pestañas y todos los temas, varias veces
    $foto = Foto-Equipo
    $r = Iniciar-CopiaAislada -Script $Script -Modulo (Join-Path $PSScriptRoot 'modulos\mod-redteam.ps1') -Etiqueta ($Script:Etiq + '-gdi') -LimiteSeg 240 -Entorno @{ RT_MODO = 'normal'; RT_CICLOS = '5' } -Conservar:$Script:Conservar
    $l = @($r.Resultado.ciclos)
    if ($r.Error -or $r.Resultado.ERROR -or $l.Count -ne 5) { Comprobar $false ('los ciclos de ventana, paneles, pestañas y temas: {0} {1} ({2} hechos)' -f $r.Error, $r.Resultado.ERROR, $l.Count) }
    else {
        # En los primeros se cargan íconos y fuentes que quedan guardados: una fuga se ve porque sigue subiendo después
        Comprobar ($l[4].Gdi - $l[1].Gdi -le 10 -and $l[4].User - $l[1].User -le 6) ('5 vueltas de ventana, paneles, pestañas y temas sin fugas: GDI {0}, User {1}' -f (@($l | ForEach-Object { $_.Gdi }) -join ' > '), (@($l | ForEach-Object { $_.User }) -join ' > '))
        Comprobar ($l[4].Memoria - $l[2].Memoria -le 25) ('y la memoria no sigue subiendo: {0} MB' -f (@($l | ForEach-Object { $_.Memoria }) -join ' > '))
        $dib = $r.Resultado.dibujo
        Comprobar ($dib -and $dib.trabajando -ge 10 -and $dib.abierta -le 6 -and $dib.escondida -le 6) ('quieta no se dibuja sola: {0} cuadros en 1,5 s abierta y {1} escondida ({2} mientras trabaja)' -f $dib.abierta, $dib.escondida, $dib.trabajando)
        Comprobar (@($r.Resultado.'errores al final').Count -eq 0) ('sin errores en el registro{0}' -f $(if (@($r.Resultado.'errores al final').Count) { ' -> ' + (@($r.Resultado.'errores al final') -join ' / ') }))
        $pasos = @($r.Resultado.autoprueba | Where-Object { $_ -match '^\[(OK|AVISO|ERROR)' }); $malos = @($pasos | Where-Object { $_ -notlike '`[OK*' })
        Comprobar ($pasos.Count -ge 48 -and $malos.Count -eq 0) ('la autoprueba completa de la app: {0} de {1} pasos bien{2}' -f ($pasos.Count - $malos.Count), $pasos.Count, $(if ($malos.Count) { ' -> ' + ($malos -join ' / ') }))
    }
    Comprobar-Foto $foto
}

# ------------------------------------------------------------------------------------------------ el código entero
Parte 13 'El código entero: trampas de PowerShell 5.1, nombres internos, accesos directos y la web' {
    $T = @{ Cmd = [System.Management.Automation.Language.CommandAst]; Fn = [System.Management.Automation.Language.FunctionDefinitionAst]; Par = [System.Management.Automation.Language.CommandParameterAst]; Var = [System.Management.Automation.Language.VariableExpressionAst]
        Met = [System.Management.Automation.Language.InvokeMemberExpressionAst]; Bin = [System.Management.Automation.Language.BinaryExpressionAst]; Blq = [System.Management.Automation.Language.ScriptBlockExpressionAst]; Try = [System.Management.Automation.Language.TryStatementAst]
        Asi = [System.Management.Automation.Language.AssignmentStatementAst]; Cad = [System.Management.Automation.Language.ForEachStatementAst]; Pam = [System.Management.Automation.Language.ParameterAst]; Tub = [System.Management.Automation.Language.PipelineAst] }
    $cmds = @($ast.FindAll({ param($x) $x -is $T.Cmd }, $true)); $fns = @($ast.FindAll({ param($x) $x -is $T.Fn }, $true)); $mets = @($ast.FindAll({ param($x) $x -is $T.Met -and $x.Static }, $true))
    $lugar = { param($X) $p = $X.Parent; while ($p -and $p -isnot $T.Fn) { $p = $p.Parent }; '{0} {1}' -f $X.Extent.StartLineNumber, $(if ($p) { $p.Name } else { '(suelto)' }) }
    $decir = { param($Mal, $Texto) $m = @($Mal); Comprobar ($m.Count -eq 0) ($Texto + $(if ($m.Count) { ' -> ' + (@($m | Select-Object -First 6) -join ' / ') })) }

    # Rutas: con -Path (o sin decir nada) los corchetes son comodines, y una carpeta como "Juego [Steam]" no se encuentra
    $lista = 'Get-ChildItem', 'Get-Item', 'Remove-Item', 'Test-Path', 'Get-Content', 'Set-Content', 'Add-Content', 'Copy-Item', 'Move-Item', 'Rename-Item', 'Get-FileHash', 'Get-Acl', 'Set-Acl', 'Resolve-Path', 'Import-Csv', 'Export-Csv', 'Get-AuthenticodeSignature', 'Unblock-File', 'Out-File', 'Get-ItemProperty', 'Compress-Archive', 'Expand-Archive'
    & $decir @(foreach ($c in $cmds) {
        if ($lista -notcontains $c.GetCommandName() -or $c.Extent.Text -match '-Literal') { continue }
        $arg = $null
        for ($i = 1; $i -lt $c.CommandElements.Count; $i++) {
            $e = $c.CommandElements[$i]
            if ($e -is $T.Par) { if (@('Path', 'FilePath', 'DestinationPath') -contains $e.ParameterName) { $arg = $c.CommandElements[$i + 1]; break }; if (@('Force', 'Recurse', 'Directory', 'File', 'Raw', 'Quiet') -notcontains $e.ParameterName) { $i++ }; continue }
            $arg = $e; break
        }
        # Pueden quedar: rutas escritas ahí mismo, las de la carpeta de datos o la de Windows, y las que usan el * a propósito
        if (-not $arg -or $arg.Extent.Text -match '^\(?[''"]?(HK(LM|CU|U|CR):|function:|variable:|env:|registry::)|^''|^"[^$]*"$|\$Script:(Dir|Ruta)|\$env:(windir|SystemRoot|ProgramData|SystemDrive)|\*') { continue }
        $l = & $lugar $c; if ($l -like '* Exportar-Programas') { continue }   # recorre 'HKLM:\...\Uninstall\*'
        '{0}: {1}' -f $l, $c.CommandElements[0].Extent.Text
    }) 'toda ruta que llega en una variable se toma tal cual (-LiteralPath)'

    # Comandos y parámetros que no existen: PowerShell recién lo dice al llegar a esa línea
    $propias = @{}; foreach ($f in $fns) { $propias[$f.Name] = @(@($f.Parameters) + @($(if ($f.Body.ParamBlock) { $f.Body.ParamBlock.Parameters })) | Where-Object { $_ } | ForEach-Object { $_.Name.VariablePath.UserPath }) }
    $hay = @{}
    & $decir @(@(foreach ($c in $cmds) {
        $n = $c.GetCommandName(); if (-not $n) { continue }
        if ($propias.ContainsKey($n)) { foreach ($e in $c.CommandElements) { if ($e -is $T.Par -and @('ErrorAction', 'Verbose') -notcontains $e.ParameterName -and -not @($propias[$n] | Where-Object { $_ -like ($e.ParameterName + '*') }).Count) { '{0}: {1} no tiene -{2}' -f (& $lugar $c), $n, $e.ParameterName } }; continue }
        if (-not $hay.ContainsKey($n)) { $hay[$n] = [bool](Get-Command $n -ErrorAction SilentlyContinue) }
        if (-not $hay[$n]) { '{0}: no existe {1}' -f (& $lugar $c), $n }
    }) + @($fns | Group-Object Name | Where-Object { $_.Count -gt 1 } | ForEach-Object { 'definida dos veces: ' + $_.Name })) ('los {0} comandos distintos existen, y las llamadas a las {1} funciones propias usan parámetros que existen' -f $hay.Count, $propias.Count)

    & $decir @($ast.FindAll({ param($x) $x -is $T.Bin -and $x.Right.Extent.Text -eq '$null' -and @('Ieq', 'Ine', 'Ceq', 'Cne') -contains [string]$x.Operator }, $true) | ForEach-Object { '{0}: {1}' -f (& $lugar $_), $_.Extent.Text }) 'ninguna comparación con $null a la derecha (con una lista filtra en vez de comparar)'
    # Con un entero de un lado, Min y Max usan la versión de enteros: pierde los decimales, y con más de 2.147.483.647 da error
    & $decir @(foreach ($x in $mets) {
        if ($x.Expression.Extent.Text -notmatch '^\[(System\.)?math\]$' -or @('Min', 'Max') -notcontains $x.Member.Extent.Text -or $x.Arguments.Count -ne 2) { continue }
        $a = @($x.Arguments | ForEach-Object { $_.Extent.Text }); $otro = @($a | Where-Object { $_ -notmatch '^\(?-?\d\)?$' })
        if ($otro.Count -ne 1 -or $otro[0] -notmatch '/|(?i)bytes|\$(antes|queda|libres?|tama|peso)' -or $otro[0] -match '^\(?\[(int|long|math)\]|Width|Height') { continue }
        '{0}: {1}' -f (& $lugar $x), $x.Extent.Text
    }) 'ningún mínimo o máximo entre un entero y un número con decimales o de bytes'
    & $decir @($mets | Where-Object { $_.Expression.Extent.Text -match '^\[(double|decimal|single|float|datetime)\]$' -and @('Parse', 'TryParse') -contains $_.Member.Extent.Text -and $_.Extent.Text -notmatch 'InvariantCulture|\$inv\b' } | ForEach-Object { '{0}: {1}' -f (& $lugar $_), $_.Extent.Text }) 'los números con decimales y las fechas se leen igual con cualquier idioma de Windows'

    # Lo que se arma en otro hilo o de a tandas no ve las variables de la función que lo pidió
    $solas = 'true', 'false', 'null', '_', 'PSItem', 'args', 'Matches', 'PID', 'input', 'this', 'LASTEXITCODE', 'Error', 'Host', 'PSVersionTable', 'PSCmdlet', 'MyInvocation', 'PSScriptRoot', 'PSBoundParameters'
    $nb = 0
    & $decir @(foreach ($c in $cmds) {
        if (@('Por-Tandas', 'Pedir-EnFondo') -notcontains $c.GetCommandName()) { continue }
        foreach ($b in @($c.CommandElements | Where-Object { $_ -is $T.Blq })) {
            $nb++; $tiene = @{}
            foreach ($a in $b.ScriptBlock.FindAll({ param($x) $x -is $T.Asi -or $x -is $T.Cad -or $x -is $T.Pam }, $true)) { foreach ($v in $(if ($a -is $T.Asi) { $a.Left.FindAll({ param($x) $x -is $T.Var }, $true) } elseif ($a -is $T.Cad) { $a.Variable } else { $a.Name })) { $tiene[$v.VariablePath.UserPath] = 1 } }
            foreach ($v in $b.ScriptBlock.FindAll({ param($x) $x -is $T.Var }, $true)) { $w = $v.VariablePath; if (-not $w.IsScript -and -not $w.IsGlobal -and -not $w.IsDriveQualified -and $solas -notcontains $w.UserPath -and -not $tiene.ContainsKey($w.UserPath)) { '{0}: ${1}' -f (& $lugar $v), $w.UserPath } }
        }
    }) 'los bloques que corren después o en otro hilo no usan variables que ahí no existen'
    Comprobar ($nb -ge 20) ('  ({0} bloques revisados)' -f $nb)
    # Red: "Status" de Get-NetAdapter llega vacío con varios hilos a la vez. Eventos: Get-WinEvent se corta si el servicio está detenido
    & $decir @(@($ast.FindAll({ param($x) $x -is $T.Tub -and $x.Extent.Text -match '^[@(]*Get-NetAdapter\b' -and $x.Extent.Text -match '\$_\.Status\b' }, $true) | ForEach-Object { '{0}: Get-NetAdapter y Status' -f (& $lugar $_) }) + @(foreach ($c in $cmds) {
        if ($c.GetCommandName() -ne 'Get-WinEvent') { continue }
        $p = $c.Parent; while ($p -and -not ($p -is $T.Try -and $p.Body.Extent.StartOffset -le $c.Extent.StartOffset -and $p.Body.Extent.EndOffset -ge $c.Extent.EndOffset)) { $p = $p.Parent }
        if (-not $p) { '{0}: Get-WinEvent sin try' -f (& $lugar $c) }
    })) 'las consultas de red y de eventos usan la forma que no falla'

    # Mis apps: borrar más de 2 GB de caché terminaba en error después de haberla borrado
    & {
        . (Traer 'Ejecutar-MisApps', 'Cant')
        function Dialogo { 0 }; function Correr-Tarea($N, $B) { . $B }; function App-Abierta { $false }; function Borrar-Carpeta { $Script:Borradas++ }; function Bytes-Carpeta { $(if ($Script:Borradas) { [double]1GB } else { [double]7GB }) }
        function Detectar-MisApps { }; function Mostrar-MisApps { }; function Evaluar-Estados { }; function Respaldo-Anda { $true }
        $Script:Borradas = 0; $Script:Simulacion = $false; $Script:AppsCacheMB = @{}; $Script:Log.Clear()
        $Script:AppsOps = @([pscustomobject]@{ Op = 'cache'; Cb = [pscustomobject]@{ IsChecked = $true }; A = @{ D = @{ Id = 'x'; N = 'Una app' }; Aj = @(); Cache = @(@{ Rutas = @($carp) }) } })
        try { Ejecutar-MisApps $false } catch { $Script:Log.Add('ERROR ' + $_) | Out-Null }
    }
    Comprobar ($Script:Borradas -eq 1 -and (Con 'ERROR') -eq 0 -and @($Script:Log | Where-Object { $_ -like 'OK *6144 MB*' }).Count -eq 1) ('borrar 6 GB de caché de una app se anota bien' + $(if (Con 'ERROR') { ' -> ' + ($Script:Log -join ' / ') }))

    # Accesos directos: el ícono se lee del archivo, sin abrir Windows Script Host; tiene que decir lo mismo que él
    . (Traer 'Iconos-DelAcceso')
    $sh = New-Object -ComObject WScript.Shell; $lnk = Join-Path $carp 'acceso.lnk'; $mal = @()
    foreach ($q in @(@('C:\ProgramData\ChauriTune\chauritune-icono-6-azul.ico', 1), @('C:\ProgramData\ChauriTune\chauritune-reloj-2-océano.ico', 1), @('%ProgramData%\ChauriTune\chauritune-icono-6-alto contraste.ico', 1), @('C:\Otra cosa\programa.exe', 0), @('C:\ProgramData\ChauriTune\chauritune-icono-6-verde.ico', 1))) {
        $a = $sh.CreateShortcut($lnk); $a.TargetPath = "$env:SystemRoot\System32\notepad.exe"; $a.Description = 'prueba'; $a.IconLocation = $q[0] + ',0'; $a.Save()
        $r = @(Iconos-DelAcceso $lnk); if ($r.Count -lt $q[1] -or @($r | Where-Object { [IO.Path]::GetFileName($_) -ne [IO.Path]::GetFileName($q[0]) }).Count) { $mal += ('{0}: {1}' -f $q[0], ($r -join '|')) }
    }
    [void][Runtime.InteropServices.Marshal]::ReleaseComObject($sh)
    & $decir $mal 'el ícono que usa cada acceso directo se lee bien, también después de cambiarlo'

    # Una tarea abierta desde adentro de otra no corre, y nadie se entera: ninguna tiene que poder llegar a otra
    $masTarde = 'Con-Retardo', 'Avisar-App', 'Por-Tandas', 'Pedir-EnFondo', 'Iniciar-Previo', 'Fila-Accion', 'Recuadro-Entorno'   # lo que reciben corre después (un botón, un reloj)
    $llama = @{}; $tareas = @{}
    foreach ($c in $cmds) {
        $nom = $c.GetCommandName(); if (-not $nom -or ($nom -ne 'Correr-Tarea' -and -not $propias.ContainsKey($nom))) { continue }
        $x = $c.Parent; $bloque = $false; $de = ''
        while ($x) {
            if ($x -is $T.Fn) { $de = $x.Name; break }
            if ($x -is $T.Blq) { $bloque = $true }
            elseif ($bloque -and $x -is $T.Met -and [string]$x.Member -match '^(Add_|BeginInvoke|InvokeAsync|AddHandler)') { break }
            elseif ($bloque -and $x -is $T.Cmd -and $x -ne $c) {
                $q = $x.GetCommandName(); if ($masTarde -contains $q) { break }
                if ($q -eq 'Correr-Tarea') { $de = 'tarea ' + $x.Extent.StartLineNumber; $tareas[$de] = [string]$x.CommandElements[1].Extent.Text; break }
            }
            $x = $x.Parent
        }
        if ($de) { if (-not $llama[$de]) { $llama[$de] = @{} }; $llama[$de][$nom] = 1 }
    }
    & $decir @(foreach ($ta in $tareas.Keys) {
        $cola = [System.Collections.Queue]::new(); $visto = @{}; $cola.Enqueue(@($ta, $tareas[$ta]))
        while ($cola.Count) {
            $x = $cola.Dequeue(); if (-not $llama[$x[0]]) { continue }
            foreach ($k in $llama[$x[0]].Keys) { if ($k -eq 'Correr-Tarea') { $x[1] } elseif (-not $visto[$k]) { $visto[$k] = 1; $cola.Enqueue(@($k, ($x[1] + ' > ' + $k))) } }
        }
    }) ('ninguna de las {0} tareas abre otra desde adentro (la segunda no correría)' -f $tareas.Count)

    # Los dos idiomas: fuera de los textos, palabra por palabra lo mismo
    if ($Ingles) {
        $fichas = { param($Ruta)
            $tk2 = $null; $er2 = $null; [void][System.Management.Automation.Language.Parser]::ParseFile($Ruta, [ref]$tk2, [ref]$er2); $l = [System.Collections.Generic.List[string]]::new(); $ant = ''
            foreach ($x in $tk2) { $k = [string]$x.Kind; if ($k -eq 'Comment' -or $k -eq 'NewLine') { continue }; $tx = $x.Text; if ($k -match 'String') { if ($ant -ne '[') { $tx = "''" } }; $l.Add($tx); $ant = $tx }
            return , $l
        }
        $f1 = & $fichas $Script; $f2 = & $fichas $Ingles; $d = @(for ($i = 0; $i -lt [math]::Max($f1.Count, $f2.Count); $i++) { if ($f1[$i] -cne $f2[$i]) { '{0} por {1}' -f $f1[$i], $f2[$i]; if ($i -gt $f2.Count) { break } } })
        & $decir $d ('español e inglés: los {0} nombres, órdenes y claves internas son los mismos' -f $f1.Count)
    }

    # La web (si está en esta carpeta): política de seguridad, nada escrito adentro de la página, enlaces y huellas
    $docs = Join-Path (Raiz-Proyecto) 'docs'
    if (-not [IO.Directory]::Exists($docs)) { Write-Host '  (la web no está en esta carpeta)'; return }
    $js = [IO.File]::ReadAllText("$docs\app.js"); $mal = @()
    # La que lleva a Discord no se toca: la app, el README y la web apuntan a ella. Es la publicada, byte por byte (como la identifica git)
    $b = [IO.File]::ReadAllBytes("$docs\discord\index.html"); $h1 = [Security.Cryptography.SHA1]::Create(); $b = [byte[]]([Text.Encoding]::ASCII.GetBytes(('blob {0}{1}' -f $b.Length, [char]0)) + $b)
    if (([BitConverter]::ToString($h1.ComputeHash($b)) -replace '-', '') -ne '9C22E5F059AED0BE27B2AC6AB1B233689899B5A0') { $mal += 'discord\index.html: no es la publicada' }; $h1.Dispose()
    foreach ($n in 'index.html', 'discord\index.html') {
        $h = [regex]::Replace([IO.File]::ReadAllText("$docs\$n"), '(?s)<!--.*?-->', '')
        if ($n -eq 'index.html') {
            $pol = [regex]::Match($h, '<meta http-equiv="Content-Security-Policy" content="([^"]+)"').Groups[1].Value
            if ($pol -notmatch "default-src 'none'" -or $pol -match "unsafe|\*|data:|http:" -or $h.IndexOf($pol) -gt $h.IndexOf('<title')) { $mal += "${n}: política de seguridad" }
            if ($h -match '(?i)<script(?![^>]*(\bsrc=|type="application/ld\+json"))|<style|\sstyle="|\son[a-z]+="|javascript:') { $mal += ('{0}: código o estilos escritos adentro ({1})' -f $n, $Matches[0]) }
        }
        foreach ($m in [regex]::Matches($h, '<a\b[^>]*>')) { if ($m.Value -match 'target="_blank"' -and $m.Value -notmatch 'rel="[^"]*noopener') { $mal += "${n}: enlace sin noopener" }; if ($m.Value -match 'href="http:') { $mal += "${n}: enlace sin https" } }
        foreach ($m in [regex]::Matches($h, '(?:src|href)="(?!https?:|#|mailto:)([^"?#]+)')) { $r = Join-Path (Split-Path "$docs\$n") $m.Groups[1].Value.Replace('/', '\'); if (-not [IO.File]::Exists($r) -and -not [IO.Directory]::Exists($r)) { $mal += ('{0}: no está {1}' -f $n, $m.Groups[1].Value) } }
        if ($h -match 'releases/latest') { $mal += "${n}: baja la última versión, que puede no ser la de las huellas" }
        foreach ($m in [regex]::Matches($h, '\b[0-9a-f]{64}\b')) { if (-not $js.Contains("'" + $m.Value + "'")) { $mal += ('{0}: huella {1} que el verificador no conoce' -f $n, $m.Value.Substring(0, 8)) } }
    }
    foreach ($a in [IO.Directory]::GetFiles($docs, '*.js', 'AllDirectories')) { if ([IO.File]::ReadAllText($a) -match '\beval\(|new Function|document\.write|insertAdjacentHTML|outerHTML\s*=|releases/latest') { $mal += ('{0}: {1}' -f [IO.Path]::GetFileName($a), $Matches[0]) } }
    if ([regex]::Matches($js, 'innerHTML\s*=(?!=)').Count -ne 1) { $mal += 'app.js: más de un innerHTML' }
    & $decir $mal 'web: política de seguridad, nada escrito adentro de la página, enlaces, archivos y huellas; y la de Discord es la publicada'
}

# ------------------------------------------------------------------------------------------------ tareas, pestañas y partidas
Parte 14 'Tareas y pestañas que se abren de a poco, servicios lentos, partidas y lo que se ofrece restaurar' {
    Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase
    # Lo que podría cambiar algo de esta PC corta la prueba
    foreach ($n in 'Set-ItemProperty', 'Remove-ItemProperty', 'New-ItemProperty', 'New-Item', 'Set-Service', 'Start-Process', 'Stop-Process', 'Get-CimInstance') { Set-Item -Path ('function:' + $n) -Value ([scriptblock]::Create("throw 'la prueba no puede usar $n'")) }
    $disp = [System.Windows.Threading.Dispatcher]::CurrentDispatcher; $AstNs = 'System.Management.Automation.Language'
    # El código de verdad de un botón
    $boton = { param($Nombre) $m = $ast.Find({ param($x) $x -is [System.Management.Automation.Language.InvokeMemberExpressionAst] -and [string]$x.Member -eq 'Add_Click' -and [string]$x.Expression -match ('\W' + $Nombre + '\W*$') }, $true); if (-not $m) { throw ('no está el botón ' + $Nombre) }; $t = $m.Arguments[0].Extent.Text.Trim(); [scriptblock]::Create($t.Substring(1, $t.Length - 2)) }

    # ---- Pestañas: las listas largas se completan de a tandas, y mientras tanto la ventana atiende clics
    . (Traer 'Por-Tandas', 'Programar-Tanda', 'Seguir-Tanda', 'Hay-Tanda', 'Terminar-Tandas', 'Mostrar-DeAPoco', 'Pedir-EnFondo', 'Atender-Pedidos', 'Correr-Carga', 'Correr-Tarea', 'Actualizar-UI', 'Mostrar-Instalados', 'Marcar-Sugeridos', 'Resumen-Instalados', 'Armar-ListaPartida', 'Iniciar-ModoPartida', 'Mostrar-MisApps', 'Ir-Arriba',
        '$Script:PatAv', '$Script:PatBloat', '$Script:PatOpt', '$Script:NombresTipoApp', '$Script:NombresCatApps', '$Script:PartidaSinForzar')
    # La lista de la Tienda la contesta otro hilo, 300 ms después
    $t = [regex]::Replace($Script:Defs['Cargar-Pestana'], "\{\s*Get-AppxPackage -ErrorAction Stop[\s\S]*?InstallLocation\s*\}", '{ Start-Sleep -Milliseconds 300; 1..4 }'); if ($t -ceq $Script:Defs['Cargar-Pestana']) { throw 'la consulta de las apps de la Tienda cambió' }
    $x = [regex]::Replace($t, "\{\s*@\(Get-CimInstance Win32_Service [\s\S]*?DisplayName\)\s*\}", '{ Start-Sleep -Milliseconds 200; 1..3 }'); if ($x -ceq $t) { throw 'la consulta de los servicios cambió' }
    . ([scriptblock]::Create($x))
    $Script:Tandas = @{}; $Script:Pedidos = @{}; $Script:RelojPedidos = $null; $Script:Retardos = @{}; $Script:EnTandas = $false; $Script:SinBombear = $false; $Script:Ocupado = $false; $Script:MiniMon = $null; $Script:Simulacion = $true
    $Script:InstCache = $null; $Script:InstCargado = $false; $Script:InstProg = $null; $Script:JuegosUIArmada = $false; $Script:TamPendientes = @{}; $Script:PfCongelado = $null; $Script:HistSucio = $false; $Script:EstadoAj = $null; $Script:Tareas = 0
    $Script:DesFiltro = 'todos'; $Script:DesCat = 'todos'; $Script:DesOrden = 'nombre'; $Script:DesInverso = $false; $Script:AppsFiltro = 'todas'; $Script:AppsOrden = 'uso'; $Script:AppsInverso = $false; $Script:AppsOps = [System.Collections.ArrayList]::new(); $Script:AppsCacheMB = @{}; $Script:PartidaCerrados = @()
    $Script:Ventana = [pscustomobject]@{ IsVisible = $true; Dispatcher = $disp }
    $lst = [System.Windows.Controls.ListBox]::new(); $lst.SelectionMode = 'Extended'; $nuevoTexto = { [System.Windows.Controls.TextBlock]::new() }
    $Script:Ctl = @{ LstDes = $lst; TxtDesBuscar = [System.Windows.Controls.TextBox]::new(); TxtDesDetalle = (& $nuevoTexto); PanelPartida = [System.Windows.Controls.WrapPanel]::new(); PanelMisApps = [System.Windows.Controls.WrapPanel]::new(); TxtAppsResumen = (& $nuevoTexto)
        Tabs = @{ IsEnabled = $true }; BtnPunto = @{ IsEnabled = $true }; ChkSim = @{ IsEnabled = $true }; Progreso = @{ Visibility = $null } }
    foreach ($n in 'Sincronizar-Respaldo', 'Refrescar-Estados', 'Destapar', 'Aplicar-Tamanos', 'Quitar-IconosPend', 'Marcar-BotonesDes', 'Marcar-BotonesApps', 'Fecha-DeInstalado', 'Construir-MisJuegos', 'Mostrar-RecomJuegos', 'Asegurar-JuegosUI', 'Listar-Juegos', 'Procesos-Sesion', 'Guardar-MarcadosPartida', 'Imagen-Icono', 'Iniciar-Sesion') { Set-Item -Path ('function:' + $n) -Value {} }
    # Como el de verdad: cada línea del registro deja que la ventana atienda lo que tenga pendiente
    function Registrar { param([string]$Mensaje, [string]$Nivel = 'INFO') if ($Nivel -eq 'ERROR') { $Script:ErroresLog++ }; [void]$Script:Log.Add(('{0} {1}' -f $Nivel, $Mensaje)); Actualizar-UI }
    # En el elemento número N de una lista llega un clic: se atiende apenas la tanda suelta la ventana
    function Contar-Fila { $Script:Filas++; if ($Script:ClicEn -and $Script:Filas -eq $Script:ClicEn.N) { [void]$disp.BeginInvoke([System.Windows.Threading.DispatcherPriority]::Input, [Action]$Script:ClicEn.Que); $Script:ClicEn = $null }; Start-Sleep -Milliseconds 3 }
    function Nueva-FilaDes { Contar-Fila; [System.Windows.Controls.Grid]::new() }
    function Icono-DeComando { Contar-Fila }
    function Nuevo-Icono { Contar-Fila; [System.Windows.Controls.Border]::new() }
    function Icono-Instalado { [System.Windows.Controls.Border]::new() }
    function Fila-ConIcono { param($Icono, $Texto) [string]$Texto }
    function Nueva-OpcionApp { & $nuevoTexto }; function Nueva-Pastilla { & $nuevoTexto }; function Ancho-TarjetaApp { 300 }; function Estado-Acel { 'no' }; function Texto-UsoApp { '' }; function Dias-SinUso { 30 }
    function Detalle-Instalado { if ($Script:Ctl.LstDes.SelectedItems.Count) { $Script:Ctl.TxtDesDetalle.Text = 'el detalle del elegido' } }
    function Obtener-Instalados {
        param([string]$Solo = '', $Paquetes = $null)
        $l = @(foreach ($n in @('McAfee LiveSafe', 'Norton 360', 'WildTangent Games', 'Candy Crush Saga', 'Booking.com') + @(1..$Script:Relleno | ForEach-Object { 'Programa {0:000}' -f $_ })) { [pscustomobject]@{ N = $n; Ver = '1'; Editor = 'x'; MB = 10; Tipo = 'Programa'; Id = $n; Loc = ''; Prot = $false; Motivo = '' } })
        $t = @(1..4 | ForEach-Object { [pscustomobject]@{ N = "App $_"; Ver = '1'; Editor = 'x'; MB = 10; Tipo = 'Tienda'; Id = "App $_"; Loc = ''; Prot = $false; Motivo = '' } })
        if ($Solo -eq 'programas') { return $l }; if ($Solo -eq 'tienda') { return $t }; return @($l + $t)
    }
    function Candidatos-Partida { foreach ($n in @(1..30 | ForEach-Object { "prog$_" }) + 'chrome', 'discord') { @{ N = $n; Nom = $n; Ruta = 'x'; Ventana = $true } } }
    $porMenu = { param($Pest) $Script:SinBombear = $true; $Script:EnTandas = $true; try { Cargar-Pestana $Pest } finally { $Script:SinBombear = $false; $Script:EnTandas = $false } }
    $esperar = { $rl = [Diagnostics.Stopwatch]::StartNew(); do { $disp.Invoke([Action]{ }, [System.Windows.Threading.DispatcherPriority]::ContextIdle); if ($Script:Pedidos.Count) { Start-Sleep -Milliseconds 5; Atender-Pedidos } } while (($Script:Pedidos.Count -or $Script:Tandas.Count) -and $rl.ElapsedMilliseconds -lt 15000); $disp.Invoke([Action]{ }, [System.Windows.Threading.DispatcherPriority]::ContextIdle) }
    $marcadas = { @($lst.Items | Where-Object { $_.IsSelected }).Count }
    $Script:Log.Clear(); $Script:ErroresLog = 0; $Script:Relleno = 40; $Script:Filas = 0; $Script:ClicEn = $null

    & $porMenu 'Desinstalar'; $disp.Invoke([Action]{ }, [System.Windows.Threading.DispatcherPriority]::ContextIdle); $falta = $Script:Pedidos.Count; $lee = [string]$Script:Ctl.TxtDesDetalle.Text
    & (& $boton 'BtnDesBloat'); $m1 = & $marcadas; & $esperar
    Comprobar ($falta -eq 1 -and $m1 -ge 1 -and (& $marcadas) -eq $m1 -and $lst.Items.Count -eq 49) ('Desinstalar: lo que marcó "Marcar bloatware" mientras cargaba sigue marcado al terminar ({0} de {1})' -f (& $marcadas), $m1)
    $Script:Relleno = 100; $Script:InstCache = @(Obtener-Instalados); $Script:Filas = 0; $Script:ClicEn = @{ N = 40; Que = { $lst.Items[0].IsSelected = $true; Detalle-Instalado } }
    $Script:EnTandas = $true; Mostrar-Instalados -SinMedir; $Script:EnTandas = $false; & $esperar
    Comprobar ($lst.Items.Count -eq 109 -and (& $marcadas) -eq 1 -and $Script:Ctl.TxtDesDetalle.Text -eq 'el detalle del elegido') 'Desinstalar: al elegir un programa con la lista por la mitad, su detalle queda a la vista'
    $Script:PartidaMarcados = @('prog2', 'chrome'); $Script:Log.Clear(); $Script:Filas = 0; $Script:ClicEn = @{ N = 5; Que = (& $boton 'BtnPartidaIniciar') }
    & $porMenu 'Juegos'; & $esperar
    Comprobar (@($Script:Log | Where-Object { $_ -like 'SIM*prog2, chrome*' }).Count -eq 1) ('Juegos: "Empezar la partida" con la lista por la mitad cierra todo lo que estaba marcado' + $(if (-not @($Script:Log | Where-Object { $_ -like 'SIM*prog2, chrome*' }).Count) { ' -> ' + ($Script:Log -join ' / ') }))
    $Script:MisApps = @(1..60 | ForEach-Object { @{ D = @{ Cat = 'navegadores'; Id = "a$_"; N = "App $_" } } }); $Script:Filas = 0; $Script:ClicEn = @{ N = 20; Que = { $Script:AppsFiltro = 'otra'; Mostrar-MisApps } }
    $Script:EnTandas = $true; Mostrar-MisApps; $Script:EnTandas = $false; & $esperar
    Comprobar ($Script:Ctl.PanelMisApps.Children.Count -eq 1) ('Mis apps: al elegir otra categoría a mitad de la carga no se mezclan las tarjetas de la anterior ({0})' -f $Script:Ctl.PanelMisApps.Children.Count)
    # Servicios: mientras se lee la lista lo dice, y si un botón ya la mostró, la respuesta que llega después no la vuelve a armar
    $Script:Ctl.LstSvc = [System.Windows.Controls.ListBox]::new(); $Script:Ctl.TxtSvcDesc = (& $nuevoTexto); $Script:SvcCargado = $false; $Script:SvcCache = $null; $Script:VecesSvc = 0
    function Cargar-Servicios { $Script:VecesSvc++; $Script:Ctl.LstSvc.Items.Clear(); 1..5 | ForEach-Object { [void]$Script:Ctl.LstSvc.Items.Add("servicio $_") } }
    & $porMenu 'Servicios'; $lee2 = [string]$Script:Ctl.TxtSvcDesc.Text; $falta = $Script:Pedidos.Count; Cargar-Servicios; $Script:Ctl.LstSvc.SelectedIndex = 2; & $esperar
    Comprobar ($falta -eq 1 -and $Script:VecesSvc -eq 1 -and $Script:Ctl.LstSvc.SelectedIndex -eq 2) ('Servicios: la lista que ya mostró un botón no se vuelve a armar cuando llega la respuesta, y lo elegido sigue elegido ({0})' -f $Script:VecesSvc)
    Comprobar ($lee -like '*...' -and $lee2 -like '*...') ('Desinstalar y Servicios dicen que están leyendo la lista mientras está vacía ("{0}", "{1}")' -f $lee, $lee2)
    # Arranque: "Actualizar" con la lista por la mitad. Leer los programas deja que la ventana atienda, y ahí la tanda vieja todavía está en la cola
    . (Traer 'Cargar-PanelInicio'); $Script:Ctl.PanelInicio = [System.Windows.Controls.StackPanel]::new(); $Script:Ctl.TxtArranque = (& $nuevoTexto); $Script:VecesIni = 0
    function Leer-DetalleArranque { }; function Item-ConIcono { }; function Fila-Recuadro { param($X) $X }; function Filtrar-Inicio { }
    function Obtener-ItemsInicio { if (++$Script:VecesIni -gt 1) { Actualizar-UI }; 1..30 | ForEach-Object { @{ Nombre = "P$_"; Comando = 'x.exe'; Origen = 'Registro'; Activo = $true; Pend = $null; Txt = ''; Cb = $null } } }
    function Nuevo-Item { $x = 1..3 | ForEach-Object { [System.Windows.Controls.StackPanel]::new() }; [void]$x[0].Children.Add((& $nuevoTexto)); [void]$x[0].Children.Add($x[1]); [void]$x[1].Children.Add($x[2]); $cb = [System.Windows.Controls.CheckBox]::new(); $cb.Content = $x[0]; @{ Cb = $cb } }
    $Script:Filas = 0; $Script:ClicEn = @{ N = 10; Que = { Cargar-PanelInicio } }; $Script:EnTandas = $true; Cargar-PanelInicio; $Script:EnTandas = $false; & $esperar
    Comprobar ($Script:VecesIni -eq 2 -and $Script:Ctl.PanelInicio.Children.Count -eq 30) ('Arranque: "Actualizar" con la lista por la mitad no repite programas ({0} de 30)' -f $Script:Ctl.PanelInicio.Children.Count)
    $Script:Veces = 0; $dos = { Correr-Tarea 'Medir' { $Script:Veces++; Registrar 'midiendo' } }
    $Script:Sueltas = 0; $Script:EnTandas = $true; Por-Tandas 'algo' @(1..6) -Paso { if ($Script:Ocupado -and $Script:Ctl.Tabs.IsEnabled) { $Script:Sueltas++ }; Start-Sleep -Milliseconds 5 } -Fin { Registrar 'terminó' }; $Script:EnTandas = $false
    [void]$disp.BeginInvoke([System.Windows.Threading.DispatcherPriority]::Input, [Action]{ & $dos }); & $dos; & $esperar
    Comprobar ($Script:Veces -eq 1) ('doble clic en un botón mientras se completaba una lista: la tarea corre una sola vez ({0})' -f $Script:Veces)
    Comprobar ($Script:Sueltas -eq 0) 'mientras una tarea completa la lista anterior no se puede entrar a otra pestaña (quedaba vacía)'
    $sv = [System.Windows.Controls.ScrollViewer]::new(); $sp = [System.Windows.Controls.StackPanel]::new(); $sv.Content = $sp; $Script:Ctl.PanelAjustes = $sp; 1..200 | ForEach-Object { $x = & $nuevoTexto; $x.Height = 40; [void]$sp.Children.Add($x) }
    $medir = { $sv.Measure([System.Windows.Size]::new(600, 500)); $sv.Arrange([System.Windows.Rect]::new(0, 0, 600, 500)); $sv.UpdateLayout() }
    Mostrar-DeAPoco 'verajustes' $sp; & $medir; Ir-Arriba $sp.Children[150]; & $medir; $o1 = $sv.VerticalOffset; & $esperar; & $medir
    Comprobar ($o1 -eq (150 * 40 - 14) -and $sv.VerticalOffset -eq $o1) ('Ajustes: "Ir a" llega a la categoría al primer clic aunque falten tarjetas ({0})' -f $o1)
    # Las tarjetas de Ajustes se miden antes de mostrarlas: el ancho calculado tiene que ser el que van a tener
    . (Traer 'Ancho-TarjetaAjuste'); $g = [System.Windows.Controls.Grid]::new(); $g.Margin = [System.Windows.Thickness]::new(16); $g.MaxWidth = 1500; $gi = [System.Windows.Controls.Grid]::new(); [void]$g.Children.Add($gi)
    foreach ($x in 210, 0) { $cd = [System.Windows.Controls.ColumnDefinition]::new(); if ($x) { $cd.Width = [System.Windows.GridLength]::new($x) }; $gi.ColumnDefinitions.Add($cd) }
    $sv = [System.Windows.Controls.ScrollViewer]::new(); $sv.VerticalScrollBarVisibility = 'Hidden'; $sv.Margin = [System.Windows.Thickness]::new(8, 0, 0, 0); [System.Windows.Controls.Grid]::SetColumn($sv, 1); [void]$gi.Children.Add($sv)
    $caja = [System.Windows.Controls.StackPanel]::new(); $sv.Content = $caja; $sp = [System.Windows.Controls.StackPanel]::new(); [void]$caja.Children.Add($sp); $Script:Ctl.PanelAjustes = $sp; $Script:Ctl.TabAjustes = [pscustomobject]@{ Content = $g }
    $mal = @(foreach ($an in 900, 1300, 2500) { $x = [System.Windows.Size]::new($an, 600); $g.Measure($x); $g.Arrange([System.Windows.Rect]::new(0, 0, $an, 600)); $y = Ancho-TarjetaAjuste $x; if ([math]::Abs($y - $sp.ActualWidth) -gt 0.5) { '{0}: {1} y son {2}' -f $an, $y, $sp.ActualWidth } })
    Comprobar ($mal.Count -eq 0) ('Ajustes: las tarjetas se miden con el ancho que después tienen' + $(if ($mal.Count) { ' -> ' + ($mal -join ' / ') }))
    Comprobar ((& $boton 'BtnGuiaCopiar').ToString() -match 'Asegurar-Guia[\s\S]*SetText') 'Mi guía: "Copiar" primero termina de armar la guía (si no, copiaba la mitad)'
    Comprobar ((Con 'ERROR') -eq 0) ('y nada de eso dejó errores en el registro{0}' -f $(if (Con 'ERROR') { ' -> ' + (@($Script:Log | Where-Object { $_ -like 'ERROR*' }) -join ' / ') }))

    # ---- "Restaurarlas ahora", en el aviso de optimizaciones que se perdieron: es una tarea que nace de otra
    . (Traer 'PostShow-Estado', 'PostShow-Revisado', 'Detalle-Perdidas', 'Restaurar-Perdidas', 'Marcar-Perdidas', 'Ejecutar-Ajustes', 'Asegurar-Punto', 'Cambiar-Modo')
    foreach ($n in 'Evaluar-Estados', 'Revisar-Retirados', 'Mostrar-Ultima', 'Medir-DespuesAutomatico', 'Revisar-InicioNuevo', 'Marca-Tiempo', 'Marca-Detalle', 'Actualizar-Contador', 'Avisar-AvanzadosSinMarcar', 'Actualizar-Banner', 'Guardar-Config', 'Registrar-Antes', 'Guardar-AntesDespues', 'Refrescar-EnVivo', 'Guardar-Ultima', 'Reiniciar-Explorador', 'Mostrar-AntesDespues', 'Mostrar-ResultadoOptimizacion', 'Registros-DeModulo', 'Deshacer-Ajuste') { Set-Item -Path ('function:' + $n) -Value {} }
    function Faltan-PreviosEstado { $false }; function Respaldo-Anda { $true }; function Modulos-ConCambios { @{} }; function Medir-EstadoPc { @{} }; function Nuevo-PuntoRestauracion { $true }
    function Ofrecer-Reinicio { param($M) [void]$Script:Vistos.Add([string]$M) }; function Aviso { param($M) [void]$Script:Vistos.Add([string]$M) }; function Confirmar { param($M) $true }
    function Resumen-Aplicar { param($S) @{ Total = @($S).Count; Ya = 0; Corto = 'x'; Texto = 'x'; Detalle = 'x'; Revisar = $false; Riesgo = $false } }
    # Contesta siempre el segundo botón si hay tres ("Restaurarlas ahora", "Aplicar sin punto") y el primero si hay dos ("Aplicar")
    function Dialogo { param($Mensaje, $Titulo, $Icono, $Botones, $Cancelar, $Detalle) [void]$Script:Vistos.Add([string]$Mensaje); if (@($Botones).Count -eq 3) { return 1 }; return 0 }
    function Aplicar-Modo { param($M) $Script:Modo = $M }
    function Revision-Perdidas { param([switch]$Globo) $Script:Perdidas = @($Script:Ajustes[0], $Script:Ajustes[1]) }
    function Aplicar-Ajuste { param($A) [void]$Script:Hechos.Add([string]$A.Id) }
    Empezar
    $Script:Ajustes = @('uno', 'dos', 'tres' | ForEach-Object { @{ Id = $_; Nombre = $_; Avanzado = $false } }); $VerPerdidas = $true; $JuntoAlReloj = $false
    $mal = @(foreach ($modo in 'avanzado', 'simple') {
        $Script:Hechos.Clear(); $Script:Vistos = [System.Collections.ArrayList]::new(); $Script:Modo = $modo; $Script:Simulacion = $false; $Script:Ocupado = $false; $Script:SoloMira = $false; $Script:PuntoPreguntar = $true; $Script:PuntoCreado = $false; $Script:PuntoOmitido = $false; $Script:TmpPunto = $null
        $Script:Excluyentes = @(); $Script:AntesDespues = @{ Antes = @{ }; Despues = $null }; $Script:Ultima = $null; $Script:ResumenEstado = $null; $Script:AjustesConError = @(); $Script:MostrarResultado = $false; $Script:FaltanAj = $null; $Script:Perdidas = @()
        $Script:CbAjustes = @{}; foreach ($a in $Script:Ajustes) { $Script:CbAjustes[$a.Id] = [pscustomobject]@{ IsChecked = $false } }
        $Script:Ctl.Tabs = [pscustomobject]@{ IsEnabled = $true; SelectedItem = '' }; $Script:Ctl.TabAjustes = 'ajustes'; $Script:Ctl.ChkSim = [pscustomobject]@{ IsEnabled = $true; IsChecked = $false }
        PostShow-Estado; PostShow-Revisado
        if (($Script:Hechos -join ',') -ne 'uno,dos') { '{0}: se aplicaron {1} ({2})' -f $modo, $Script:Hechos.Count, ($Script:Vistos -join ' | ') }
    })
    Comprobar ($mal.Count -eq 0) ('"Restaurarlas ahora" vuelve a aplicar las que se perdieron, en modo simple y avanzado' + $(if ($mal.Count) { ' -> ' + ($mal -join ' / ') }))
    # Con otra tarea en curso no puede empezar (ni decir que terminó): lo dice. Y el modo no cambia a mitad de una que aplica cosas.
    $Script:Ocupado = $true; $Script:Hechos.Clear(); $Script:Vistos.Clear(); $Script:CbAjustes['uno'].IsChecked = $true; $Script:Modo = 'simple'; $Script:SoloMira = $false
    Ejecutar-Ajustes $false -Directo; Cambiar-Modo; $a = $Script:Modo; $Script:SoloMira = $true; Cambiar-Modo; $Script:Ocupado = $false; $Script:SoloMira = $false
    Comprobar ($Script:Hechos.Count -eq 0 -and $Script:Vistos.Count -eq 1 -and $a -eq 'simple' -and $Script:Modo -eq 'avanzado') 'con otra tarea en curso no aplica nada ni dice "Listo", y el modo solo se puede cambiar si esa tarea nada más mira'

    # ---- Servicios que tardan en detenerse más que la espera (30 s; acá 1): nunca quedan apagados
    function Actualizar-UI { }
    $Script:Srv = @{}; $rlSrv = [Diagnostics.Stopwatch]::StartNew()
    function Estado-Srv([string]$N) { $x = $Script:Srv[$N]; if ($x.E -eq 'StopPending' -and $rlSrv.ElapsedMilliseconds -ge $x.Fin) { $x.E = 'Stopped' }; return $x.E }
    function Get-Service {
        param([string]$Name, $ErrorAction)
        if (-not $Script:Srv[$Name]) { return $null }
        $o = [pscustomobject]@{ Name = $Name; Status = (Estado-Srv $Name); StartType = 'Automatic'; DependentServices = @(foreach ($d in @($Script:Srv[$Name].Dep | Where-Object { $_ })) { [pscustomobject]@{ Name = $d; Status = (Estado-Srv $d) } }) }
        $o | Add-Member -MemberType ScriptMethod -Name Start -Value {
            $x = $Script:Srv[$this.Name]; if ((Estado-Srv $this.Name) -ne 'Stopped') { throw 'todavía se está deteniendo' }; if ($x.Falla) { throw 'no arranca' }
            # Como Windows: arranca antes el que necesita, y si ese se está deteniendo, no puede
            if ($x.Usa) { $u = Estado-Srv $x.Usa; if ($u -eq 'StopPending') { throw 'el servicio del que depende no se pudo iniciar' }; if ($u -eq 'Stopped') { $Script:Srv[$x.Usa].E = 'Running' } }
            $x.E = 'Running'
        }; return $o
    }
    function Stop-Service { param($Name, [switch]$Force, [switch]$NoWait, $ErrorAction) foreach ($n in @($Name) + @($Script:Srv[$Name].Dep | Where-Object { $_ })) { $x = $Script:Srv[$n]; $x.E = 'StopPending'; $x.Fin = $rlSrv.ElapsedMilliseconds + $x.Tarda } }
    foreach ($n in 'Esperar-Servicio', 'Detener-Servicio', 'Arrancar-Servicio', 'Asegurar-Servicio', 'Reiniciar-Servicio', 'Vaciar-ColaImpresion') { . ([scriptblock]::Create($Script:Defs[$n].Replace('$Seg = 30', '$Seg = 1').Replace("'Stopped' 60", "'Stopped' 3"))) }
    function Get-ChildItem { }; function Remove-Item { throw 'no tenía que borrar nada' }
    $Script:SvcParados = [System.Collections.ArrayList]::new(); $Script:Simulacion = $false; $Script:Log.Clear()
    $Script:Srv = @{ Spooler = @{ E = 'Running'; Tarda = 1500 }; Sonido = @{ E = 'Running'; Tarda = 1500; Dep = 'Depende' }; Depende = @{ E = 'Running'; Tarda = 100 } }
    Vaciar-ColaImpresion; $e1 = Con 'ERROR'; $err = ''; try { Reiniciar-Servicio 'Sonido' } catch { $err = $_.Exception.Message }
    $q = (@('Spooler', 'Sonido', 'Depende' | ForEach-Object { Estado-Srv $_ }) -join ','); $a1 = Con 'AVISO'
    $Script:Srv = @{ Spooler = @{ E = 'Running'; Tarda = 60000 } }; $Script:Log.Clear(); Vaciar-ColaImpresion; $a2 = Con 'AVISO'
    Microsoft.PowerShell.Management\Remove-Item function:Get-ChildItem, function:Remove-Item
    Comprobar ($e1 -eq 1 -and $err -and $q -eq 'Running,Running,Running' -and $a1 -eq 0) ('impresión, búsqueda o sonido que tardan en detenerse: la herramienta dice que no pudo y el servicio vuelve a quedar andando, con los que dependen de él ({0})' -f $q)
    Comprobar ($a2 -eq 1) 'y si ni así vuelve, dice cuál quedó detenido y qué hacer'
    # Arreglar el sonido: si uno no arranca, los demás no quedan detenidos, y no dice que terminó
    . (Traer 'Reparar-Sonido', 'Reiniciar-WindowsUpdate'); $v = @(foreach ($falla in 'midisrv', 'Audiosrv', 'Audiosrv ya detenido', '') {
        $Script:Srv = @{ AudioEndpointBuilder = @{ E = 'Running'; Tarda = 20; Dep = @('midisrv', 'Audiosrv') }; midisrv = @{ E = 'Running'; Tarda = 10; Usa = 'AudioEndpointBuilder' }; Audiosrv = @{ E = 'Running'; Tarda = 10; Usa = 'AudioEndpointBuilder' } }
        if ($falla) { $n, $det = $falla -split ' ', 2; $Script:Srv[$n].Falla = $true; if ($det) { $Script:Srv[$n].E = 'Stopped' } }; $Script:Log.Clear(); Reparar-Sonido; '{0}{1}{2}' -f [int]((Estado-Srv 'Audiosrv') -eq 'Running'), (Con 'ERROR'), (Con 'OK') }) -join ' '
    Comprobar ($v -eq '110 010 010 101') ('arreglar el sonido: si un servicio no vuelve, los demás igual vuelven, y no dice que terminó ({0})' -f $v)
    # Windows Update, con las carpetas de Windows tapadas: solo mira los servicios
    function Test-Path { return $false }; function Rename-Item { throw 'no tenía que cambiar nada' }; $gw = $env:windir; $env:windir = Join-Path $carp 'no hay'
    try { $v = @(foreach ($falla in 'cryptsvc', 'bits') {
        $Script:Srv = @{ wuauserv = @{ E = 'Stopped' }; bits = @{ E = 'Stopped' }; cryptsvc = @{ E = 'Running'; Tarda = 10 }; msiserver = @{ E = 'Stopped' } }
        $Script:Srv[$falla].Falla = $true; $Script:Log.Clear(); Reiniciar-WindowsUpdate; '{0}{1}' -f (Con 'AVISO'), (Con 'OK') }) -join ' ' } finally { $env:windir = $gw; Microsoft.PowerShell.Management\Remove-Item function:Test-Path, function:Rename-Item }
    Comprobar ($v -eq '10 01') ('reiniciar Windows Update: si el que estaba andando no vuelve, lo nombra en vez de decir que terminó ({0})' -f $v)
    # Limpiar cachés y reconstruir el índice: el servicio que no vuelve se nombra, y el que volvió no queda anotado (al salir se lo iniciaría otra vez)
    $t = $Script:Defs['Limpiar-Caches'].Replace('Clear-RecycleBin -Force -ErrorAction Stop', '[void]0'); if ($t -match 'Clear-RecycleBin') { throw 'el vaciado de la papelera cambió' }
    . ([scriptblock]::Create($t)); . (Traer 'Reconstruir-Indice'); function Rutas-LocalAppData { $carp }; function Get-Process { }; function Test-Path { $false }; function Remove-Item { throw 'no tenía que borrar nada' }
    $v = @(foreach ($falla in $true, $false) {
        $Script:SvcParados.Clear(); $Script:Log.Clear(); $Script:Srv = @{ wuauserv = @{ E = 'Running'; Tarda = 10 }; bits = @{ E = 'Running'; Tarda = 10; Falla = $falla }; WSearch = @{ E = 'Running'; Tarda = 10; Falla = $falla } }
        Limpiar-Caches; $a = Con 'AVISO'; $Script:Log.Clear(); Reconstruir-Indice; '{0}{1}{2}' -f $a, (Con 'AVISO'), $Script:SvcParados.Count })
    [void]$Script:SvcParados.Add('WSearch'); [void](Arrancar-Servicio 'WSearch'); $v = (@($v) + $Script:SvcParados.Count) -join ' '
    Microsoft.PowerShell.Management\Remove-Item function:Rutas-LocalAppData, function:Get-Process, function:Test-Path, function:Remove-Item
    Comprobar ($v -eq '112 000 0') ('limpiar cachés y reconstruir el índice: el servicio que no vuelve se nombra, y el que volvió no se inicia otra vez al salir ({0})' -f $v)
    # "Cerrar igual" a mitad de esa espera: el servicio se vuelve a iniciar antes de salir
    $m = $ast.Find({ param($x) $x -is [System.Management.Automation.Language.InvokeMemberExpressionAst] -and [string]$x.Member -eq 'Add_Closing' -and $x.Extent.Text.Contains('[Environment]::Exit(0)') }, $true)
    $si = $m.Find({ param($x) $x -is [System.Management.Automation.Language.IfStatementAst] -and $x.Clauses[0].Item1.Extent.Text -eq '$Script:Ocupado' }, $true)
    $cerrar = [scriptblock]::Create($si.Extent.Text.Replace('[Environment]::Exit(0)', "throw 'SALIDA'"))
    foreach ($n in 'Vaciar-Respaldo', 'Guardar-Config', 'Terminar-Sesion', 'Volver-HzBateria', 'Soltar-VentanasFijas') { Set-Item -Path ('function:' + $n) -Value {} }
    function Dialogo { return 1 }
    $Script:Ventana = [pscustomobject]@{ Vista = $true } | Add-Member -MemberType ScriptMethod -Name Hide -Value { $this.Vista = $false } -PassThru; $Script:Bandeja = $null; $Script:Sesion = $null
    # Cierra apenas la app espera por primera vez
    function Actualizar-UI { if ($Script:Cierra) { $Script:Cierra = $false; $Script:EnEspera = Estado-Srv 'Sonido'; . $cerrar } }
    $mal = @(foreach ($como in 'detener', 'reiniciar') {
        $Script:SvcParados.Clear(); $Script:Srv = @{ Sonido = @{ E = 'Running'; Tarda = 1500; Dep = 'Depende' }; Depende = @{ E = 'Running'; Tarda = 100; Usa = 'Sonido' } }; if ($como -eq 'detener') { $Script:Srv['Sonido'].Dep = $null }
        $Script:Ventana.Vista = $true; $Script:Ocupado = $true; $Script:Cierra = $true; $e = [pscustomobject]@{ Cancel = $false }; $err = ''
        try { if ($como -eq 'detener') { [void](Detener-Servicio 'Sonido') } else { Reiniciar-Servicio 'Sonido' } } catch { $err = $_.Exception.Message }; $Script:Ocupado = $false; $Script:Saliendo = $false
        $q = @('Sonido', 'Depende' | ForEach-Object { Estado-Srv $_ }) -join ','; if ($Script:EnEspera -ne 'StopPending' -or $err -ne 'SALIDA' -or $q -ne 'Running,Running' -or $Script:Ventana.Vista) { '{0}: {1} {2}' -f $como, $q, $err }
    })
    Comprobar ($mal.Count -eq 0) ('"Cerrar igual" a mitad de esa espera: la ventana se va y el servicio queda andando, con los que dependen de él' + $(if ($mal.Count) { ' -> ' + ($mal -join ' / ') }))
    function Actualizar-UI { }

    # ---- Un perfil que te pasaron nombra sus ajustes avanzados pero no los marca: ni al importarlo, ni al tocarlo otro día, ni desde un pendrive
    . (Traer 'Guardar-PerfilesPropios', 'Cargar-PerfilesPropios', 'Dibujar-PerfilesPropios', 'Aplicar-PerfilPropio', 'Revisar-AutoPerfilTecnico', 'Guardar-Instantanea', 'Revision-Perdidas', '$Script:VersionRevision')
    . ([scriptblock]::Create($Script:Defs['Importar-Perfil'].Replace('New-Object Microsoft.Win32.OpenFileDialog', '$Script:Dlg')))
    foreach ($n in 'Asegurar-Instalar', 'Resaltar-Perfiles', 'Poner-IconoBoton', 'Poner-EstadoMiPc') { Set-Item -Path ('function:' + $n) -Value {} }
    function Carpeta-App { return $carp }
    foreach ($x in 'perfil de otro.json', 'autoperfil.json') { [IO.File]::WriteAllText((Join-Path $carp $x), '{"Nombre":"De un amigo","Ajustes":["uno","avz"],"Programas":[]}') }
    $Script:Dlg = [pscustomobject]@{ FileName = (Join-Path $carp 'perfil de otro.json'); Filter = '' } | Add-Member -MemberType ScriptMethod -Name ShowDialog -Value { $true } -PassThru
    $Script:Ajustes = @(@{ Id = 'uno'; Nombre = 'Uno'; Avanzado = $false }, @{ Id = 'avz'; Nombre = 'Avanzado'; Avanzado = $true }); $Script:Programas = @(); $Script:CbApps = @{}; $Script:Modo = 'avanzado'
    $Script:Ctl = @{ PanelMisPerfiles = [System.Windows.Controls.StackPanel]::new(); PanelMiPc = [System.Windows.Controls.StackPanel]::new(); Tabs = @{ Items = @() } }
    $nada = { $Script:CbAjustes = @{ uno = [pscustomobject]@{ IsChecked = $false }; avz = [pscustomobject]@{ IsChecked = $false } } }; $ver = { '{0}/{1}' -f [int]$Script:CbAjustes['uno'].IsChecked, [int]$Script:CbAjustes['avz'].IsChecked }
    $clic = { param($B) $B.RaiseEvent([System.Windows.RoutedEventArgs]::new([System.Windows.Controls.Primitives.ButtonBase]::ClickEvent)) }
    $v = @(& $nada; Cargar-PerfilesPropios; Importar-Perfil; & $ver
        & $nada; Cargar-PerfilesPropios; & $clic $Script:Ctl.PanelMisPerfiles.Children[0]; & $ver
        & $nada; Revisar-AutoPerfilTecnico; & $clic $Script:Ctl.PanelMiPc.Children[0].Child.Children[0]; & $ver
        & $nada; $Script:PerfilesPropios = @(@{ Nombre = 'Mío'; Fecha = ''; Ajustes = @('uno', 'avz'); Programas = @() }); Guardar-PerfilesPropios; Cargar-PerfilesPropios; & $clic $Script:Ctl.PanelMisPerfiles.Children[0]; & $ver)
    Comprobar (($v -join ' ') -eq '1/0 1/0 1/0 1/1') ('perfil importado, el mismo otro día, uno que vino en el pendrive y uno propio: los avanzados solo se marcan en el propio ({0})' -f ($v -join ' '))

    # ---- Lo que estaba en efecto la última vez no se pisa antes de que la revisión del arranque lo compare
    function Evaluar-Estados { $Script:EstadoAj = @{ uno = 'no'; avz = 'si' }; Guardar-Instantanea }
    $ant = Join-Path $carp 'estado-anterior.json'; [IO.File]::WriteAllText($ant, ('{{"_revision":"{0}","uno":"si","avz":"si"}}' -f $Script:VersionRevision)); [IO.File]::Delete((Join-Path $carp 'modo-partida-estado.json'))
    $Script:YaComparado = $false; $Script:NoInstantanea = $false; $Script:Perdidas = @(); Evaluar-Estados; Revision-Perdidas; $v = @($Script:Perdidas | ForEach-Object { $_.Id }) -join ','
    Comprobar ($v -eq 'uno' -and [string](Leer-Json $ant).uno -eq 'no') 'tocar "Revisar estado" apenas abre la app no hace olvidar qué optimizaciones se habían perdido'

    . (Traer 'Evaluar-Ajuste'); $Script:LecturasEstado = $null; $Script:Build = 26100
    $v = [string](Evaluar-Ajuste @{ Id = 'x'; Acciones = @(@{ T = 'Reg'; Ruta = 'HKLM\SOFTWARE\Prueba\NoEsta'; Nombre = 'Valor'; Valor = 1; Tipo = 'DWord'; MinBuild = 0 }) } @{ }).Faltan[0]
    Comprobar (@('Valor no existe y debería ser "1"', 'Valor does not exist and should be "1"') -ccontains $v) ('el detalle de lo que falta se entiende también cuando el valor no está ({0})' -f $v)

    # Lo que la persona deshace apenas abre la app no es algo que "cambió Windows"; y si tocó el aviso mientras abría, la revisión del arranque no le vacía la lista
    . (Traer 'Comparar-Antes', 'Ajuste-PorId', 'Registros-DeModulo', 'Deshacer-Modulo', 'PostShow-Estado'); foreach ($n in 'Tabs', 'BtnPunto', 'ChkSim', 'Progreso') { $Script:Ctl[$n] = @{ IsEnabled = $true } }
    function Evaluar-Estados { $Script:EstadoAj = @{ uno = $(if ((Leer 'HKLM\SOFTWARE\Prueba' 'V') -eq 0) { 'si' } else { 'no' }); avz = 'si' }; $Script:MiraEnMedio = $Script:SoloMira; Guardar-Instantanea }
    function Refrescar-Estados { if (-not $Script:Ocupado) { $Script:MiraAlFinal = $Script:SoloMira } }
    $v = @(foreach ($caso in 'deshacer', 'tocar el aviso') {
        Empezar; Poner 'HKLM\SOFTWARE\Prueba' 'V' 1 'DWord'; Aplicar-Reg -Modulo 'uno' -Ruta 'HKLM\SOFTWARE\Prueba' -Nombre 'V' -Valor 0; [IO.File]::WriteAllText($ant, ('{{"_revision":"{0}","uno":"si","avz":"si"}}' -f $Script:VersionRevision))
        $Script:YaComparado = $false; $Script:Perdidas = @(); $Script:Ocupado = $false
        if ($caso -eq 'deshacer') { Deshacer-Modulo 'uno' 'Uno'; Evaluar-Estados } else { Poner 'HKLM\SOFTWARE\Prueba' 'V' 1 'DWord'; Revision-Perdidas }
        PostShow-Estado; '{0}{1}' -f @($Script:Perdidas).Count, $Script:EstadoAj['uno'] }) -join ','
    Comprobar ($v -eq '0no,1no') ('lo que deshacés apenas abre la app no figura como algo que cambió Windows, y la lista del aviso no se vacía mientras la mirás ({0})' -f $v)
    Comprobar ($Script:MiraEnMedio -eq $true -and $Script:MiraAlFinal -eq $false) 'el modo se puede cambiar durante la revisión del arranque, y no en la tarea que empieza justo al terminar'

    # ---- Reproductor: la tapa que no llegó a tiempo se pide una vez más, y no en cada vuelta
    . (Traer 'Tick-Reproductor', 'Poner-Glifo', 'Letra-Glifo', '$Script:GlifosDeFuente'); function Nombre-AppMedios { 'Música' }; function Tapa-Medios { if (++$Script:Tapas -ge $Script:TapaDesde) { 'la tapa' } }
    function Sesion-Medios { [pscustomobject]@{ SourceAppUserModelId = 'app' } | Add-Member -MemberType ScriptMethod -Name GetPlaybackInfo -Value { @{ PlaybackStatus = 'Playing'; Controls = @{ IsNextEnabled = $true; IsPreviousEnabled = $true } } } -PassThru }
    $v = @(foreach ($desde in 1, 2, 99) {
        $Script:TapaDesde = $desde; $Script:Tapas = 0; $Script:Repro = @{ Clave = ''; SinTapa = ''; Pide = $null; PideDe = 'app' }; foreach ($n in 'Titulo', 'Artista', 'App', 'Img', 'Play', 'Sig', 'Ant') { $Script:Repro[$n] = [pscustomobject]@{ Text = ''; TextWrapping = $null; Source = $null; Content = [pscustomobject]@{ Text = '' }; IsEnabled = $false } }
        1..5 | ForEach-Object { $Script:Repro.Pide = [pscustomobject]@{ Result = @{ Title = 'Tema'; Artist = 'Banda'; Thumbnail = 'x' } } | Add-Member -MemberType ScriptMethod -Name Wait -Value { $true } -PassThru; Tick-Reproductor }
        '{0}{1}' -f [int][bool]$Script:Repro.Img.Source, $Script:Tapas }) -join ' '
    Comprobar ($v -eq '11 12 02') ('reproductor: la tapa que tardó aparece igual, y la que nunca llega se pide solo dos veces ({0})' -f $v)

    # ---- Partida y Hz a batería: la pantalla, el cargador y los planes son inventados
    Remove-Item function:Terminar-Sesion, function:Volver-HzBateria, function:Iniciar-Sesion
    foreach ($n in 'Guardar-Sesion', 'Leer-Sesion', 'Iniciar-Sesion', 'Terminar-Sesion', 'Recuperar-Sesion', 'Leer-HzBateria', 'Guardar-HzBateria', 'Volver-HzBateria', 'Tick-AutoHz') {
        $t = $Script:Defs[$n]; if ($n -eq 'Tick-AutoHz') { $t0 = $t; $t = $t.Replace('([System.Windows.Forms.SystemInformation]::PowerStatus.PowerLineStatus -eq [System.Windows.Forms.PowerLineStatus]::Offline)', '$Script:SinCargador'); if ($t -ceq $t0) { throw 'la lectura del cargador cambió' } }
        . ([scriptblock]::Create($t.Replace('[Nativo.', '[RtNoDebe.')))   # y si llegara a usar algo nativo, falla
    }
    foreach ($n in 'Escuchar-Cierre', 'Estado-ModoPresentacion', 'Actualizar-UiSesion', 'Avisar-App', 'Descartar-YaParalelo', 'Energia-PorModo') { Set-Item -Path ('function:' + $n) -Value {} }
    function Leer-Pantallas { [pscustomobject]@{ Disp = 'P1'; Nom = 'Pantalla'; Hz = $Script:Pan.Hz; Lista = @(60, 120, 144) } }
    function Cambiar-HzPantalla { param($Disp, $Hz, $Nombre, [switch]$PorUnRato) $Script:Pan.Hz = $Hz; if (-not $PorUnRato) { $Script:Pan.Guardado = $Hz }; return $true }
    $alto = '8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c'; $eq = $Script:GuidEquilibrado
    function Plan-Gaming { @{ G = $alto; N = 'Alto rendimiento' } }; function Plan-EsAlto { param($G) $G -eq $alto }
    $Script:RutaSesion = Join-Path $carp 'modo-partida-estado.json'; $Script:RutaHzBateria = Join-Path $carp 'hz-bateria.json'; $Script:SesOpc = @{ Plan = $true; Hz = $true; Notif = $false; Mem = $false; Fondo = $false; Timer = $false }; $Script:Ctl = @{ ChkAutoPlan = @{ IsChecked = $true } }
    function De-Cero([int]$Hz) { Empezar; foreach ($x in $Script:RutaSesion, $Script:RutaHzBateria) { [IO.File]::Delete($x) }; $Script:Planes = @{ $eq = 1; $alto = 1 }; $Script:PlanAct = $eq; $Script:FallaPwr = @(); $Script:Pan = @{ Hz = $Hz; Guardado = $Hz }; $Script:Sesion = $null; $Script:HzAntesBateria = $null; $Script:AutoHzBateria = $true; $Script:SinCargador = $false; $Script:Saliendo = $false }
    $cable = { param([bool]$Puesto) $Script:SinCargador = -not $Puesto; Tick-AutoHz; $Script:Pan.Hz }
    $limpio = { $Script:PlanAct -eq $eq -and -not [IO.File]::Exists($Script:RutaSesion) -and -not [IO.File]::Exists($Script:RutaHzBateria) }
    De-Cero 144; $h = @((& $cable $false)); [void](Iniciar-Sesion 'auto'); $p = $Script:PlanAct; $h += (& $cable $true), (& $cable $false); [void](Terminar-Sesion); $h += $Script:Pan.Hz; $h += (& $cable $true)
    Comprobar (($h -join ',') -eq '60,144,60,60,144' -and $p -eq $alto -and (& $limpio)) ('notebook con el modo juego automático: al desenchufar baja a 60 Hz y al enchufar vuelve, también en plena partida ({0})' -f ($h -join ', '))
    De-Cero 144; [void](& $cable $false); [void](Iniciar-Sesion 'manual'); $h1 = $Script:Pan.Hz; $Script:AutoHzBateria = $false; Volver-HzBateria; [void](Terminar-Sesion)
    Comprobar ($h1 -eq 144 -and $Script:Pan.Hz -eq 144 -and (& $limpio)) ('si durante la partida se apaga esa opción, al terminar la pantalla queda como estaba siempre ({0} Hz)' -f $Script:Pan.Hz)
    De-Cero 144; [void](& $cable $false); [void](Iniciar-Sesion 'auto'); $Script:Pan.Hz = $Script:Pan.Guardado; [void](Terminar-Sesion)
    Comprobar ($Script:Pan.Hz -eq 60) 'un juego en pantalla completa repone la frecuencia de siempre al cerrarse: a batería vuelve a 60 Hz'
    # Un corte de luz en plena partida, y al volver se empieza otra antes de que la app revise lo que quedó a medias
    De-Cero 60; [void](Iniciar-Sesion 'manual'); $p = $Script:PlanAct; $Script:Sesion = $null; [void](Iniciar-Sesion 'manual'); [void](Terminar-Sesion)
    Comprobar ($p -eq $alto -and $Script:Pan.Hz -eq 60 -and (& $limpio)) ('partida que cortó la luz y otra empezada enseguida: vuelven el plan y los {0} Hz de antes de la primera' -f $Script:Pan.Hz)
}

# ------------------------------------------------------------------------------------------------ modo simulación y barrera
Parte 15 'Modo simulación: no se toca nada de Windows, y la barrera de las copias de prueba' {
    # ---- Lo que ya estaba puesto por la app: destildarlo en simulación solo lo anota. Una carpeta de tareas que no existe y alias
    # constantes (ningún módulo los puede pisar): pase lo que pase acá, las tareas de verdad quedan fuera de alcance
    $Script:CarpetaTareas = '\ChauriTunePrueba\'; $Script:TareaVigiaMem = 'a'; $Script:TareaBateria = 'b'; $Script:TareaMemoria = 'c'
    foreach ($n in 'Register-ScheduledTask', 'Set-ScheduledTask', 'Unregister-ScheduledTask', 'Start-ScheduledTask', 'Stop-ScheduledTask', 'shutdown.exe', 'Restart-Computer', 'Start-Process') {
        Set-Item -Path ('function:Falso-' + $n) -Value ([scriptblock]::Create("Hecho '$n'; `$global:LASTEXITCODE = 0")); Set-Alias -Name $n -Value ('Falso-' + $n) -Option Constant -Scope Local
    }
    foreach ($n in 'Guardar-Config', 'Iniciar-MemAuto', 'Iniciar-AvisoBateria', 'Actualizar-BotonMemoria', 'Quitar-AccesoMemoria', 'Crear-AccesoMemoria', 'Aviso') { Set-Item -Path ('function:' + $n) -Value ([scriptblock]::Create("Hecho '$n'")) }
    function Confirmar { return $true }; function Dialogo { return 1 }; function Hay-AccesoMemoria { return $false }; function Tarea-Existe { return $true }; function Ruta-AccesoMemoria { return (Join-Path $carp 'no-existe.lnk') }
    . (Traer 'Desactivar-MemTarea', 'Desactivar-BatTarea', 'Elegir-AccesoMemoria', 'Revisar-AccesoMemoria', 'Reiniciar-Firmware', 'Texto-Activado')
    $deCero = { param($Sim) $Script:Simulacion = $Sim; $Script:Hechos = [System.Collections.ArrayList]::new(); $Script:Log.Clear(); $Script:MemTarea = $true; $Script:MemAuto = $true; $Script:BatTarea = $true; $Script:BatAviso = $true; $Script:AccesoMemoria = $true
        $Script:Ctl = @{}; foreach ($n in 'ChkMemAuto', 'ChkMemTarea', 'ChkBatAviso', 'ChkBatTarea') { $Script:Ctl[$n] = [pscustomobject]@{ IsChecked = $false } } }
    foreach ($q in @('Desactivar-MemTarea', 'MemTarea', 'ChkMemAuto', 'ChkMemTarea'), @('Desactivar-BatTarea', 'BatTarea', 'ChkBatAviso', 'ChkBatTarea')) {
        . $deCero $true; & $q[0]
        Comprobar ($Script:Hechos.Count -eq 0 -and (Get-Variable -Name $q[1] -Scope Script -ValueOnly) -eq $true -and $Script:Ctl[$q[2]].IsChecked -and $Script:Ctl[$q[3]].IsChecked -and (Con 'SIM') -eq 1) ('{0} en simulación: la tarea sigue, las casillas vuelven y queda anotado ({1})' -f $q[0], ($Script:Hechos -join ', '))
        . $deCero $false; & $q[0]
        Comprobar ($Script:Hechos -contains 'Stop-ScheduledTask' -and $Script:Hechos -contains 'Unregister-ScheduledTask') ('  y fuera de la simulación sí la quita ({0})' -f ($Script:Hechos -join ', '))
    }
    foreach ($q in 'Elegir-AccesoMemoria', 'Revisar-AccesoMemoria', 'Reiniciar-Firmware') {
        . $deCero $true; & $q; $enSim = @($Script:Hechos); . $deCero $false; & $q
        Comprobar ($enSim.Count -eq 0 -and $Script:Hechos.Count -gt 0) ('{0} en simulación no hace nada; fuera de ella: {1}' -f $q, ($Script:Hechos -join ', '))
    }
    . (Traer 'Deshacer-Ultima'); $Script:Ultima = $null
    function Cargar-Ultima { $Script:Ultima = [pscustomobject]@{ Ids = @('uno', 'dos'); Fecha = (Get-Date) } }; function Ajuste-PorId { return $null }; function Deshacer-Modulo { Hecho 'Deshacer-Modulo' }; function Modulos-ConCambios { return @{ uno = 1 } }; function Avisar-SinDeshacer { }
    $Script:RutaUltima = Join-Path $carp 'ultima.json'; . $deCero $true; $Script:Ctl.Clear(); Deshacer-Ultima; $enSim = @($Script:Hechos); . $deCero $false; $Script:Ctl.Clear(); Deshacer-Ultima
    Comprobar ($enSim.Count -eq 0 -and $Script:Hechos.Count -eq 2) ('"Deshacer la última" en simulación no deshace nada; fuera de ella, los {0} ajustes' -f $Script:Hechos.Count)
    Comprobar ((Texto-Activado $null) -eq (Texto-Activado $false) -and (Texto-Activado $true) -ne (Texto-Activado $null)) 'el panel rápido se arma aunque una opción todavía no tenga valor'

    # ---- Todo el código: qué se alcanza con la simulación puesta, siguiendo las llamadas desde el arranque y desde cada botón
    $Nd = 'System.Management.Automation.Language.'; $Nd = @{ Cmd = [type]($Nd + 'CommandAst'); Fn = [type]($Nd + 'FunctionDefinitionAst'); Si = [type]($Nd + 'IfStatementAst'); Bl = [type]($Nd + 'StatementBlockAst'); Nb = [type]($Nd + 'NamedBlockAst'); Met = [type]($Nd + 'InvokeMemberExpressionAst') }
    # ¿La simulación frena esto? Mira los "if" que lo rodean y los que cortan antes en la misma función
    $frena = { param($Lo, $Hasta)
        $hijo = $Lo; $pa = $Lo.Parent
        while ($pa -and $pa -ne $Hasta) {
            if ($pa -is $Nd.Si) {
                foreach ($cl in $pa.Clauses) {
                    $cond = $cl.Item1.Extent.Text
                    if ($cond -match '(^|-and )-not \$Script:Simulacion\b( -and |$)' -and $cond -notmatch ' -or ' -and ($cl.Item2 -eq $hijo -or ($cl.Item1 -eq $hijo -and $cond.IndexOf('Simulacion') -lt $Lo.Extent.StartOffset - $cl.Item1.Extent.StartOffset))) { return $true }
                    if ($cond -match '^\$Script:Simulacion$' -and $cl.Item2 -ne $hijo -and $cl.Item1 -ne $hijo) { return $true }
                }
            }
            if ($pa -is $Nd.Bl -or $pa -is $Nd.Nb) {
                foreach ($s in $pa.Statements) {
                    if ($s.Extent.StartOffset -ge $hijo.Extent.StartOffset) { break }
                    if ($s.Extent.Text -eq '$Script:Simulacion = $false') { return $true }   # pedido con -DeshacerUltima: ya no hay simulación
                    if ($s -is $Nd.Si -and $s.Clauses[0].Item1.Extent.Text -match '(^|-or )\$Script:Simulacion\b( -or |$)' -and $s.Clauses[0].Item1.Extent.Text -notmatch ' -and ' -and @('ReturnStatementAst', 'ContinueStatementAst', 'ExitStatementAst', 'BreakStatementAst') -contains @($s.Clauses[0].Item2.Statements)[-1].GetType().Name) { return $true }
                }
            }
            $hijo = $pa; $pa = $pa.Parent
        }
        return $false }
    $duenio = { param($Lo) $pa = $Lo.Parent; while ($pa -and $pa -isnot $Nd.Fn) { $pa = $pa.Parent }; $pa }
    # El modo rescate y los modos sin ventana hacen una sola cosa, pedida a propósito: no tienen simulación
    $rescate = @($ast.EndBlock.Statements | Where-Object { $_ -is $Nd.Si -and $_.Clauses[0].Item1.Extent.Text -match '^\$(DeshacerTodo|LiberarMemoria|VigilarMemoria)\b' })
    $enRescate = { param($Lo) foreach ($r in $rescate) { if ($Lo.Extent.StartOffset -ge $r.Extent.StartOffset -and $Lo.Extent.EndOffset -le $r.Extent.EndOffset) { return $true } }; return $false }
    $todos = @($ast.FindAll({ param($x) $x -is $Nd.Cmd -or ($x -is $Nd.Met -and $x.Static -and $x.Expression.Extent.Text -like '`[Nativo.*') }, $true))
    $sale = @{}; $sueltas = [System.Collections.ArrayList]::new(); $nombradas = @{}
    foreach ($x in $todos) {
        if ($x -isnot $Nd.Cmd) { continue }
        $n = [string]$x.GetCommandName(); if (-not $n -or -not $Script:Defs.ContainsKey($n)) { continue }
        $nombradas[$n] = $true; $f = & $duenio $x
        if (& $frena $x $(if ($f) { $f.Body } else { $null })) { continue }
        if ($f) { if (-not $sale.ContainsKey($f.Name)) { $sale[$f.Name] = @{} }; $sale[$f.Name][$n] = $true } elseif (-not (& $enRescate $x)) { [void]$sueltas.Add($n) }
    }
    # Acá no se sigue. Deshacer-Ultima mira la simulación apenas empieza (se prueba arriba). Las demás sí pueden cambiar algo: mudan o
    # corrigen las tareas propias al abrir una versión nueva, o devuelven lo que una partida ya había cambiado
    $pueden = @{ 'Deshacer-Ultima' = 1; 'Migrar-CarpetaDatos' = 1; 'Frenar-TareasFondo' = 1; 'Migrar-Tareas55' = 1; 'Corregir-RutasViejas' = 1; 'Terminar-Sesion' = 1 }
    # Desde lo que corre solo, y desde las funciones que nadie nombra (las llama un botón, un temporizador o su nombre en una lista)
    $llega = @{}; $cola = [System.Collections.Queue]::new(); foreach ($n in @($sueltas) + @($Script:Defs.Keys | Where-Object { -not $nombradas.ContainsKey($_) })) { if (-not $llega.ContainsKey($n)) { $llega[$n] = 'arranque'; $cola.Enqueue($n) } }
    while ($cola.Count) { $n = $cola.Dequeue(); if ($pueden.ContainsKey($n)) { continue }; foreach ($m in @($sale[$n].Keys)) { if ($m -and -not $llega.ContainsKey($m)) { $llega[$m] = $n; $cola.Enqueue($m) } } }
    $cambian = '^((Register|Set|Unregister|Start|Stop|Enable|Disable)-ScheduledTask|(Set|Start|Stop|Restart|New)-Service|Checkpoint-Computer|Enable-ComputerRestore|Restart-Computer|Stop-Computer|Remove-AppxPackage|Set-DnsClient\w*|(Set|Disable|Enable)-NetAdapter\w*|(bcdedit|shutdown|netsh|sc|fsutil|reg|powercfg|schtasks)(\.exe)?)$'
    $soloLeen = '(?i)\s[/-]?(enum|list|l|q|qh|query|qc|export|getactivescheme|show|qfailure|batteryreport)\b'
    $nativos = '^\[Nativo\.(Brillo\]::Poner|Pantalla\]::CambiarHz|Audio\]::(Elegir|PonerFormato)|Escritorio\]::MostrarIconos|Recursos\]::(Vaciar|VolverPlan)|Spi\]::(Raton|Teclado|VelocidadRaton|AvisarProxy)|Logo\]::AvisarCambio)$'
    $nRev = 0
    $abiertos = @(foreach ($x in $todos) {
        $n = $(if ($x -is $Nd.Cmd) { [string]$x.GetCommandName() } else { $x.Expression.Extent.Text + '::' + $x.Member.Extent.Text })
        if (-not ($n -match $cambian -and $x.Extent.Text -notmatch $soloLeen) -and $n -notmatch $nativos) { continue }
        $nRev++; $f = & $duenio $x
        if ((& $frena $x $(if ($f) { $f.Body } else { $null })) -or (-not $f -and (& $enRescate $x)) -or ($f -and ($pueden.ContainsKey($f.Name) -or -not $llega.ContainsKey($f.Name)))) { continue }
        $via = $(if ($f) { $f.Name } else { 'suelto' }); $k = $via; for ($i = 0; $i -lt 6 -and $llega[$k] -and $llega[$k] -ne 'arranque'; $i++) { $k = $llega[$k]; $via += ' < ' + $k }
        '{0} {1} ({2})' -f $x.Extent.StartLineNumber, $n, $via
    })
    Comprobar ($nRev -ge 90 -and $llega.Count -ge 600 -and $abiertos.Count -eq 0) ('en simulación no se llega a ninguno de los {0} lugares que cambian Windows, siguiendo las llamadas de {1} funciones{2}' -f $nRev, $llega.Count, $(if ($abiertos.Count) { ' -> ' + ($abiertos -join ' / ') }))

    # ---- La barrera de las copias de prueba: tapa todo comando que cambia Windows y que la app usa, y sigue puesta cuando Windows carga
    # el módulo de ese comando (que reemplaza a cualquier función del mismo nombre). Se mira en un proceso aparte, sin llamar a ninguno
    $rutaBarrera = Join-Path $PSScriptRoot 'modulos\barrera.ps1'; $tb = [IO.File]::ReadAllText($rutaBarrera)
    $tapados = @([regex]::Matches($tb, "(?s)foreach \(\`$n in (.*?)\) \{") | ForEach-Object { [regex]::Matches($_.Groups[1].Value, "'([^']+)'") | ForEach-Object { $_.Groups[1].Value } })
    # Estos no cambian Windows, o solo escriben archivos y objetos propios
    $inofensivos = '^(Get|Test|Where|ForEach|Select|Sort|Group|Measure|Out|Write|ConvertTo|ConvertFrom|Convert|Join|Split|Resolve|Compare|Format|Confirm|Import|Export|Read|Tee|Wait)-|^(Add-(Content|Member|Type)|Copy-Item|Move-Item|New-(Item|Object|TimeSpan|Guid|ScheduledTask(Action|Principal|SettingsSet|Trigger))|Remove-(Item|Variable)|Rename-Item|Set-(Content|Variable|Item|Alias|StrictMode)|Start-(Process|Sleep)|Invoke-CimMethod)$'
    $sinTapar = @($todos | Where-Object { $_ -is $Nd.Cmd } | ForEach-Object { [string]$_.GetCommandName() } | Where-Object { $_ -match '^[A-Za-z]+-[A-Za-z]+$' -and -not $Script:Defs.ContainsKey($_) -and $_ -notmatch $inofensivos -and $tapados -notcontains $_ } | Sort-Object -Unique)
    # Y los programas de Windows (powercfg, sc.exe...): los que la app llama por su nombre para cambiar algo, sin contar las consultas
    $sinTapar += @($todos | Where-Object { $_ -is $Nd.Cmd } | ForEach-Object { [string]$_.GetCommandName() } | Where-Object { $_ -match '^(powercfg|schtasks|sc|reg|netsh|bcdedit|fsutil)(\.exe)?$' -and $tapados -notcontains $_ -and -not ($_ -eq 'sc') } | Sort-Object -Unique)
    Comprobar ($tapados.Count -ge 50 -and $sinTapar.Count -eq 0) ('la barrera de las copias de prueba tapa todos los comandos de Windows que la app usa para cambiar algo {0}' -f ($sinTapar -join ', '))
    & { $m = @($todos | Where-Object { $_ -is $Nd.Cmd -and $_.GetCommandName() -eq 'Set-Acl' -and $_.Extent.Text -notlike 'Set-Acl -LiteralPath $Script:Dir *' }); Comprobar ($m.Count -eq 0) 'los permisos de carpeta se tocan solo en la de datos de la app' }
    $fb = Join-Path $carp 'mirar-barrera.ps1'
    [IO.File]::WriteAllText($fb, ("`$env:MED_DIR = '{0}'; . '{1}'" -f $carp.Replace("'", "''"), $rutaBarrera.Replace("'", "''")) + "`r`n" + 'foreach ($m in "ScheduledTasks", "DnsClient", "NetAdapter", "Appx", "Dism", "ConfigDefender", "CimCmdlets", "Microsoft.PowerShell.Management") { Import-Module $m -Force -ErrorAction SilentlyContinue }' + "`r`n" + '$b = @(Get-Alias | Where-Object { $_.Definition -like "Barrera-*" }); $cambio = $false; try { Set-Alias -Name Unregister-ScheduledTask -Value Get-Date -Force -ErrorAction Stop; $cambio = $true } catch { }' + "`r`n" + '"{0} {1} {2}" -f $b.Count, @($b | Where-Object { (Get-Command $_.Name).CommandType -ne "Alias" }).Count, $cambio', [Text.UTF8Encoding]::new($true))
    $r = [string](& "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -File $fb | Select-Object -Last 1)
    Comprobar ($r -eq ('{0} 0 False' -f $tapados.Count)) ('y sigue puesta después de cargar los módulos de Windows que traen esos comandos ({0})' -f $r)
}

# ------------------------------------------------------------------------------------------------ energía según el equipo
Parte 16 'Energía según el equipo: enchufada y con batería, un solo plan, la partida, el modo fijo y el deshacer' {
    . (Traer 'Aplicar-Ajuste', 'Deshacer-Excluyentes', '$Script:PlanesRetirados', '$Script:IdsPlanesPropios', 'Motivo-Bloqueo', 'Recom-Ajuste', 'Contexto-Estado', 'Evaluar-Ajuste', 'Texto-Acciones', '$Script:PatronesPlanAlto', 'Plan-EsAlto', 'Energia-PorModo', 'Plan-Gaming',
        'Guardar-Sesion', 'Leer-Sesion', 'Iniciar-Sesion', 'Terminar-Sesion', 'Recuperar-Sesion', 'Restaurar-PlanVigia', '$Script:CodigoVigia', '$Script:TareaVigia')
    . (Traer-Catalogo)
    $eq = $Script:GuidEquilibrado; $alto = $Script:GuidAlto; $max = $Script:GuidMaximo; $mio = $Script:GuidPlanChauri; $mejor = $Script:OverlayMejorRend; $normal = '00000000-0000-0000-0000-000000000000'
    $aj = { param([string]$Id) @($Script:Ajustes | Where-Object { $_.Id -eq $Id })[0] }

    # ---- Qué procesador es: con el nombre, los núcleos y los hilos que da Windows, más las clases de núcleos y la caché L3 (en KB) del propio procesador
    $det = $ast.Find({ param($x) $x -is [System.Management.Automation.Language.TryStatementAst] -and $x.Extent.Text.Contains("Cim-Previa 'Win32_Processor'") -and $x.Extent.Text.Contains('CpuX3DDual') }, $true)
    $leerCpu = [scriptblock]::Create($det.Extent.Text)
    function Cim-Previa { [pscustomobject]@{ Name = $Script:CpuFalso[0]; NumberOfCores = $Script:CpuFalso[1]; NumberOfLogicalProcessors = $Script:CpuFalso[2]; VirtualizationFirmwareEnabled = $true } }
    function Leer-Topologia { param([switch]$Cargar) if ($Script:CpuFalso[3]) { @{ Clases = $Script:CpuFalso[3]; Nucleos = $Script:CpuFalso[1]; L3 = @($Script:CpuFalso[4]) } } }
    $modelos = @(
        @('Intel(R) Core(TM) i7-9700K CPU @ 3.60GHz', 8, 8, 1, @(12288), 'intel comun'), @('11th Gen Intel(R) Core(TM) i5-11600KF @ 3.90GHz', 6, 12, 1, @(12288), 'intel comun'), @('12th Gen Intel(R) Core(TM) i5-12400F', 6, 12, 1, @(18432), 'intel comun'), @('12th Gen Intel(R) Core(TM) i3-12100', 4, 8, 1, @(12288), 'intel comun'), @('Intel(R) N100', 4, 4, 1, @(6144), 'intel comun'),
        @('12th Gen Intel(R) Core(TM) i5-12600K', 10, 16, 2, @(20480), 'intel hibrido'), @('13th Gen Intel(R) Core(TM) i7-13700K', 16, 24, 2, @(30720), 'intel hibrido'), @('Intel(R) Core(TM) i9-14900K', 24, 32, 2, @(36864), 'intel hibrido'), @('13th Gen Intel(R) Core(TM) i9-13900K', 24, 24, 0, @(), 'intel hibrido'), @('12th Gen Intel(R) Core(TM) i5-1235U', 10, 12, 2, @(12288), 'intel hibrido'),
        @('Intel(R) Core(TM) Ultra 9 285K', 24, 24, 2, @(36864), 'intel hibrido'), @('Intel(R) Core(TM) Ultra 7 155H', 16, 22, 2, @(24576), 'intel hibrido'), @('Intel(R) Core(TM) Ultra 9 288V', 8, 8, 2, @(12288), 'intel hibrido'), @('Intel(R) Core(TM) 5 120U', 10, 12, 2, @(12288), 'intel hibrido'),
        @('AMD Ryzen 5 5600X 6-Core Processor', 6, 12, 1, @(32768), 'amd comun'), @('AMD Ryzen 7 9700X 8-Core Processor', 8, 16, 1, @(32768), 'amd comun'), @('AMD Ryzen 9 5950X 16-Core Processor', 16, 32, 1, @(32768, 32768), 'amd comun'), @('AMD Ryzen 9 7950X 16-Core Processor', 16, 32, 1, @(32768, 32768), 'amd comun'),
        @('AMD Ryzen 7 5800X3D 8-Core Processor', 8, 16, 1, @(98304), 'amd x3d'), @('AMD Ryzen 7 7800X3D 8-Core Processor', 8, 16, 1, @(98304), 'amd x3d'), @('AMD Ryzen 7 9800X3D 8-Core Processor', 8, 16, 0, @(), 'amd x3d'), @('AMD Ryzen 5 7600X3D 6-Core Processor', 6, 12, 1, @(98304), 'amd x3d'),
        @('AMD Ryzen 9 7900X3D 12-Core Processor', 12, 24, 1, @(98304, 32768), 'amd x3d dual'), @('AMD Ryzen 9 7950X3D 16-Core Processor', 16, 32, 1, @(98304, 32768), 'amd x3d dual'), @('AMD Ryzen 9 9900X3D 12-Core Processor', 12, 24, 0, @(), 'amd x3d dual'), @('AMD Ryzen 9 9950X3D 16-Core Processor', 16, 32, 1, @(98304, 32768), 'amd x3d dual'),
        @('AMD Ryzen 9 9950X3D 16-Core Processor', $null, 32, 1, @(98304, 32768), 'amd x3d dual'), @('AMD Ryzen 9 9900X 12-Core Processor', 12, 24, 1, @(32768, 32768), 'amd 2ccd'), @('AMD Ryzen 9 9950X 16-Core Processor', 16, 32, 1, @(32768, 32768), 'amd 2ccd'), @('AMD Ryzen AI 9 HX 370 w/ Radeon 890M', 12, 24, 2, @(16384, 8192), 'amd mixto'))
    $mal = @(foreach ($c in $modelos) {
        $Script:CpuFalso = $c; $hw = @{}; $al = [System.Collections.ArrayList]::new(); $info = [System.Collections.ArrayList]::new(); . $leerCpu; $Script:Hw = $hw
        $es = (@([string]$hw.CpuVendor) + @(if ($hw.CpuX3D) { 'x3d' }) + @(if ($hw.CpuX3DDual) { 'dual' }) + @(if ($hw.CpuDosCcd) { '2ccd' }) + @(if ($hw.CpuHibrido) { 'hibrido' }) + @(if ($hw.CpuMixto) { 'mixto' }) + @(if (-not (Cpu-Estaciona)) { 'comun' })) -join ' '
        if ($es -ne $c[5]) { '{0}: {1}' -f $c[0], $es }
    })
    Comprobar ($mal.Count -eq 0) ('{0} procesadores reconocidos (Intel con y sin núcleos E, Ryzen, X3D de uno y de dos CCD, 9900X/9950X y los de dos clases de núcleos){1}' -f $modelos.Count, $(if ($mal.Count) { ' -> ' + ($mal -join ' / ') }))

    # ---- Los equipos. Cada opción de energía con su valor de fábrica en Equilibrado, Alto rendimiento y Máximo rendimiento ("enchufada,batería")
    $op = [ordered]@{ min = '893dee8e-2bef-41e0-89c6-b55d0929964c'; max = 'bc5038f7-23e0-4960-96da-33abaf5935ec'; reposo = '5d76a2ca-e8c0-402f-a133-2158492d58ad'; boost = 'be337238-0d82-4146-a960-4f3749d470c7'; epp = '36687f9e-e3a5-4dbf-b1dc-15eb381c6863'; eppP = '36687f9e-e3a5-4dbf-b1dc-15eb381c6864'
        thr = '3b04d4fd-1cc7-4f23-ab1c-d1337819c4bb'; lat = '619b7505-003b-4e82-b7a6-4dd29c300971'; cpmin = '0cc5b647-c1df-4637-891a-dec35c318583'; cpminP = '0cc5b647-c1df-4637-891a-dec35c318584'; unpark = '616cdaa5-695e-4545-97ad-97dc2d1bdd88'; hetero = '7f2f5cfa-f10c-4823-b5e1-e93ae85f46b5'
        aspm = 'ee12f906-d277-404b-b6da-e5fa1a576df5'; usb = '48e6b7a6-50f5-4782-a5d4-53bb8f07e226'; usb3 = 'd4e98f31-5ffe-4ce1-be31-1b38b384c009'; wifi = '12bbebe6-58d6-4636-95bb-3217ef867c1a'; disco = '6738e2c4-e8a5-4a42-b16a-e040e769756e'; ahci = '0b2d69d7-a2a1-449c-9680-f91c70521c60'; susp = '29f6c1db-86da-48c5-9fdb-f2b67b1f44da' }
    $deFabrica = @{ min = '5,5', '100,5', '100,100'; max = '100,100', '100,100', '100,100'; reposo = '0,0', '0,0', '0,0'; boost = '2,2', '2,2', '2,2'; epp = '33,50', '0,0', '0,0'; eppP = '33,50', '0,0', '0,0'; thr = '2,2', '2,2', '2,2'; lat = '99,99', '99,99', '99,99'
        cpmin = '100,10', '100,100', '100,100'; cpminP = '100,10', '100,100', '100,100'; unpark = '50,50', '50,50', '100,100'; hetero = '4,4', '4,4', '4,4'; aspm = '1,2', '0,0', '0,0'; usb = '1,1', '1,1', '0,0'; usb3 = '2,2', '2,2', '0,0'; wifi = '0,2', '0,0', '0,0'; disco = '1200,600', '1200,1200', '0,0'; ahci = '1,1', '0,1', '0,0'; susp = '1800,900', '0,0', '0,0' }
    $deHw = { param($Cambios) $h = @{ CpuVendor = 'intel'; CpuNombre = 'x'; CpuX3D = $false; CpuX3DDual = $false; CpuDosCcd = $false; CpuHibrido = $false; CpuMixto = $false; EsPortatil = $false; EnDominio = $false; Insider = $false; Vpn = @(); Gpus = @('nvidia'); GpuDedicada = $true; HayNvme = $true; HaySata = $false; HayHdd = $false; Almacenamiento = 'nvme'; RamGB = 32 }; foreach ($k in $Cambios.Keys) { $h[$k] = $Cambios[$k] }; $h }
    $nada = @()
    # Libre = parte de "Máximo rendimiento" y despierta los núcleos; Par = lo que puede usar la partida ('alto', 'modo' o 'nada')
    $equipos = @(
        @{ N = 'Intel sin núcleos E + NVMe'; Hw = @{}; Id = 'plan-max-intel'; Suave = 'plan-gaming-intel'; Par = 'alto'; Sin = 'eppP', 'cpminP'
            Max = 'min=10,5 max=100,100 reposo=0,0 boost=2,2 epp=0,50 thr=0,2 lat=100,99 cpmin=100,10 unpark=100,50 hetero=4,4 aspm=0,2 usb=0,1 usb3=0,2 wifi=0,2 disco=1200,600 ahci=0,0 susp=0,900'
            Sua = 'min=5,5 max=100,100 reposo=0,0 boost=2,2 epp=15,50 thr=2,2 lat=99,99 cpmin=100,10 unpark=50,50 hetero=4,4 aspm=0,2 usb=0,1 usb3=2,2 wifi=0,2 disco=1200,600 ahci=1,1 susp=0,900'
            Tra = 'min=5,5 max=100,100 reposo=0,0 boost=2,2 epp=25,50 thr=2,2 lat=99,99 cpmin=100,10 unpark=50,50 hetero=4,4 aspm=1,2 usb=0,1 usb3=2,2 wifi=0,2 disco=1200,600 ahci=1,1 susp=0,900' },
        @{ N = 'Intel con núcleos P y E + NVMe'; Hw = @{ CpuHibrido = $true }; Id = 'plan-max-intel'; Suave = 'plan-gaming-intel'; Par = 'modo'; Sin = $nada
            Max = 'min=5,5 max=100,100 reposo=0,0 boost=2,2 epp=0,50 eppP=0,50 thr=2,2 lat=99,99 cpmin=100,10 cpminP=100,10 unpark=50,50 hetero=4,4 aspm=0,2 usb=0,1 usb3=0,2 wifi=0,2 disco=1200,600 ahci=1,1 susp=0,900'
            Sua = 'min=5,5 max=100,100 reposo=0,0 boost=2,2 epp=15,50 eppP=15,50 thr=2,2 lat=99,99 cpmin=100,10 cpminP=100,10 unpark=50,50 hetero=4,4 aspm=0,2 usb=0,1 usb3=2,2 wifi=0,2 disco=1200,600 ahci=1,1 susp=0,900'
            Tra = 'min=5,5 max=100,100 reposo=0,0 boost=2,2 epp=25,50 eppP=25,50 thr=2,2 lat=99,99 cpmin=100,10 cpminP=100,10 unpark=50,50 hetero=4,4 aspm=1,2 usb=0,1 usb3=2,2 wifi=0,2 disco=1200,600 ahci=1,1 susp=0,900' },
        @{ N = 'AMD Ryzen + SSD SATA, sin placa dedicada'; Hw = @{ CpuVendor = 'amd'; Gpus = @('amd'); GpuDedicada = $false; HayNvme = $false; HaySata = $true; Almacenamiento = 'ssd' }; Id = 'plan-max-amd'; Suave = 'plan-gaming-amd'; Par = 'alto'; Sin = 'eppP', 'cpminP', 'hetero'
            Max = 'min=10,5 max=100,100 reposo=0,0 boost=2,2 epp=0,50 thr=0,2 lat=100,99 cpmin=100,10 unpark=100,50 aspm=1,2 usb=0,1 usb3=0,2 wifi=0,2 disco=1200,600 ahci=0,1 susp=0,900'
            Sua = 'min=5,5 max=100,100 reposo=0,0 boost=2,2 epp=15,50 thr=2,2 lat=99,99 cpmin=100,10 unpark=50,50 aspm=1,2 usb=0,1 usb3=2,2 wifi=0,2 disco=1200,600 ahci=1,1 susp=0,900'
            Tra = 'min=5,5 max=100,100 reposo=0,0 boost=2,2 epp=25,50 thr=2,2 lat=99,99 cpmin=100,10 unpark=50,50 aspm=1,2 usb=0,1 usb3=2,2 wifi=0,2 disco=1200,600 ahci=1,1 susp=0,900' },
        @{ N = 'AMD Ryzen 9 7950X3D (dos CCD) + NVMe'; Hw = @{ CpuVendor = 'amd'; CpuX3D = $true; CpuX3DDual = $true }; Id = 'plan-max-x3d'; Suave = ''; Par = 'nada'; Sin = 'eppP', 'cpminP', 'hetero'
            Max = 'min=5,5 max=100,100 reposo=0,0 boost=2,2 epp=0,50 thr=2,2 lat=99,99 cpmin=100,10 unpark=50,50 aspm=0,2 usb=0,1 usb3=0,2 wifi=0,2 disco=1200,600 ahci=1,1 susp=0,900'
            Tra = 'min=5,5 max=100,100 reposo=0,0 boost=2,2 epp=25,50 thr=2,2 lat=99,99 cpmin=100,10 unpark=50,50 aspm=1,2 usb=0,1 usb3=2,2 wifi=0,2 disco=1200,600 ahci=1,1 susp=0,900' },
        @{ N = 'AMD Ryzen 7 9800X3D (un CCD) + NVMe'; Hw = @{ CpuVendor = 'amd'; CpuX3D = $true }; Id = 'plan-max-amd'; Suave = 'plan-gaming-amd'; Par = 'modo'; Sin = 'eppP', 'cpminP', 'hetero'
            Max = 'min=5,5 max=100,100 reposo=0,0 boost=2,2 epp=0,50 thr=2,2 lat=99,99 cpmin=100,10 unpark=50,50 aspm=0,2 usb=0,1 usb3=0,2 wifi=0,2 disco=1200,600 ahci=1,1 susp=0,900' },
        @{ N = 'PC con disco mecánico (Intel sin núcleos E + SSD SATA)'; Hw = @{ HayNvme = $false; HaySata = $true; HayHdd = $true; Almacenamiento = 'ssd' }; Id = 'plan-max-intel'; Suave = 'plan-gaming-intel'; Par = 'alto'; Sin = 'eppP', 'cpminP'
            Max = 'min=10,5 max=100,100 reposo=0,0 boost=2,2 epp=0,50 thr=0,2 lat=100,99 cpmin=100,10 unpark=100,50 hetero=4,4 aspm=0,2 usb=0,1 usb3=0,2 wifi=0,2 disco=0,600 ahci=0,1 susp=0,900'
            Sua = 'min=5,5 max=100,100 reposo=0,0 boost=2,2 epp=15,50 thr=2,2 lat=99,99 cpmin=100,10 unpark=50,50 hetero=4,4 aspm=0,2 usb=0,1 usb3=2,2 wifi=0,2 disco=0,600 ahci=1,1 susp=0,900'
            Tra = 'min=5,5 max=100,100 reposo=0,0 boost=2,2 epp=25,50 thr=2,2 lat=99,99 cpmin=100,10 unpark=50,50 hetero=4,4 aspm=1,2 usb=0,1 usb3=2,2 wifi=0,2 disco=0,600 ahci=1,1 susp=0,900' },
        @{ N = 'Notebook con batería y espera moderna (Intel con núcleos P y E + NVMe)'; Hw = @{ CpuHibrido = $true; EsPortatil = $true; Gpus = @('intel'); GpuDedicada = $false }; S0 = $true; Id = 'plan-max-intel'; Suave = 'plan-gaming-intel'; Par = 'modo'; Sin = $nada; Mis = @{ epp = '33,70'; usb = '1,0' }
            Max = 'min=5,5 max=100,100 reposo=0,0 boost=2,2 epp=25,70 eppP=25,50 thr=2,2 lat=99,99 cpmin=100,10 cpminP=100,10 unpark=50,50 hetero=4,4 aspm=0,2 usb=0,1 usb3=2,2 wifi=0,2 disco=1200,600 ahci=1,1 susp=1800,900'
            Sua = 'min=5,5 max=100,100 reposo=0,0 boost=2,2 epp=33,70 eppP=33,50 thr=2,2 lat=99,99 cpmin=100,10 cpminP=100,10 unpark=50,50 hetero=4,4 aspm=0,2 usb=0,1 usb3=2,2 wifi=0,2 disco=1200,600 ahci=1,1 susp=1800,900'
            Tra = 'min=5,5 max=100,100 reposo=0,0 boost=2,2 epp=25,70 eppP=25,50 thr=2,2 lat=99,99 cpmin=100,10 cpminP=100,10 unpark=50,50 hetero=4,4 aspm=1,2 usb=0,1 usb3=2,2 wifi=0,2 disco=1200,600 ahci=1,1 susp=1800,900' })
    function Armar-Equipo($E) {
        Empezar; $Script:Hw = & $deHw $E.Hw; $Script:EsperaModerna = [bool]$E.S0; $Script:FallaPwr = @(); $Script:Sesion = $null; [IO.File]::Delete($Script:RutaSesion)
        # "Máximo rendimiento" existe, pero Windows no lo muestra en la lista
        $Script:Planes = @{ $eq = 'Equilibrado'; $alto = 'Alto rendimiento'; $max = 'Máximo rendimiento' }; $Script:Ocultos = @($max); $Script:PlanAct = $eq; $Script:Valores = @{}
        foreach ($k in $op.Keys) { if ($E.Sin -contains $k) { continue }; $i = 0; foreach ($p in $eq, $alto, $max) { $Script:Valores[$p + '|' + $op[$k]] = [int[]]($deFabrica[$k][$i++] -split ',') } }
        if ($E.Mis) { foreach ($k in $E.Mis.Keys) { $Script:Valores[$eq + '|' + $op[$k]] = [int[]]($E.Mis[$k] -split ',') } }
    }
    $foto = { (@($Script:Planes.Keys | Sort-Object | ForEach-Object { '{0} {1}' -f $_, $Script:Planes[$_] }) + @($Script:Valores.Keys | Sort-Object | ForEach-Object { '{0} {1}' -f $_, ($Script:Valores[$_] -join ',') }) + $Script:PlanAct + $Script:Overlay) -join "`n" }
    $valores = { param([string]$P) @(foreach ($k in $op.Keys) { $v = $Script:Valores[$P + '|' + $op[$k]]; if ($v) { '{0}={1}' -f $k, ($v -join ',') } }) -join ' ' }
    $difiere = { param([string]$A, [string]$B) $x = $A -split ' '; $y = $B -split ' '; @(for ($i = 0; $i -lt [Math]::Max($x.Count, $y.Count); $i++) { if ($x[$i] -ne $y[$i]) { '{0} (se esperaba {1})' -f $x[$i], $y[$i] } }) -join ', ' }
    $propios = { @($Script:Planes.Keys | Where-Object { @($eq, $alto, $max) -notcontains $_ }).Count }
    $cambios = { @($Script:Hechos | Where-Object { $_ -like 'PWR *' -and $_ -notmatch '^PWR [-/](getactivescheme|list|qh?|query)\b' }) }
    function Leer-Previo { param($Nombre, [switch]$PermitirVacio) if ($Nombre -ne 'Energia') { @{ R = @() } } }
    foreach ($n in 'Escuchar-Cierre', 'Estado-ModoPresentacion', 'Actualizar-UiSesion', 'Descartar-YaParalelo', 'Tick-AutoHz', 'Volver-HzBateria', 'Es-SesionRemota') { Set-Item -Path ('function:' + $n) -Value {} }
    $Script:RutaSesion = Join-Path $carp 'modo-partida-estado.json'; $Script:SesOpc = @{ Plan = $true; Hz = $false; Notif = $false; Mem = $false; Fondo = $false; Timer = $false }; $Script:Ctl = @{ ChkAutoPlan = @{ IsChecked = $true } }; $Script:AutoHzBateria = $false

    foreach ($e in $equipos) {
        $mal = [System.Collections.ArrayList]::new(); $ver = { param([bool]$Ok, [string]$Que) if (-not $Ok) { [void]$mal.Add($Que) } }
        $enEq = [bool]($e.Hw.EsPortatil -or $e.S0); $donde = $(if ($enEq) { $eq } else { $mio })
        # En simulación no se cambia nada, y el registro nombra lo que se haría
        Armar-Equipo $e; $ini = & $foto; $Script:Simulacion = $true; $Script:Hechos.Clear(); Aplicar-Ajuste (& $aj $e.Id); $dichos = $Script:Log -join "`n"
        & $ver ((& $cambios).Count -eq 0 -and (& $foto) -eq $ini -and $Script:Respaldo.Count -eq 0) 'en simulación cambió algo'
        & $ver ($dichos.Contains((Texto-EquipoEnergia)) -and @(Ajustes-Plan (& $aj $e.Id).Acciones[0] | Where-Object { -not $dichos.Contains([string]$_.Desc) }).Count -eq 0) 'la simulación no dice todo lo que haría'
        $Script:Simulacion = $false
        # La partida, antes de aplicar nada: ida y vuelta, y también con un corte de luz en el medio
        $espera = @{ alto = "$alto $normal"; modo = "$eq $mejor"; nada = "$eq $normal" }[$e.Par]
        foreach ($corte in $false, $true) {
            [void](Iniciar-Sesion 'manual'); $en = "$($Script:PlanAct) $($Script:Overlay)"
            if ($corte) { $Script:Sesion = $null; [void](Recuperar-Sesion) } else { [void](Terminar-Sesion) }
            & $ver ($en -eq $espera -and (& $foto) -eq $ini) ('la partida puso "{0}" y {1}' -f $en, $(if ((& $foto) -eq $ini) { 'volvió' } else { 'no volvió igual' }))
        }
        # El plan: valores exactos enchufada y con batería, uno solo, y aplicarlo otra vez no cambia nada
        $Script:Hechos.Clear(); $Script:Log.Clear(); Aplicar-Ajuste (& $aj $e.Id); $v = & $valores $donde
        & $ver ($v -ceq $e.Max) ('Máximo: ' + (& $difiere $v $e.Max))
        & $ver ($Script:PlanAct -eq $donde -and (& $propios) -eq [int](-not $enEq)) 'no quedó un solo plan, activo'
        $tocados = @(& $cambios | Where-Object { $_ -match 'valueindex' } | ForEach-Object { ($_ -split ' ')[2] } | Select-Object -Unique)
        & $ver ($tocados.Count -eq 1 -and $tocados[0] -eq $donde) ('tocó valores de otros planes: ' + ($tocados -join ', '))
        & $ver (@(& $cambios | Where-Object { $_ -match 'setacvalueindex' }).Count -ge 4 -and @(& $cambios | Where-Object { $_ -match 'setdcvalueindex' }).Count -ge 4) 'faltan los valores enchufada o con batería'
        & $ver ((Con 'ERROR') -eq 0 -and (Con 'AVISO') -eq 0) ('avisos: ' + (@($Script:Log | Where-Object { $_ -match '^(ERROR|AVISO)' }) -join ' | '))
        $est = Evaluar-Ajuste (& $aj $e.Id) (Contexto-Estado); & $ver ($est.E -eq 'si') ('recién aplicado figura "{0}": {1}' -f $est.E, ($est.Faltan -join '; '))
        $f1 = & $foto; Aplicar-Ajuste (& $aj $e.Id); & $ver ((& $foto) -eq $f1) 'aplicarlo dos veces no da lo mismo'
        # Con el plan puesto la partida no cambia nada; si volviste a Equilibrado a mano, usa el plan y al terminar vuelve
        [void](Iniciar-Sesion 'manual'); $en = & $foto; [void](Terminar-Sesion); $esp1 = $(if ($enEq) { $f1.Substring(0, $f1.Length - 36) + $mejor } else { $f1 })
        & $ver ($en -eq $esp1 -and (& $foto) -eq $f1) 'la partida con el plan puesto cambió algo'
        if (-not $enEq) {
            $Script:PlanAct = $eq; [void](Iniciar-Sesion 'manual'); $en = $Script:PlanAct; [void](Terminar-Sesion)
            & $ver ($en -eq $(if ($e.Par -eq 'nada') { $eq } else { $mio }) -and $Script:PlanAct -eq $eq -and $Script:Overlay -eq $normal) 'la partida no usó el plan creado, o no volvió a Equilibrado'
            $Script:PlanAct = $mio
        }
        # Cambiar de un plan a otro: siempre uno solo, y cada uno con lo suyo
        foreach ($o in @{ Id = $e.Suave; V = $e.Sua }, @{ Id = 'plan-equilibrado'; V = $e.Tra }) {
            if (-not $o.Id -or -not $o.V) { continue }
            Aplicar-Ajuste (& $aj $o.Id); $v = & $valores $donde
            & $ver ($v -ceq $o.V) ('{0}: {1}' -f $o.Id, (& $difiere $v $o.V)); & $ver ($Script:PlanAct -eq $donde -and (& $propios) -eq [int](-not $enEq)) ('{0}: no quedó un solo plan, activo' -f $o.Id)
        }
        # Otros ajustes sueltos encima, y se deshace todo en desorden: queda exactamente como estaba
        foreach ($x in 'usb-suspension', 'pcie-aspm', 'cpu-rendimiento', 'trabajo-no-suspender') { Aplicar-Ajuste (& $aj $x) }
        $orden = @('usb-suspension') + @($Script:IdsPlanesPropios | Where-Object { @(Registros-DeModulo $_).Count }) + @('cpu-rendimiento', 'trabajo-no-suspender', 'pcie-aspm'); foreach ($x in $orden) { Deshacer-Modulo $x $x }
        & $ver ((& $foto) -eq $ini -and $Script:Respaldo.Count -eq 0 -and $Script:FallosDeshacer.Count -eq 0) 'al deshacer no quedó exactamente como estaba'
        $est = Evaluar-Ajuste (& $aj $e.Id) (Contexto-Estado); & $ver ($est.E -ne 'si') 'deshecho, pero sigue figurando como aplicado'
        # "Ver qué cambia" lista el equipo detectado y todo lo que se ajusta
        $t = Texto-Acciones (& $aj $e.Id); & $ver ($t.Contains((Texto-EquipoEnergia)) -and @(Ajustes-Plan (& $aj $e.Id).Acciones[0] | Where-Object { -not $t.Contains([string]$_.Desc) }).Count -eq 0) '"Ver qué cambia" no lista todo'
        Comprobar ($mal.Count -eq 0) ('{0}: {1}' -f $e.N, $(if ($mal.Count) { $mal -join ' / ' } else { 'enchufada {0}, con batería {1}' -f ((($e.Max -split ' ') | Where-Object { $_ -match '^(min|epp|cpmin|aspm|disco)=' } | ForEach-Object { $_ -replace ',.*' }) -join ' '), ((($e.Max -split ' ') | Where-Object { $_ -match '^(epp|cpmin|aspm|usb|disco)=' } | ForEach-Object { $_ -replace '=.*,', '=' }) -join ' ') }))
    }

    # ---- Lo que se recomienda, y lo que se frena
    $rec = { param([string]$Id) (Recom-Ajuste (& $aj $Id)).N }
    $q = @(foreach ($e in $equipos) { Armar-Equipo $e; '{0}:{1}' -f (& $rec $e.Id), (@(foreach ($x in 'rend-energia', 'cpu-nucleos', 'cpu-minimo', 'disco-nunca', 'pcie-aspm', 'cpu-modo-energia') { & $rec $x }) -join ',') })

    Comprobar ($q[1] -like 'si:no,no,no,na,*' -and $q[3] -like 'si:no,no,no,na,*' -and $q[4] -like 'si:no,no,no,na,*' -and $q[6] -like 'no:no,no,no,na,*,si' -and $q[5] -notlike '*:*,*,*,na,*' -and $q[2] -like '*:*,*,*,na,na,*' -and $q[0] -like 'si:*' -and $q[0] -notlike 'si:no,no,*') ('recomendaciones de cada equipo: {0}' -f ($q -join ' · '))
    Armar-Equipo $equipos[3]; $ini = & $foto; foreach ($x in 'rend-energia', 'cpu-nucleos') { Aplicar-Ajuste (& $aj $x) }
    Comprobar ((& $foto) -eq $ini -and $Script:Respaldo.Count -eq 0 -and (Con 'AVISO') -eq 2) 'en un X3D de dos CCD, "Máximo rendimiento" y "No estacionar núcleos" no se aplican aunque estén marcados, y dice por qué'

    # ---- Windows que no deja usar "Máximo rendimiento", o que no deja crear ningún plan
    Armar-Equipo $equipos[0]; $ini = & $foto; $Script:FallaPwr = @($max); Aplicar-Ajuste (& $aj 'plan-max-intel'); $v = & $valores $mio; $e1 = $equipos[0].Max.Replace('ahci=0,0', 'ahci=0,1'); $a = ($v -ceq $e1 -and (Con 'INFO') -ge 2 -and (Con 'ERROR') -eq 0); $dif = & $difiere $v $e1; Deshacer-Modulo 'plan-max-intel' 'x'
    Comprobar ($a -and (& $foto) -eq $ini) ('sin "Máximo rendimiento" (lo bloquea el equipo): parte de "Alto rendimiento", queda igual y se deshace exacto {0}' -f $dif)
    Armar-Equipo $equipos[0]; $ini = & $foto; $Script:FallaPwr = @('-duplicatescheme'); Aplicar-Ajuste (& $aj 'plan-max-intel'); $a = ((& $propios) -eq 0 -and $Script:PlanAct -eq $eq -and (& $valores $eq) -like 'min=10,5 *epp=0,50*' -and (Con 'AVISO') -eq 1 -and (Con 'ERROR') -eq 0); $est = (Evaluar-Ajuste (& $aj 'plan-max-intel') (Contexto-Estado)).E; Deshacer-Modulo 'plan-max-intel' 'x'
    Comprobar ($a -and $est -eq 'si' -and (& $foto) -eq $ini -and $Script:Respaldo.Count -eq 0) ('si Windows no deja crear planes: lo avisa, ajusta "Equilibrado" con cada valor anotado, y se deshace exacto ({0})' -f $est)
    # Con otro plan activo (el del fabricante): al deshacer vuelve ese
    Armar-Equipo $equipos[6]; $Script:Planes['aaaaaaaa-1111-2222-3333-444444444444'] = 'Plan del fabricante'; $Script:PlanAct = 'aaaaaaaa-1111-2222-3333-444444444444'; $ini = & $foto; Aplicar-Ajuste (& $aj 'plan-max-intel'); $a = $Script:PlanAct; Deshacer-Modulo 'plan-max-intel' 'x'
    Comprobar ($a -eq $eq -and (& $foto) -eq $ini -and $Script:Respaldo.Count -eq 0) 'notebook con el plan del fabricante activo: usa Equilibrado y al deshacer vuelve el del fabricante'

    # ---- Un plan de una versión anterior (con otro identificador): se copia con lo que tenía, y lo que lo nombraba pasa al nuevo
    $viejo = '2a4e1f9f-f859-43aa-8477-38b089079c33'; $rutaVig = Join-Path $carp 'vigia-juegos.ps1'
    function Stop-ScheduledTask { param($TaskPath, $TaskName, $ErrorAction) Hecho "PARA $TaskName" }; function Start-ScheduledTask { param($TaskPath, $TaskName, $ErrorAction) Hecho "ARRANCA $TaskName" }
    $Script:CarpetaTareas = '\ChauriTunePrueba\'
    Armar-Equipo $equipos[0]; $ini = & $foto
    $Script:Planes[$viejo] = 'Optimizador Máximo (Intel)'; foreach ($k in @($Script:Valores.Keys | Where-Object { $_ -like "$max|*" })) { $Script:Valores[$k.Replace($max, $viejo)] = @($Script:Valores[$k]) }; $Script:PlanAct = $viejo
    [void]$Script:Respaldo.Add([pscustomobject]@{ Tipo = 'PlanEnergia'; Modulo = 'plan-max-intel'; Id = 'PLAN|Optimizador Máximo (Intel)'; Original = $eq; Nuevo = $viejo }); Guardar-Respaldo
    $antesEst = (Evaluar-Ajuste (& $aj 'plan-max-intel') (Contexto-Estado)).E
    Aplicar-Ajuste (& $aj 'usb-suspension'); [IO.File]::WriteAllText($rutaVig, "`$planJuego = '$viejo'"); $Script:TareasFalsas[$Script:CarpetaTareas + $Script:TareaVigia] = 'Running'; $Script:Hechos.Clear()
    Aplicar-Ajuste (& $aj 'plan-max-intel'); $v = & $valores $mio; $a = ($Script:PlanAct -eq $mio -and (& $propios) -eq 1 -and $v -ceq $equipos[0].Max -and [IO.File]::ReadAllText($rutaVig) -eq "`$planJuego = '$mio'" -and $Script:Hechos -contains ('ARRANCA ' + $Script:TareaVigia)); $dif = & $difiere $v $equipos[0].Max
    Deshacer-Modulo 'plan-max-intel' 'x'; Deshacer-Modulo 'usb-suspension' 'x'; [IO.File]::Delete($rutaVig)
    Comprobar ($antesEst -eq 'parcial' -and $a -and (& $foto) -eq $ini -and $Script:Respaldo.Count -eq 0) ('un plan creado por una versión anterior pasa al identificador fijo sin duplicarse, el modo juego fijo sigue con el nuevo, y al deshacer vuelve el original {0}' -f $dif)
    # Ese plan estaba "en efecto" para la versión anterior, que revisaba menos: al actualizar queda "en parte", y no como algo que cambió Windows
    . (Traer 'Revision-Perdidas', '$Script:VersionRevision'); function Evaluar-Estados { $Script:EstadoAj = @{ 'plan-max-intel' = $antesEst } }
    $guardado = Join-Path $carp 'estado-anterior.json'
    $v = @(foreach ($n in 5, $Script:VersionRevision) { [IO.File]::WriteAllText($guardado, ('{{"_revision":"{0}","plan-max-intel":"si"}}' -f $n)); $Script:Perdidas = @(); Revision-Perdidas; @($Script:Perdidas).Count }) -join '/'
    [IO.File]::Delete($guardado); $Script:Perdidas = @()
    Comprobar ($v -eq '0/1') ('al actualizar desde la versión anterior, ese plan no aparece como una optimización que se perdió; si Windows lo cambia después, sí ({0})' -f $v)
    # Se perdió respaldo.json, o la luz se cortó al crearlo: el plan suelto se reutiliza o se borra, nunca se juntan dos
    Armar-Equipo $equipos[0]; $ini = & $foto; Aplicar-Ajuste (& $aj 'plan-max-intel'); $Script:Respaldo.Clear(); $Script:Planes[$viejo] = 'Chauri Tune Gaming (Intel)'; $Script:Planes['bbbbbbbb-1111-2222-3333-444444444444'] = 'Mi plan'
    Aplicar-Ajuste (& $aj 'plan-gaming-intel'); $a = @($Script:Planes.Values | Where-Object { $_ -like 'Chauri Tune*' }).Count; $m = $Script:Planes.ContainsKey('bbbbbbbb-1111-2222-3333-444444444444'); $Script:Respaldo.Clear(); Quitar-PlanesSueltos; $Script:Planes.Remove('bbbbbbbb-1111-2222-3333-444444444444')
    Comprobar ($a -eq 1 -and $m -and (& $foto) -eq $ini) 'sin respaldo.json: no se juntan planes de Chauri Tune, los tuyos no se tocan, y el rescate borra el que quedó suelto'

    # ---- El modo juego fijo (el vigía de verdad, con un "juego" que se abre y se cierra, y un corte de luz)
    $rutaPlan = Join-Path $carp 'vigia-plan.txt'
    $lee = '$valores.ActiveOverlayAcPowerScheme'
    if (-not $Script:CodigoVigia.Contains($lee) -or -not $Script:CodigoVigia.Contains('[void]$entreVueltas.WaitOne(4000)') -or -not $Script:CodigoVigia.Contains('[System.Diagnostics.Process]::GetProcesses()')) { throw 'el vigía cambió' }
    function Procesos-Vigia { if ($Script:Vueltas[$Script:NumVuelta] -eq 'juego') { [Diagnostics.Process]::GetCurrentProcess() } }
    function Vuelta-Vigia { [void]$Script:EnVuelta.Add("$($Script:PlanAct) $($Script:Overlay)"); $Script:NumVuelta++; if ($Script:NumVuelta -ge $Script:Vueltas.Count) { throw 'FIN' } }
    function Correr-Vigia([string]$PlanV, [string[]]$VueltasV) {
        $Script:Vueltas = $VueltasV; $Script:NumVuelta = 0; $Script:EnVuelta = [System.Collections.ArrayList]::new(); $pathV = $env:Path
        $t = $Script:CodigoVigia.Replace('__EXES__', ("'" + [Diagnostics.Process]::GetCurrentProcess().ProcessName + "'")).Replace('__AFI__', '$False').Replace('__PRI__', '$False').Replace('__PLAN__', $PlanV).Replace('__LOG__', (Join-Path $carp 'vigia-juegos.log'))
        try { & ([scriptblock]::Create($t.Replace($lee, '$Script:Overlay').Replace('[System.Diagnostics.Process]::GetProcesses()', '(Procesos-Vigia)').Replace('[void]$entreVueltas.WaitOne(4000)', 'Vuelta-Vigia'))) } catch { if ($_.Exception.Message -ne 'FIN') { throw } } finally { $env:Path = $pathV }
        return ($Script:EnVuelta -join ' | ')
    }
    $r = @(foreach ($e in $equipos) {
        if ($e.Par -eq 'nada') { continue }
        Armar-Equipo $e; $ini = & $foto; [IO.File]::Delete($rutaPlan); $pl = $(if ($e.Par -eq 'modo') { 'modo' } else { (Plan-Gaming).G })
        $quieto = "$eq $normal"; $jugando = $(if ($e.Par -eq 'modo') { "$eq $mejor" } else { "$alto $normal" })
        $a = Correr-Vigia $pl @('', 'juego', 'juego', ''); $ok = ($a -eq "$quieto | $jugando | $jugando | $quieto" -and (& $foto) -eq $ini -and -not [IO.File]::Exists($rutaPlan))
        # Se corta la luz jugando: el vigía al volver a arrancar, o el rescate, dejan todo como antes
        [void](Correr-Vigia $pl @('juego')); $b = [IO.File]::Exists($rutaPlan); [void](Correr-Vigia $pl @('')); $ok = ($ok -and $b -and (& $foto) -eq $ini -and -not [IO.File]::Exists($rutaPlan))
        [void](Correr-Vigia $pl @('juego')); Restaurar-PlanVigia; $ok = ($ok -and (& $foto) -eq $ini -and -not [IO.File]::Exists($rutaPlan))
        # Con un plan de rendimiento ya puesto, no lo cambia
        if (-not $e.Hw.EsPortatil) { Aplicar-Ajuste (& $aj $e.Id); $f1 = & $foto; [void](Correr-Vigia $pl @('juego', '')); $ok = ($ok -and (& $foto) -eq $f1) }
        if (-not $ok) { '{0}: {1}' -f $e.N, $a }
    })
    Comprobar ($r.Count -eq 0) ('modo juego fijo: al abrir el juego usa el plan o el modo de energía que corresponde al equipo y al cerrarlo vuelve, también si se cortó la luz{0}' -f $(if ($r.Count) { ' -> ' + ($r -join ' / ') }))

    # ---- El vigía de la batería (el de verdad, con el tiempo, el dispositivo y el aviso inventados): cada vuelta es un minuto
    $vig = [string]($ast.EndBlock.Statements | Where-Object { $_.Extent.Text.StartsWith('if ($VigilarBateria) {') }).Extent.Text
    if (-not $vig -or -not $vig.Contains('Esperar-Vuelta 60')) { throw 'el vigía de la batería cambió' }
    $cfgBat = Join-Path $carp 'config.json'; $anotar = { param($Bat, $Lim) [IO.File]::WriteAllText($cfgBat, ('{{"BatTarea":{0},"BatLimite":{1}}}' -f $Bat, $Lim)); [IO.File]::SetLastWriteTimeUtc($cfgBat, [datetime]::UtcNow.AddSeconds($Script:Minuto)) }
    . (Traer 'Leer-ConfigVigia'); function Carpeta-Datos { $carp }
    function Get-PnpDevice { [void]$Script:Anotado.Add("m$($Script:Minuto)"); [pscustomobject]@{ InstanceId = 'BTHENUM\DEV_1'; Status = 'OK'; FriendlyName = 'Mouse Stereo' }; [pscustomobject]@{ InstanceId = 'USB\X'; Status = 'OK'; FriendlyName = 'Otro' } }
    function Get-PnpDeviceProperty { param($InstanceId, $KeyName) [pscustomobject]@{ Data = $Script:Bateria; Type = 'Byte' } }
    function Avisar-SinVentana { param([string]$Texto, [int]$Segundos, [switch]$Alerta) [void]$Script:Anotado.Add("aviso $($Script:Bateria)") }
    function Esperar-Vuelta { param([int]$Segundos) $Script:Minuto += $Segundos / 60; switch ($Script:Minuto) { 3 { & $anotar 'true' 40 } 14 { $Script:Bateria = 30 } 24 { $Script:Bateria = 90 } 34 { $Script:Bateria = 35 } 36 { [IO.File]::WriteAllText($cfgBat, '{"BatTar'); [IO.File]::SetLastWriteTimeUtc($cfgBat, [datetime]::UtcNow.AddDays(1)) } 38 { & $anotar 'false' 40 } 60 { throw 'no se cerró' } } }
    $Script:Anotado = [System.Collections.ArrayList]::new(); $Script:Minuto = 0; $Script:Bateria = 50; & $anotar 'true' 20; $VigilarBateria = $true
    try { & ([scriptblock]::Create($vig.Replace('Global\ChauriTuneVigilarBateria', ('Global\CtPruebaBat' + $PID)).Replace('exit 0', "throw 'FIN'"))) } catch { if ($_.Exception.Message -ne 'FIN') { throw } }
    $v = '{0} · se cierra en el minuto {1}' -f ($Script:Anotado -join ' '), $Script:Minuto
    Comprobar ($v -eq 'm0 m3 m13 m23 aviso 30 m33 · se cierra en el minuto 38') ('aviso de batería: revisa cada 10 minutos, usa enseguida un límite nuevo, no repite el aviso, aguanta una configuración a medio escribir y se cierra al desactivarlo ({0})' -f $v)
}

# ------------------------------------------------------------------------------------------------ sonido y soluciones
Parte 17 'Sonido: 48000 Hz, formato fijo, sin salida y volver exacto; y la etiqueta de las soluciones' {
    . (Traer '$Script:CodigoNativo')
    $ini = $Script:CodigoNativo.IndexOf('    public static class Audio {'); $cs = $Script:CodigoNativo.Substring($ini, $Script:CodigoNativo.IndexOf("`n    }", $ini) - $ini)
    # El código de verdad, pero los dos objetos de Windows que crea son inventados, y se cuenta lo que se suelta y la memoria que se libera
    foreach ($c in @('[ComImport, Guid("BCDE0395-E52F-467C-8E3D-C4579291692E")] class EnumeradorCom { }', 'class EnumeradorCom : EnumFalso { }'),
        @('[ComImport, Guid("870AF99C-171D-4F9E-AF0D-E63DF40C2BC9")] class PoliticaCom { }', 'class PoliticaCom : PoliticaFalsa { }'),
        @('static void Soltar(object o) { if (o != null && Marshal.IsComObject(o)) Marshal.ReleaseComObject(o); }', 'static void Soltar(object o) { if (o != null) Falso.Suelto(o); }'),
        @('[DllImport("ole32.dll")] static extern int PropVariantClear(ref ValorAudio pv);', 'static int PropVariantClear(ref ValorAudio pv) { Falso.Liberar(pv.vt != 65 ? pv.pwszVal : pv.blob.pBlobData); return 0; }'),
        @('Marshal.FreeCoTaskMem(', 'Falso.Liberar(')) {
        if (-not $cs.Contains($c[0])) { throw ('el C# de audio cambió: ' + $c[0]) }
        $cs = $cs.Replace($c[0], $c[1])
    }
    $falso = @"
        public static class Falso {
            public const string Id = "{0.0.0.00000000}.{11111111-2222-3333-4444-555555555555}";
            public static bool Hay, Explota; public static int Estado, HrAcepta, HrPoner, HrAbrir, HrVolver, HrActivar, HrClave, Escrituras, Memoria;
            public static string Nom; public static byte[] Disp, Mezcla, Original; public static string[] Acepta; public static Action AlEscribir;
            static System.Collections.Generic.Dictionary<object, int> vivos = new System.Collections.Generic.Dictionary<object, int>();
            public static void Reiniciar(byte[] d, byte[] m, string[] acepta) { Hay = true; Explota = false; Estado = 1; HrAcepta = HrPoner = HrAbrir = HrVolver = HrActivar = HrClave = Escrituras = Memoria = 0; Nom = "Auriculares | prueba"; Disp = Original = d; Mezcla = m; Acepta = acepta; AlEscribir = null; vivos.Clear(); }
            public static void Doy(object o) { int n; vivos.TryGetValue(o, out n); vivos[o] = n + 1; }
            public static void Suelto(object o) { int n; vivos.TryGetValue(o, out n); vivos[o] = n - 1; }
            public static IntPtr Pedir(byte[] b) { Memoria++; IntPtr p = Marshal.AllocCoTaskMem(b.Length); Marshal.Copy(b, 0, p, b.Length); return p; }
            public static void Liberar(IntPtr p) { if (p == IntPtr.Zero) return; Memoria--; Marshal.FreeCoTaskMem(p); }
            // Los bytes que lee Windows de esa estructura: los 18 de siempre y los que diga cbSize
            public static byte[] Copia(WAVEFORMATEXTENSIBLE f) {
                int todo = Marshal.SizeOf(typeof(WAVEFORMATEXTENSIBLE)); if (todo != 40 || f.cbSize > 22) throw new InvalidOperationException("la estructura no mide lo que espera Windows");
                IntPtr p = Marshal.AllocHGlobal(todo); byte[] b = new byte[18 + f.cbSize];
                try { Marshal.StructureToPtr(f, p, false); Marshal.Copy(p, b, 0, b.Length); return b; } finally { Marshal.FreeHGlobal(p); }
            }
            // Lo que quedó sin soltar (o se soltó de más)
            public static int Pendiente() { int t = Math.Abs(Memoria); foreach (var v in vivos) t += Math.Abs(v.Value); return t; }
            public static int Entregados { get { return vivos.Count; } }
        }
        class EnumFalso : IMMDeviceEnumerator {
            public EnumFalso() { Falso.Doy(this); }
            public int EnumAudioEndpoints(int f, int e, out IMMDeviceCollection l) { l = null; return 1; }
            public int GetDefaultAudioEndpoint(int f, int r, out IMMDevice d) { d = null; if (!Falso.Hay) return unchecked((int)0x80070490); d = new DispFalso(); Falso.Doy(d); return 0; }
            public int GetDevice(string id, out IMMDevice d) { d = null; if (!Falso.Hay || id != Falso.Id) return unchecked((int)0x80070490); d = new DispFalso(); Falso.Doy(d); return 0; }
            public int RegisterEndpointNotificationCallback(IntPtr c) { return 1; }
            public int UnregisterEndpointNotificationCallback(IntPtr c) { return 1; }
        }
        class DispFalso : IMMDevice {
            public int Activate(ref Guid iid, int contexto, IntPtr param, out object o) { o = null; if (Falso.HrActivar != 0) return Falso.HrActivar; if (iid != typeof(IAudioClient).GUID) return unchecked((int)0x80004002); o = new ClienteFalso(); Falso.Doy(o); return 0; }
            public int OpenPropertyStore(int acceso, out IPropStoreAudio ps) { ps = new PropsFalso(); Falso.Doy(ps); return 0; }
            public int GetId(out string id) { id = Falso.Id; return 0; }
            public int GetState(out int e) { e = Falso.Estado; return 0; }
        }
        class PropsFalso : IPropStoreAudio {
            public int GetCount(out uint c) { c = 0; return 1; }
            public int GetAt(uint i, out ClaveAudio k) { k = new ClaveAudio(); return 1; }
            public int GetValue(ref ClaveAudio k, out ValorAudio v) {
                v = new ValorAudio();
                if (k.pid == 14) { v.vt = 31; v.pwszVal = Marshal.StringToCoTaskMemUni(Falso.Nom); Falso.Memoria++; return 0; }
                if (Falso.HrClave != 0) return Falso.HrClave;
                v.vt = 65; v.blob.cbSize = Falso.Disp.Length; v.blob.pBlobData = Falso.Pedir(Falso.Disp); return 0;
            }
            public int SetValue(ref ClaveAudio k, ref ValorAudio v) { throw new InvalidOperationException("escribe las propiedades del dispositivo"); }
            public int Commit() { throw new InvalidOperationException("escribe las propiedades del dispositivo"); }
        }
        class ClienteFalso : IAudioClient {
            public int Initialize(int modo, int op, long d, long per, ref WAVEFORMATEXTENSIBLE f, IntPtr ses) { return modo != 0 ? 1 : Convert.ToBase64String(Falso.Disp) == Convert.ToBase64String(Falso.Original) ? Falso.HrVolver : Falso.HrAbrir; }
            public int GetBufferSize(out uint n) { n = 0; return 1; }
            public int GetStreamLatency(out long t) { t = 0; return 1; }
            public int GetCurrentPadding(out uint n) { n = 0; return 1; }
            public int IsFormatSupported(int modo, ref WAVEFORMATEXTENSIBLE f, IntPtr cercano) {
                if (Falso.Explota) throw new COMException("el driver se colgó", unchecked((int)0x80010105));
                if (modo != 1 || cercano != IntPtr.Zero) return unchecked((int)0x80070057);
                if (Falso.HrAcepta != 0) return Falso.HrAcepta;
                byte[] b = Falso.Copia(f); int cont = BitConverter.ToUInt16(b, 14), can = BitConverter.ToUInt16(b, 2);
                if (BitConverter.ToInt32(b, 8) != BitConverter.ToInt32(b, 4) * can * cont / 8 || BitConverter.ToUInt16(b, 12) != can * cont / 8) return unchecked((int)0x80070057);
                return Array.IndexOf(Falso.Acepta, BitConverter.ToInt32(b, 4) + "/" + (b.Length >= 40 ? BitConverter.ToUInt16(b, 18) : cont) + "/" + cont) >= 0 ? 0 : unchecked((int)0x88890008);
            }
            public int GetMixFormat(out IntPtr f) { f = Falso.Pedir(Falso.Mezcla); return 0; }
        }
        class PoliticaFalsa : IPolicyConfig {
            public PoliticaFalsa() { Falso.Doy(this); }
            public int SetDeviceFormat(string id, ref WAVEFORMATEXTENSIBLE f, ref WAVEFORMATEXTENSIBLE m) { if (id != Falso.Id) return 1; if (Falso.AlEscribir != null) Falso.AlEscribir(); Falso.Escrituras++; if (Falso.HrPoner != 0) return Falso.HrPoner; Falso.Disp = Falso.Copia(f); Falso.Mezcla = Falso.Copia(m); return 0; }
            public int GetMixFormat(string id, IntPtr f) { return 1; } public int GetDeviceFormat(string id, int p, IntPtr f) { return 1; } public int ResetDeviceFormat(string id) { return 1; }
            public int GetProcessingPeriod(string id, int p, IntPtr a, IntPtr b) { return 1; } public int SetProcessingPeriod(string id, IntPtr p) { return 1; } public int GetShareMode(string id, IntPtr m) { return 1; } public int SetShareMode(string id, IntPtr m) { return 1; }
            public int GetPropertyValue(string id, int e, IntPtr c, IntPtr v) { return 1; } public int SetPropertyValue(string id, int e, IntPtr c, IntPtr v) { return 1; } public int SetDefaultEndpoint(string id, int r) { return 1; } public int SetEndpointVisibility(string id, int v) { return 1; }
        }
"@
    if ($cs -match 'new (EnumeradorCom|PoliticaCom)\(\)' -and $cs -match 'class (EnumeradorCom|PoliticaCom) \{') { throw 'el dispositivo de prueba no quedó en su lugar' }
    Add-Type -TypeDefinition ("using System; using System.Runtime.InteropServices;`nnamespace AudioPrueba {`n" + $cs + "`n" + $falso + "`n    }`n}") -Language CSharp -ErrorAction Stop
    $Fa = [AudioPrueba.Audio+Falso]; $id = $Fa::Id
    $fuente = [string](Traer 'Leer-ValorReg', '$Script:RutaDucking', 'Leer-FormatoAudio', '$Script:CamposFormato', 'Anotar-FormatoAudio', 'Formato-Anotado', 'Escribir-FormatoAudio', 'Texto-FormatoAudio', 'Juzgar-FormatoAudio', 'Corregir-FormatoAudio', 'Restaurar-FormatoAudio', '$Script:NotaProbar', 'Mostrar-Sonido', 'Pedir-FormatoAudio', 'Volver-FormatoAudio', 'Mostrar-Entorno')
    $fuente = $fuente.Replace('Nativo.Audio', 'AudioPrueba.Audio').Replace('Start-Sleep -Milliseconds 150', '')
    if ($fuente.Contains('Nativo.Audio')) { throw 'algo usaría el audio de verdad' }
    . ([scriptblock]::Create($fuente))
    function Asegurar-Recursos { }; function Correr-Tarea { param($T, $B) & $B }
    # Un WAVEFORMATEX: Hz, bits que se usan, bits que ocupan y canales. Corto = los 18 bytes de siempre; Flota = 32 bits con coma, como mezcla Windows
    function Onda([int]$Hz, [int]$Bits, [int]$Ocupa, [int]$Can, [switch]$Corto, [switch]$Flota) {
        $m = New-Object IO.MemoryStream; $w = New-Object IO.BinaryWriter($m)
        $w.Write([uint16]$(if ($Corto) { 1 } else { 0xFFFE })); $w.Write([uint16]$Can); $w.Write([int]$Hz); $w.Write([int]($Hz * $Can * $Ocupa / 8)); $w.Write([uint16]($Can * $Ocupa / 8)); $w.Write([uint16]$Ocupa)
        if ($Corto) { $w.Write([uint16]0) } else { $w.Write([uint16]22); $w.Write([uint16]$Bits); $w.Write([int]$(switch ($Can) { 1 { 4 } 8 { 0x63F } default { 3 } })); $w.Write(([guid]$(if ($Flota) { '00000003-0000-0010-8000-00aa00389b71' } else { '00000001-0000-0010-8000-00aa00389b71' })).ToByteArray()) }
        return , $m.ToArray()
    }
    function Que([byte[]]$B) { if (-not $B) { return '' }; $x = $B.Length -ge 40; '{0}/{1}/{2}/{3}{4}' -f [BitConverter]::ToInt32($B, 4), $(if ($x) { [BitConverter]::ToUInt16($B, 18) } else { [BitConverter]::ToUInt16($B, 14) }), [BitConverter]::ToUInt16($B, 14), [BitConverter]::ToUInt16($B, 2), $(if ($x) { '/' + [BitConverter]::ToInt32($B, 20) }) }
    $foto = { [Convert]::ToBase64String($Fa::Disp) + ' ' + [Convert]::ToBase64String($Fa::Mezcla) }
    $conectar = { param($D, [string[]]$Acepta) $Fa::Reiniciar($D, (Onda ([BitConverter]::ToInt32($D, 4)) 32 32 ([BitConverter]::ToUInt16($D, 2)) -Flota), @($Acepta | Where-Object { $_ })) }

    # ---- Cada dispositivo: qué se ve, qué se dice, si se ofrece pasarlo a 48000 Hz, a qué queda, y que al deshacer vuelvan los mismos bytes
    $no48 = [int]0x88890008; $sinExcl = [int]0x8889000E
    $casos = @(
        @{ N = '16 bits, 48000 Hz'; D = (Onda 48000 16 16 2); V = '16 48000 2'; E = 'ok' }, @{ N = '24 bits, 48000 Hz'; D = (Onda 48000 24 32 2); V = '24 48000 2'; E = 'ok' },
        @{ N = '16 bits, 44100 Hz'; D = (Onda 44100 16 16 2); A = '48000/16/16', '48000/24/32'; V = '16 44100 2'; E = 'aviso'; Q = '48000/16/16/2/3' }, @{ N = '24 bits, 192000 Hz'; D = (Onda 192000 24 32 2); A = '48000/24/32'; V = '24 192000 2'; E = 'aviso'; Q = '48000/24/32/2/3' },
        @{ N = '32 bits, 384000 Hz que a 48000 solo acepta 24 bits'; D = (Onda 384000 32 32 2); A = , '48000/24/24'; V = '32 384000 2'; E = 'aviso'; Q = '48000/24/24/2/3' }, @{ N = '7.1 a 96000 Hz'; D = (Onda 96000 24 32 8); A = , '48000/16/16'; V = '24 96000 8'; E = 'aviso'; Q = '48000/16/16/8/1599' },
        @{ N = 'micrófono y parlante en mono, 22050 Hz'; D = (Onda 44100 16 16 1); A = , '48000/16/16'; V = '16 44100 1'; E = 'aviso'; Q = '48000/16/16/1/4' }, @{ N = 'formato corto de 18 bytes, 44100 Hz'; D = (Onda 44100 16 16 2 -Corto); A = , '48000/16/16'; V = '16 44100 2'; E = 'aviso'; Q = '48000/16/16/2' },
        @{ N = 'USB de formato fijo, 44100 Hz'; D = (Onda 44100 16 16 2); V = '16 44100 2'; E = 'info' }, @{ N = 'USB de formato fijo, 96000 Hz'; D = (Onda 96000 24 24 2); V = '24 96000 2'; E = 'info' },
        @{ N = '192000 Hz con el modo exclusivo apagado'; D = (Onda 192000 24 32 2); A = , '48000/24/32'; Hr = $sinExcl; V = '24 192000 2'; E = 'aviso' }, @{ N = 'Bluetooth en una llamada, 16000 Hz'; D = (Onda 16000 16 16 1); A = , '48000/16/16'; V = '16 16000 1'; E = 'aviso' })
    $mal = @(foreach ($c in $casos) {
        Empezar; & $conectar $c.D $c.A; if ($c.Hr) { $Fa::HrAcepta = $c.Hr }; $antes = & $foto
        $f = Leer-FormatoAudio; $j = Juzgar-FormatoAudio $f; $ofrece = [bool]$c.Q; $p = @()
        if ("$($f.Bits) $($f.Hz) $($f.Canales)" -ne $c.V -or $f.Nombre -ne $Fa::Nom -or $f.Id -ne $id) { $p += "lee $($f.Bits) $($f.Hz) $($f.Canales)" }
        if ($j.E -ne $c.E -or [bool]$j.Cambiar -ne $ofrece -or -not $j.T.Contains((Texto-FormatoAudio $f.Bits $f.Hz)) -or -not $j.D) { $p += "dice $($j.E) $($j.Cambiar)" }
        $Script:Simulacion = $true; Corregir-FormatoAudio $id
        if ((& $foto) -ne $antes -or $Fa::Escrituras -or $Script:Respaldo.Count -or (Con 'SIM') -ne [int]$ofrece) { $p += 'en simulación no debería cambiar nada' }
        $Script:Simulacion = $false; $Script:Log.Clear(); $Script:Instante = ''
        # Lo que hay en el disco en el momento de escribir, vuelto a armar: tienen que ser los mismos bytes
        $Fa::AlEscribir = { if (-not $Script:Instante) { $r = @([IO.File]::ReadAllText($Script:RutaRespaldo) | ConvertFrom-Json | ForEach-Object { $_ })[0]; $Script:Instante = @(foreach ($q in $r.Formato, $r.Mezcla) { [Convert]::ToBase64String($Fa::Copia((Formato-Anotado $q))) }) -join ' ' } }
        Corregir-FormatoAudio $id
        if ($ofrece) {
            if ((Que $Fa::Disp) -ne $c.Q -or [BitConverter]::ToInt32($Fa::Mezcla, 4) -ne 48000 -or $Fa::Mezcla.Length -ne 40 -or (Con 'OK') -ne 1) { $p += 'quedó en ' + (Que $Fa::Disp) }
            if ($Script:Instante -ne $antes) { $p += 'al escribir, el formato original no estaba en el disco' }
            $mod = @(Modulos-ConCambios | ForEach-Object { $_.Keys })[0]; Olvidar; Cargar-Respaldo; Deshacer-Modulo $mod 'x'
        } elseif ($Fa::Escrituras) { $p += 'escribió sin que el dispositivo lo aceptara' }
        if ((& $foto) -ne $antes -or $Script:Respaldo.Count -or $Script:FallosDeshacer.Count) { $p += 'no volvió exacto' }
        if ($Fa::Pendiente() -or $Fa::Entregados -lt 4) { $p += "quedaron $($Fa::Pendiente()) sin soltar" }
        if ($p.Count) { '{0}: {1}' -f $c.N, ($p -join ', ') }
    })
    Comprobar ($mal.Count -eq 0) ('{0} dispositivos: se lee Hz, bits y canales, 48000 Hz es lo recomendado, se ofrece cambiar solo si el dispositivo lo acepta, el original está en el disco antes de escribir y vuelve byte por byte{1}' -f $casos.Count, $(if ($mal.Count) { ' -> ' + ($mal -join ' / ') }))

    # ---- Sin salida de audio, y dispositivos que fallan al leerlos
    Empezar; & $conectar (Onda 44100 16 16 2) @('48000/16/16'); $Fa::Hay = $false; $f = Leer-FormatoAudio; $j = Juzgar-FormatoAudio $f; Corregir-FormatoAudio $id
    $a = ($null -eq $f -and $j.E -eq 'info' -and -not $j.Cambiar -and $j.T -and (Con 'AVISO') -eq 1 -and (Con 'ERROR') -eq 0 -and $Fa::Escrituras -eq 0 -and $Script:Respaldo.Count -eq 0 -and $Fa::Pendiente() -eq 0)
    Comprobar $a 'PC sin ninguna salida de audio: lo dice, no falla y no cambia nada'
    $mal = @(foreach ($q in @('Explota', $true), @('HrActivar', [int]0x88890004), @('HrClave', [int]0x80070490), @('Estado', 8)) {
        Empezar; & $conectar (Onda 44100 16 16 2) @('48000/16/16'); $Fa::($q[0]) = $q[1]; $f = Leer-FormatoAudio; $j = Juzgar-FormatoAudio $f; Corregir-FormatoAudio $id
        if ($j.Cambiar -or -not $j.T -or $Fa::Escrituras -or $Script:Respaldo.Count -or $Fa::Pendiente() -ne 0) { '{0}: {1} {2} {3}' -f $q[0], $j.Cambiar, $Fa::Escrituras, $Fa::Pendiente() }
    })
    Comprobar ($mal.Count -eq 0) ('un driver que se cuelga, un dispositivo que no responde, sin formato guardado o desenchufado: no se ofrece nada y se suelta todo lo que Windows entregó{0}' -f $(if ($mal.Count) { ' -> ' + ($mal -join ' / ') }))

    # ---- El cambio que falla
    Empezar; & $conectar (Onda 44100 16 16 2) @('48000/16/16'); $antes = & $foto; Sin-Disco { Corregir-FormatoAudio $id }
    $a = ($Fa::Escrituras -eq 0 -or (& $foto) -eq $antes) -and $Script:Respaldo.Count -eq 0 -and (Con 'ERROR') -ge 1
    Comprobar ($a -and (& $foto) -eq $antes) 'si no se puede guardar el respaldo, el formato no cambia'
    Empezar; & $conectar (Onda 44100 16 16 2) @('48000/16/16'); $antes = & $foto; $Fa::HrPoner = [int]0x80070005; Corregir-FormatoAudio $id
    $a = ((& $foto) -eq $antes -and $Script:Respaldo.Count -le 1 -and (Con 'ERROR') -eq 1)
    Empezar; & $conectar (Onda 44100 16 16 2) @('48000/16/16'); $antes = & $foto; $Fa::HrAbrir = $no48; Corregir-FormatoAudio $id
    $b = ((& $foto) -eq $antes -and $Script:Respaldo.Count -eq 0 -and (Con 'ERROR') -eq 1 -and $Fa::Escrituras -eq 2 -and $Fa::Pendiente() -eq 0)
    Comprobar ($a -and $b) ('Windows rechaza el cambio, o lo acepta y después el sonido no abre: vuelve solo al formato que había y no queda anotado como hecho ({0}, {1})' -f $a, $b)
    # Ni siquiera se puede volver: queda anotado, y se reintenta cuando el dispositivo responde
    Empezar; & $conectar (Onda 44100 16 16 2) @('48000/16/16'); $antes = & $foto; $Fa::HrAbrir = $no48; $Fa::HrVolver = $no48; Corregir-FormatoAudio $id
    $a = ($Script:Respaldo.Count -eq 1 -and (Con 'ERROR') -eq 1); $mod = [string]$Script:Respaldo[0].Modulo; $Fa::HrVolver = 0; Deshacer-Modulo $mod 'x'
    Comprobar ($a -and (& $foto) -eq $antes -and $Script:Respaldo.Count -eq 0) 'si tampoco se pudo volver, el original sigue anotado y deshacer lo repone cuando el dispositivo responde'
    # Desenchufado al deshacer, y cambiado a mano después
    Empezar; & $conectar (Onda 44100 16 16 2) @('48000/16/16'); $antes = & $foto; Corregir-FormatoAudio $id; $mod = [string]$Script:Respaldo[0].Modulo
    $Fa::Hay = $false; Deshacer-Modulo $mod 'x'; $a = ($Script:Respaldo.Count -eq 1); $Fa::Hay = $true; $Fa::Estado = 8; Deshacer-Modulo $mod 'x'; $a = ($a -and $Script:Respaldo.Count -eq 1 -and $Fa::Escrituras -eq 1); $Fa::Estado = 1
    $Fa::Disp = Onda 96000 24 32 2; $Fa::Mezcla = Onda 96000 32 32 2 -Flota; Corregir-FormatoAudio $id; $b = ($Script:Respaldo.Count -eq 1 -and (Que $Fa::Disp) -eq '48000/16/16/2/3'); Deshacer-Modulo $mod 'x'
    Comprobar ($a -and $b -and (& $foto) -eq $antes -and $Script:Respaldo.Count -eq 0) 'auriculares desenchufados al deshacer: queda pendiente hasta conectarlos; y si en el medio se cambió a mano, vuelve el primero de todos'

    # Un respaldo de la primera 8.0 (los formatos en Base64): vuelve al que dice su texto si el dispositivo lo acepta, y si no, sigue anotado
    $viejo = { [pscustomobject]@{ Tipo = 'Audio'; Modulo = "entorno-audio:$id"; Id = "AUDIO|$id"; Disp = $id; Nombre = $Fa::Nom; Texto = (Texto-FormatoAudio 24 192000); Formato = [Convert]::ToBase64String((Onda 192000 24 32 2)); Mezcla = [Convert]::ToBase64String((Onda 192000 32 32 2 -Flota)); Aplicado = 'x' } }
    Empezar; & $conectar (Onda 192000 24 32 2) @('192000/24/32'); $antes = & $foto; $Fa::Disp = Onda 48000 16 16 2; $Fa::Mezcla = Onda 48000 32 32 2 -Flota
    [void]$Script:Respaldo.Add((& $viejo)); Guardar-Respaldo; Olvidar; Cargar-Respaldo; Deshacer-Modulo "entorno-audio:$id" 'x'; $a = ((& $foto) -eq $antes -and $Script:Respaldo.Count -eq 0 -and $Fa::Pendiente() -eq 0)
    Empezar; & $conectar (Onda 48000 16 16 2) @(); $antes = & $foto; [void]$Script:Respaldo.Add((& $viejo)); Deshacer-Modulo "entorno-audio:$id" 'x'; $b = ((& $foto) -eq $antes -and $Fa::Escrituras -eq 0 -and $Script:Respaldo.Count -eq 1 -and (Con 'ERROR') -ge 1 -and $Fa::Pendiente() -eq 0)
    Comprobar ($a -and $b) ('un respaldo de la primera 8.0 también vuelve exacto; si el dispositivo no confirma ese formato no se escribe nada y el respaldo sigue ({0}, {1})' -f $a, $b)

    # ---- La tarjeta de Salud: qué botones muestra en cada caso, siempre con la etiqueta en lo que cambia algo
    $etq = '\((probar|try)\)$'
    function Recuadro-Entorno { param([string]$Estado, [string]$Titulo, [string]$Detalle, $Extra, [string]$Boton, [scriptblock]$Accion, $Dato, [string]$Nota) [pscustomobject]@{ E = $Estado; T = $Titulo; D = $Detalle; B = $Boton; A = $Accion; Dato = $Dato; N = $Nota } }
    function Confirmar { param($M) [void]$Script:Preguntas.Add($M); return $true }
    $Script:Preguntas = [System.Collections.ArrayList]::new(); $Script:Ctl = @{ PanelSonido = [pscustomobject]@{ Children = [System.Collections.ArrayList]::new() }; TxtSonidoCuando = [pscustomobject]@{ Text = '' }; PanelEntorno = [pscustomobject]@{ Children = [System.Collections.ArrayList]::new() } }
    $ver = { @($Script:Ctl.PanelSonido.Children) }
    Empezar; & $conectar (Onda 48000 24 32 2) @(); Mostrar-Sonido; $q = & $ver; $a = ($q.Count -eq 3 -and $q[0].E -eq 'ok' -and -not $q[0].B -and $q[1].B -match $etq -and $q[1].N -and $q[2].B -and $Script:Ctl.TxtSonidoCuando.Text)
    Empezar; & $conectar (Onda 192000 24 32 2) @('48000/24/32'); $antes = & $foto; Mostrar-Sonido; $q = & $ver; $a = ($a -and $q[0].E -eq 'aviso' -and $q[0].B -match $etq -and $q[0].B.Contains('48000') -and $q[0].N)
    & $q[0].A $q[0].Dato; $q = & $ver; $b = ($Script:Preguntas.Count -eq 1 -and $q[0].E -eq 'ok' -and $q[0].B.Contains('192000') -and $q[0].N -and (Que $Fa::Disp) -eq '48000/24/32/2/3'); & $q[0].A $q[0].Dato; $q = & $ver
    Comprobar ($a -and $b -and (& $foto) -eq $antes -and $q[0].B -match $etq -and $Script:Respaldo.Count -eq 0) 'la tarjeta de Salud ofrece pasar a 48000 Hz solo cuando hace falta, pregunta antes, y con otro clic vuelve al formato que tenías'
    Empezar; & $conectar (Onda 44100 16 16 2) @(); Mostrar-Sonido; $q = & $ver; $a = -not $q[0].B; $Fa::Hay = $false; Mostrar-Sonido; $q = & $ver
    Comprobar ($a -and $q.Count -eq 3 -and -not $q[0].B) 'con formato fijo o sin salida de audio, la tarjeta explica qué pasa y no ofrece ese cambio'
    # El volumen al hablar: lo que se muestra, y el ajuste del catálogo de ida y vuelta (sin el valor, en 0, 1 y 2)
    . (Traer 'Aplicar-Ajuste', 'Deshacer-Excluyentes', 'Motivo-Bloqueo', 'Recom-Ajuste'); . (Traer-Catalogo)
    $du = @($Script:Ajustes | Where-Object { $_.Id -eq 'in-ducking' })[0]
    $mal = @(foreach ($v in 'sin la clave', 'sin el valor', 0, 1, 2) {
        Empezar; & $conectar (Onda 48000 16 16 2) @(); Poner 'HKCU\Software\Microsoft\Otra' 'V' 1 'DWord'
        if ($v -eq 'sin el valor') { Poner $Script:RutaDucking 'Otro' 1 'DWord' } elseif ($v -is [int]) { Poner $Script:RutaDucking 'UserDuckingPreference' $v 'DWord' }; $ini = Volcado
        Mostrar-Sonido; $q1 = (& $ver)[2]; Aplicar-Ajuste $du; $p = Leer $Script:RutaDucking 'UserDuckingPreference'; Mostrar-Sonido; $q2 = (& $ver)[2]; Deshacer-Modulo 'in-ducking' 'x'
        if ($q1.E -ne 'info' -or -not $q1.B -or $p -ne 3 -or $q2.E -ne 'ok' -or $q2.B -or (Volcado) -ne $ini -or $Script:Respaldo.Count) { "$v" }
    })
    Comprobar ($du -and $mal.Count -eq 0) ('atenuación al hablar (UserDuckingPreference): se muestra cómo está, el ajuste la pone en 3 y al deshacer vuelve exacto, también si no existía{0}' -f $(if ($mal.Count) { ' -> ' + ($mal -join ', ') }))

    # ---- Las soluciones: la etiqueta, la explicación, y volver atrás las que cambian algo
    . (Traer '$Script:Reparaciones', '$Script:ArreglosRapidos', 'Reparar-Sonido', 'Restablecer-Temporizadores', 'Leer-Bcd')
    $son = 'Reparar-Sistema', 'Reiniciar-Red', 'Reiniciar-WindowsUpdate', 'Reiniciar-BarraTareas', 'Reiniciar-Busqueda', 'Reparar-Sonido', 'Reparar-Miniaturas', 'Reconstruir-Iconos', 'Reiniciar-Store', 'Revisar-Disco', 'Sincronizar-Hora', 'Reconstruir-Indice', 'Vaciar-ColaImpresion', 'Restablecer-Temporizadores'
    $mal = @(foreach ($r in $Script:Reparaciones) { $es = $son -contains ([string]$r.Accion).Trim(); if ($es -ne ([string]$r.N -match $etq) -or ($es -and ([string]$r.D).Length -lt 110)) { $r.N } })
    Comprobar ($mal.Count -eq 0 -and @($Script:Reparaciones | Where-Object { $_.N -match $etq }).Count -eq $son.Count) ('las {0} reparaciones llevan la etiqueta y dicen qué causa atacan; los accesos directos no la llevan {1}' -f $son.Count, ($mal -join ', '))
    $sol = @($Script:Ajustes | Where-Object { [string](Recom-Ajuste $_).N -eq 'sol' -or [string]$_.Nombre -match $etq }); $rap = @($Script:ArreglosRapidos)
    $mal = @(@($sol | Where-Object { [string]$_.Nombre -notmatch $etq -or [string]$_.Desc -notmatch 'la causa es otra|cause is something else' } | ForEach-Object { $_.Id }) + @($rap | Where-Object { [string]$_.N -notmatch $etq -or ([string]$_.Aviso).Length -lt 60 } | ForEach-Object { $_.Id }))
    Comprobar ($sol.Count -ge 7 -and $rap.Count -eq 6 -and $mal.Count -eq 0) ('los {0} ajustes que solucionan un problema puntual y los {1} arreglos del panel rápido, también {2}' -f $sol.Count, $rap.Count, ($mal -join ', '))
    # Proxy, hosts y PATH con problemas: los tres botones que corrigen
    function Revisar-Proxy { return @{ Activo = $true; Servidor = '127.0.0.1:8080'; Local = $true; Programa = ''; Escucha = $false; Script = '' } }; function Revisar-PathWin { return @{ Entrada = 'C:\no'; Quien = 'x' } }; function Lista-Entorno { return $null }
    function Revisar-Hosts { return @{ Entradas = @(@{ Bloqueo = $true; Nombres = 'a.com'; Ip = '0.0.0.0'; Delicada = $true; Linea = '0.0.0.0 a.com' }); OtraCarpeta = ''; Bytes = 90; Delicadas = 1; Desvios = 0 } }
    Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase; $Script:TamLetras = @{ TamTexto = 13; TamPie = 12 }; $Script:Ctl.TxtEntornoCuando = $null
    Mostrar-Entorno; $q = @($Script:Ctl.PanelEntorno.Children | Where-Object { $_.B })
    Comprobar ($q.Count -eq 3 -and @($q | Where-Object { $_.B -match $etq -and $_.N -eq $Script:NotaProbar }).Count -eq 3) ('en "Red y entorno", los que corrigen el proxy, el hosts y el PATH ({0})' -f (@($q | ForEach-Object { $_.B }) -join ' · '))
    # Los íconos se eligen por el texto: la etiqueta no los cambia
    . (Traer 'Glifo-Texto', '$Script:GlifosTexto', '$Script:GlifosVerbo')
    $mal = @(@($Script:Reparaciones | ForEach-Object { $_.N }) + @($q | ForEach-Object { $_.B }) + @($rap | ForEach-Object { $_.N }) | Where-Object { $_ -match $etq -and (Glifo-Texto $_ 0xE76C) -ne (Glifo-Texto ($_ -replace '\s*\((probar|try)\)$', '') 0xE76C) })
    Comprobar ($mal.Count -eq 0) ('la etiqueta no cambia el ícono de ningún botón {0}' -f ($mal -join ', '))
    # "Arreglar el sonido" reactiva servicios y "Restablecer temporizadores" borra valores de arranque: las dos se deshacen
    function Get-Service { param($Name, $ErrorAction) [pscustomobject]@{ Name = $Name; Status = 'Stopped'; StartType = $(if ($Name -eq 'Audiosrv') { 'Disabled' } else { 'Automatic' }) } }; function Reiniciar-Servicio { }; function Arrancar-Servicio { return $true }; function Test-Path { return $true }
    Empezar; Reparar-Sonido; $a = @($Script:Hechos) -join ','; $n = $Script:Respaldo.Count; Deshacer-Modulo 'rep-sonido' 'x'; $b = @($Script:Hechos) -join ','
    Comprobar ($a -eq 'SVC Audiosrv Automatic' -and $n -eq 1 -and $b -eq 'SVC Audiosrv Automatic,SVC Audiosrv Disabled' -and $Script:Respaldo.Count -eq 0) ('"Arreglar el sonido" anota el servicio que estaba desactivado, y al deshacer vuelve a estarlo ({0})' -f $b)
    Remove-Item function:Test-Path, function:Get-Service
    $Script:FallaCmd['servicio'] = $false
    function bcdedit.exe { $global:LASTEXITCODE = 0; 'identifier   {current}'; 'useplatformclock        Yes'; 'disabledynamictick      Yes'; 'tscsyncpolicy           Enhanced' }
    Empezar; $Script:Simulacion = $true; Restablecer-Temporizadores; $a = ($Script:Hechos.Count -eq 0 -and $Script:Respaldo.Count -eq 0); $Script:Simulacion = $false; Restablecer-Temporizadores; $n = $Script:Respaldo.Count; $h1 = @($Script:Hechos | Sort-Object); $Script:Hechos.Clear(); Deshacer-Modulo 'rep-temporizadores' 'x'; $h2 = @($Script:Hechos | ForEach-Object { $_ -replace ' \(anotado: .*$', '' } | Sort-Object)
    Remove-Item function:bcdedit.exe
    Comprobar ($a -and $n -eq 3 -and @($h1 | Where-Object { $_ -like 'PROC bcdedit.exe /deletevalue {current} * (anotado: True)' }).Count -eq 3 -and ($h2 -join ',') -eq 'PROC bcdedit.exe /set {current} disabledynamictick yes,PROC bcdedit.exe /set {current} tscsyncpolicy Enhanced,PROC bcdedit.exe /set {current} useplatformclock yes' -and $Script:Respaldo.Count -eq 0) ('"Restablecer temporizadores": cada valor queda anotado antes de borrarlo y vuelve al deshacer ({0})' -f ($h2 -join ', '))
}

# ------------------------------------------------------------------------------------------------ íconos
Parte 18 'Íconos: siete tamaños sin fondo, que se ven en una barra clara y en una oscura, y los accesos directos al día' {
    Add-Type -AssemblyName PresentationCore, PresentationFramework, WindowsBase, System.Drawing, System.Windows.Forms
    . (Traer '$Script:CodigoVisual', '$Script:RefsVisual', '$Script:VersionIcono', '$Script:ColoresLogo', '$Script:TrazosLogo', 'Colores-Logo', 'Nombre-Icono', 'Dibujo-Logo', 'Archivo-Icono', 'Ruta-IconoTema', 'Ruta-IconoReloj', 'Crear-IconoMemoria', 'Icono-Bandeja', 'Iconos-DelAcceso', 'Migrar-Iconos')
    $Script:Logos = @{}
    $ini = $Script:CodigoVisual.IndexOf('    public static class Logo {'); $cs = $Script:CodigoVisual.Substring($ini, $Script:CodigoVisual.IndexOf("`n    }", $ini) - $ini)
    if (-not ('Nativo.Logo' -as [type])) { Add-Type -TypeDefinition ("using System; using System.Runtime.InteropServices;`nnamespace Nativo {`n" + $cs + "`n    }`n}") -ReferencedAssemblies $Script:RefsVisual }
    Add-Type -Namespace RtIco -Name Obj -MemberDefinition '[System.Runtime.InteropServices.DllImport("user32.dll")] static extern int GetGuiResources(System.IntPtr p, int q); public static int[] Cuantos() { System.IntPtr p = System.Diagnostics.Process.GetCurrentProcess().Handle; return new int[] { GetGuiResources(p, 0), GetGuiResources(p, 1) }; }'
    $lados = [int[]](256, 64, 48, 32, 24, 20, 16); $temas = @($Script:ColoresLogo.Keys); $tipos = @{ 0 = 'principal'; 1 = 'bandeja'; 2 = 'liberar memoria'; 3 = 'acceso junto al reloj' }
    # Contraste entre dos colores (WCAG), y un píxel del ícono puesto sobre un fondo
    $luz = { param($C) $v = @(foreach ($k in $C) { $x = $k / 255.0; if ($x -le 0.04045) { $x / 12.92 } else { [math]::Pow(($x + 0.055) / 1.055, 2.4) } }); 0.2126 * $v[0] + 0.7152 * $v[1] + 0.0722 * $v[2] }
    $contraste = { param($A, $B) $x = & $luz $A; $y = & $luz $B; ([math]::Max($x, $y) + 0.05) / ([math]::Min($x, $y) + 0.05) }
    $pixel = { param([byte[]]$P, [int]$Lado, [int]$X, [int]$Y, $Fondo) $o = ($Y * $Lado + $X) * 4; $a = $P[$o + 3] / 255.0; @(for ($k = 0; $k -lt 3; $k++) { $P[$o + 2 - $k] * $a + $Fondo[$k] * (1 - $a) }) }
    $clara = 0xF3, 0xF3, 0xF3; $oscura = 0x1C, 0x1C, 0x1C
    $mal = @(); $peorBorde = 99; $peorCuerpo = 99; $peorAguja = 99; $niveles = 256
    foreach ($t in $temas) {
        $c = Colores-Logo $t; $filo = [System.Drawing.ColorTranslator]::FromHtml($c[0])
        foreach ($tipo in 0..3) {
            $ms = [IO.MemoryStream]::new([Nativo.Logo]::Ico($tipo, $c, $lados))
            $f = [System.Windows.Media.Imaging.BitmapDecoder]::Create($ms, [System.Windows.Media.Imaging.BitmapCreateOptions]::None, [System.Windows.Media.Imaging.BitmapCacheOption]::OnLoad).Frames; $ms.Dispose()
            if ((@($f | ForEach-Object { '{0}x{1}x{2}' -f $_.PixelWidth, $_.PixelHeight, $_.Format.BitsPerPixel } | Sort-Object) -join ' ') -ne (@($lados | ForEach-Object { '{0}x{0}x32' -f $_ } | Sort-Object) -join ' ')) { $mal += "${t}: capas de $($tipos[$tipo])" }
            foreach ($l in 256, 32, 24, 20, 16) {
                $p = [Nativo.Logo]::Dibujar($l, $tipo, $c); $n = $l - 1; $m = [int]($l / 2)
                # Sin fondo: las esquinas quedan vacías (la insignia ocupa la de abajo a la derecha)
                if ($p[3] -or $p[$n * 4 + 3] -or $p[($n * $l) * 4 + 3] -or ($tipo -ne 3 -and $p[($n * $l + $n) * 4 + 3])) { $mal += "${t}: $($tipos[$tipo]) de $l con fondo" }
                if ($l -eq 256) { if ($t -eq 'Original') { $h = New-Object bool[] 256; for ($q = 3; $q -lt $p.Length; $q += 4) { $h[$p[$q]] = $true }; $niveles = [math]::Min($niveles, @($h | Where-Object { $_ }).Count) }; continue }
                if ($tipo -gt 1) { continue }
                foreach ($q in @(0, $m), @($m, 0), @($m, $n)) { $peorBorde = [math]::Min($peorBorde, (& $contraste (& $pixel $p $l $q[0] $q[1] $clara) $clara)) }
                $g = [int][math]::Floor($l * 0.14); foreach ($q in @($g, $m), @($m, $g), @($m, ($n - $g))) { $peorCuerpo = [math]::Min($peorCuerpo, (& $contraste (& $pixel $p $l $q[0] $q[1] $oscura) $oscura)) }
                $peorAguja = [math]::Min($peorAguja, (& $contraste (& $pixel $p $l $m ($m - 1) $clara) @($filo.R, $filo.G, $filo.B)))
            }
        }
    }
    Comprobar ($mal.Count -eq 0) ('{0} temas por 4 íconos: siete capas de 32 bits cada uno y sin fondo{1}' -f $temas.Count, $(if ($mal.Count) { ' -> ' + (@($mal | Select-Object -First 4) -join ' / ') }))
    Comprobar ($peorBorde -ge 3 -and $peorCuerpo -ge 3 -and $peorAguja -ge 3) ('de 16 a 32 px, en todos los temas: el borde sobre una barra clara ({0:N1}:1), el cuerpo sobre una oscura ({1:N1}:1) y la aguja contra su borde ({2:N1}:1) pasan 3:1' -f $peorBorde, $peorCuerpo, $peorAguja)
    Comprobar ($niveles -ge 24) ('bordes suavizados de verdad: {0} niveles de transparencia en el de 256' -f $niveles)
    # El de la bandeja se crea y se suelta muchas veces (cada cambio de tema): no queda nada en Windows
    $Script:Tema = 'Cereza'; $i = Icono-Bandeja; $lado = [System.Windows.Forms.SystemInformation]::SmallIconSize.Width; $a = ($i.Width -eq $lado -and $i.Handle -ne [IntPtr]::Zero); $i.Dispose()
    $h1 = [RtIco.Obj]::Cuantos(); $vivos = @(1..20 | ForEach-Object { Icono-Bandeja }); $h2 = [RtIco.Obj]::Cuantos(); $vivos | ForEach-Object { $_.Dispose() }
    1..300 | ForEach-Object { (Icono-Bandeja).Dispose() }; $h3 = [RtIco.Obj]::Cuantos()
    Comprobar ($a -and ($h2[0] + $h2[1]) -gt ($h1[0] + $h1[1]) -and $h3[0] -le $h1[0] + 1 -and $h3[1] -le $h1[1] + 1) ('ícono de la bandeja de {0} px: 20 abiertos se notan ({1}/{2} -> {3}/{4} objetos) y tras 300 más no queda ninguno ({5}/{6})' -f $lado, $h1[0], $h1[1], $h2[0], $h2[1], $h3[0], $h3[1])
    # El logo en trazos: congelado, cuadrado y uno solo por tema
    $mal = @(foreach ($t in $temas + 'Oscuro') { foreach ($ch in $false, $true) { $d = Dibujo-Logo $t -Chico:$ch; if (-not $d.IsFrozen -or [math]::Abs($d.Width - 256) -gt 0.01 -or [math]::Abs($d.Height - 256) -gt 0.01 -or -not [object]::ReferenceEquals($d, (Dibujo-Logo $t -Chico:$ch))) { "$t $ch" } } })
    Comprobar ($mal.Count -eq 0) ('el logo vectorial queda congelado, cuadrado y se reutiliza en los {0} temas {1}' -f $temas.Count, ($mal -join ', '))
    Comprobar ([regex]::Matches($Script:TextoProbado, '(?m)^[A-Za-z0-9+/=]{76,}\r?$').Count -eq 0) 'el script no lleva ninguna imagen ni programa adentro en Base64'
    # Accesos directos de una versión anterior (en una carpeta propia)
    Limpio; $Script:EscPrueba = Join-Path $carp 'Escritorio [1]'; [void][IO.Directory]::CreateDirectory($Script:EscPrueba)
    $t = $Script:Defs['Poner-IconoAccesos']
    foreach ($q in @("@([Environment]::GetFolderPath('Desktop'), (Join-Path `$env:APPDATA 'Microsoft\Internet Explorer\Quick Launch\User Pinned\TaskBar'), [Environment]::GetFolderPath('Programs'))", '@($Script:EscPrueba)'), @('Cargar-CodigoVisual; [Nativo.Logo]::AvisarCambio()', '$Script:Avisos++')) {
        if (-not $t.Contains($q[0])) { throw ('Poner-IconoAccesos cambió: ' + $q[0]) }; $t = $t.Replace($q[0], $q[1])
    }
    . ([scriptblock]::Create($t)); function Guardar-Config { $Script:Guardadas++ }
    $sh = New-Object -ComObject WScript.Shell; $Script:Avisos = 0; $Script:Guardadas = 0; $Script:IconosAlDia = 0
    $deQuien = [ordered]@{ 'comun' = 'C:\ProgramData\ChauriTune\chauritune-icono-6-cereza.ico'; 'viejo' = 'C:\ProgramData\ChauriTune\chauritune-icono-5.ico'; 'reloj' = 'C:\ProgramData\ChauriTune\chauritune-reloj-2-cereza.ico'; 'otro' = 'C:\Otra cosa\programa.exe' }
    foreach ($k in $deQuien.Keys) { $x = $sh.CreateShortcut((Join-Path $Script:EscPrueba "$k.lnk")); $x.TargetPath = "$env:SystemRoot\System32\notepad.exe"; $x.IconLocation = $deQuien[$k] + ',0'; $x.Save() }
    $cual = { param($N) Split-Path (([string]$sh.CreateShortcut((Join-Path $Script:EscPrueba "$N.lnk")).IconLocation) -replace ',\d+$', '') -Leaf }
    Migrar-Iconos; $comun = Nombre-Icono 'Cereza'; $reloj = Nombre-Icono 'Cereza' 'reloj'
    $a = ((& $cual 'comun') -eq $comun -and (& $cual 'viejo') -eq $comun -and (& $cual 'reloj') -eq $reloj -and (& $cual 'otro') -eq 'programa.exe' -and $Script:Avisos -eq 1 -and $Script:Guardadas -eq 1)
    $b = ([IO.File]::Exists((Join-Path $Script:Dir $comun)) -and [IO.File]::Exists((Join-Path $Script:Dir $reloj)) -and @([IO.Directory]::GetFiles($Script:Dir, '*.tmp')).Count -eq 0)
    Migrar-Iconos; Poner-IconoAccesos (Ruta-IconoTema); $c = ($Script:Guardadas -eq 1 -and $Script:Avisos -eq 1)
    [void][Runtime.InteropServices.Marshal]::ReleaseComObject($sh)
    Comprobar ($a -and $b -and $c) ('los accesos directos con un ícono anterior pasan al nuevo una sola vez, y los de otros programas no se tocan ({0}, {1}, {2})' -f $a, $b, $c)
}

if ($Script:Corridas -eq 0) { Escribir-Falla ('no hay ninguna parte {0}' -f $Solo) }
Remove-Item -LiteralPath $carp -Recurse -Force -ErrorAction SilentlyContinue
foreach ($h in $hijos) {
    $h.P.WaitForExit()
    Write-Host ('--- {0}' -f $h.T)
    foreach ($l in [IO.File]::ReadAllLines($h.Sal, [Text.Encoding]::UTF8)) { if ($l.Trim() -and $l -notmatch '^(Casos hostiles: |Todo en orden)') { Write-Host $l } }
    if ($h.P.ExitCode -ne 0) { $Script:Fallas++ }
    Remove-Item -LiteralPath $h.Sal -Force -ErrorAction SilentlyContinue
}
if ($DeAUna -and $Ingles) { & $PSCommandPath -Script $Ingles -Solo $Solo -Bats $Bats -DeAUna; if ($LASTEXITCODE) { $Script:Fallas++ } }
if ($Script:Fallas) { Write-Host ('{0} falla(s).' -f $Script:Fallas) -ForegroundColor Red; exit 1 }
Write-Host 'Todo en orden.' -ForegroundColor Green
exit 0
