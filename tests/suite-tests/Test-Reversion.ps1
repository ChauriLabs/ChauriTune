# Prueba la lógica de aplicar y deshacer de ChauriTune.ps1 contra un registro FALSO en memoria (nunca toca el
# registro ni los servicios de esta PC): claves intermedias que quedan vacías, valores con tipo, servicios que
# sc.exe no pudo restaurar, el respaldo de un servicio que no se pudo cambiar y "volver a fábrica". También: que los
# comandos se deshagan al valor de antes, que restablecer la red no se lleve DNS, IP fija ni programas de Winsock sin
# avisar, y lo que no se marca solo en notebooks y en Windows Insider. Y con el motor real completo: que aplicar y deshacer
# todo el catálogo deje el registro idéntico, la barra de tareas en cada versión de Windows, la placa de video y las
# optimizaciones de pantalla completa por juego, y las correcciones de proxy, PATH y archivo hosts de Salud.
# Uso: powershell -NoProfile -ExecutionPolicy Bypass -File Test-Reversion.ps1 [-Script ruta\ChauriTune.ps1]
# Devuelve 0 si todo da bien y 1 si algo falla.
param([string]$Script = '')
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'Comun-Suite.ps1')
if (-not $Script) { $Script = Join-Path (Raiz-Proyecto) 'ChauriTune.ps1' }
$Script = (Resolve-Path -LiteralPath $Script).Path
$Script:Fallas = 0
function Ok([string]$T) { Write-Host ('  ok: ' + $T) -ForegroundColor Green }
function Falla([string]$T) { Write-Host ('  FALLA: ' + $T) -ForegroundColor Red; $Script:Fallas++ }
function Debe([bool]$Cond, [string]$T) { if ($Cond) { Ok $T } else { Falla $T } }

Write-Host ('Reversión (registro y servicios simulados): ' + $Script)
if (-not ('PruebaReg.Clave' -as [type])) {
    Add-Type -TypeDefinition @'
using System;
using System.Collections.Generic;
namespace PruebaReg {
    public class Nodo {
        public Dictionary<string, Nodo> Hijos = new Dictionary<string, Nodo>(StringComparer.OrdinalIgnoreCase);
        public Dictionary<string, object> Valores = new Dictionary<string, object>(StringComparer.OrdinalIgnoreCase);
        public Dictionary<string, string> Tipos = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);
    }
    // Imita lo que el script usa de Microsoft.Win32.RegistryKey, sobre un árbol en memoria.
    public class Clave {
        Nodo n; string nombre;
        public Clave(Nodo nodo, string nom) { n = nodo; nombre = nom; }
        public string Name { get { return nombre; } }
        public int ValueCount { get { return n.Valores.Count; } }
        public int SubKeyCount { get { return n.Hijos.Count; } }
        Nodo Buscar(string sub, bool crear) {
            Nodo x = n;
            if (string.IsNullOrEmpty(sub)) return x;
            foreach (string p in sub.Split('\\')) {
                Nodo h;
                if (!x.Hijos.TryGetValue(p, out h)) { if (!crear) return null; h = new Nodo(); x.Hijos[p] = h; }
                x = h;
            }
            return x;
        }
        public Clave OpenSubKey(string sub) { Nodo x = Buscar(sub, false); return x == null ? null : new Clave(x, nombre + "\\" + sub); }
        public Clave OpenSubKey(string sub, bool escribir) { return OpenSubKey(sub); }
        public Clave CreateSubKey(string sub) { return new Clave(Buscar(sub, true), nombre + "\\" + sub); }
        public void DeleteSubKey(string sub, bool tirar) {
            int i = sub.LastIndexOf('\\');
            Nodo padre = i < 0 ? n : Buscar(sub.Substring(0, i), false);
            string hoja = i < 0 ? sub : sub.Substring(i + 1);
            Nodo h;
            if (padre == null || !padre.Hijos.TryGetValue(hoja, out h)) { if (tirar) throw new ArgumentException("no existe"); return; }
            if (h.Hijos.Count > 0) throw new InvalidOperationException("tiene subclaves");
            padre.Hijos.Remove(hoja);
        }
        public string[] GetValueNames() { return new List<string>(n.Valores.Keys).ToArray(); }
        public object GetValue(string v) { object o; return n.Valores.TryGetValue(v, out o) ? o : null; }
        public object GetValue(string v, object def) { object o; return n.Valores.TryGetValue(v, out o) ? o : def; }
        public object GetValue(string v, object def, object opciones) { return GetValue(v, def); }
        public object GetValueKind(string v) { return (Microsoft.Win32.RegistryValueKind)Enum.Parse(typeof(Microsoft.Win32.RegistryValueKind), n.Tipos[v]); }
        public void SetValue(string v, object valor, object tipo) { n.Valores[v] = valor; n.Tipos[v] = tipo.ToString(); }
        public void DeleteValue(string v, bool tirar) { n.Valores.Remove(v); n.Tipos.Remove(v); }
        public void Close() { }
        // El árbol completo en texto (con el tipo de cada valor), para comparar antes y después
        public static void Volcar(Nodo x, string ruta, List<string> l) {
            foreach (KeyValuePair<string, object> v in x.Valores) {
                Array a = v.Value as Array; string s = Convert.ToString(v.Value);
                if (a != null) { s = ""; foreach (object o in a) s += o + ","; }
                l.Add(ruta + " | " + v.Key + " | " + x.Tipos[v.Key] + " | " + s);
            }
            if (x.Valores.Count == 0 && x.Hijos.Count == 0) l.Add(ruta + " (vacía)");
            foreach (KeyValuePair<string, Nodo> h in x.Hijos) Volcar(h.Value, ruta + "\\" + h.Key, l);
        }
    }
}
'@
}

# Funciones y tablas del script, sacadas por AST (sin ejecutarlo)
$tk = $null; $er = $null
$ast = [System.Management.Automation.Language.Parser]::ParseFile($Script, [ref]$tk, [ref]$er)
if ($er.Count) { Falla ('el script no se puede leer: ' + $er[0].Message); exit 1 }
foreach ($fn in 'Aplicar-Reg', 'Deshacer-Reg', 'Buscar-Resp', 'Restaurar-Servicio', 'Ajustar-Servicio', 'Restaurar-Fabrica', 'Poner-RegFabrica') {
    $f = $ast.Find({ param($n) $n -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $n.Name -eq $fn }, $true)
    if (-not $f) { Falla ('falta la función ' + $fn); continue }
    . ([scriptblock]::Create($f.Extent.Text))
}
foreach ($v in 'SvcAutoFabrica', 'SvcRetrasadoFabrica', 'SvcDesactivadoFabrica', 'RegFabrica', 'FabricaExtra') {
    $a = $ast.Find({ param($n) $n -is [System.Management.Automation.Language.AssignmentStatementAst] -and $n.Left.Extent.Text -eq ('$Script:' + $v) }, $true)
    if (-not $a) { Falla ('falta $Script:' + $v); continue }
    . ([scriptblock]::Create($a.Extent.Text))
}
if ($Script:Fallas) { exit 1 }

# Entorno simulado
$Script:Raiz = @{ HKLM = (New-Object PruebaReg.Nodo); HKCU = (New-Object PruebaReg.Nodo); HKU = (New-Object PruebaReg.Nodo) }
$nomHive = @{ HKLM = 'HKEY_LOCAL_MACHINE'; HKCU = 'HKEY_CURRENT_USER'; HKU = 'HKEY_USERS' }
function Obtener-Base { param([string]$Ruta) $i = $Ruta.IndexOf('\'); $h = $Ruta.Substring(0, $i); [pscustomobject]@{ Base = (New-Object PruebaReg.Clave($Script:Raiz[$h], $nomHive[$h])); Sub = $Ruta.Substring($i + 1) } }
function Registrar { param([string]$Texto, [string]$Tipo = 'INFO') [void]$Script:Log.Add(('{0} {1}' -f $Tipo, $Texto)) }
function Guardar-Respaldo { }
function Agregar-Coduenio { }
function Dx-Tiene { return $false }
function Unir-Dx { param($a, $b) return $b }
function Seccion { }
function Nombres-Servicio { param([string]$N) return @($N) }
$Script:Build = 26100
$Script:Simulacion = $false
$Script:GuardadoDiferido = $false
$Script:Log = [System.Collections.ArrayList]::new()
$Script:FallosDeshacer = [System.Collections.ArrayList]::new()
function Nuevo-Respaldo { $Script:Respaldo = [System.Collections.ArrayList]::new() }
function Existe([string]$Ruta) { $b = Obtener-Base $Ruta; return ($null -ne $b.Base.OpenSubKey($b.Sub)) }
function Crear([string]$Ruta) { $b = Obtener-Base $Ruta; [void]$b.Base.CreateSubKey($b.Sub) }
function Poner([string]$Ruta, [string]$N, $V, [string]$T) { $b = Obtener-Base $Ruta; $k = $b.Base.CreateSubKey($b.Sub); $k.SetValue($N, $V, $T) }
function Leer([string]$Ruta, [string]$N) { $b = Obtener-Base $Ruta; $k = $b.Base.OpenSubKey($b.Sub); if (-not $k) { return $null }; return $k.GetValue($N) }

Write-Host '1. Registro: niveles intermedios creados al aplicar'
Nuevo-Respaldo; Crear 'HKCU\Software\Policies\Microsoft'
Aplicar-Reg -Modulo 'm1' -Ruta 'HKCU\Software\Policies\Microsoft\Windows\WindowsCopilot' -Nombre 'TurnOffWindowsCopilot' -Valor 1 -Tipo 'DWord'
$r = @($Script:Respaldo)[0]
Debe ($r.ClaveBase -eq 'Software\Policies\Microsoft') ('se anota hasta dónde existía la ruta (' + [string]$r.ClaveBase + ')')
Debe ((Leer 'HKCU\Software\Policies\Microsoft\Windows\WindowsCopilot' 'TurnOffWindowsCopilot') -eq 1) 'el valor quedó escrito'
Deshacer-Reg @($r)
Debe (-not (Existe 'HKCU\Software\Policies\Microsoft\Windows')) 'al deshacer se borran la clave y el nivel intermedio vacío'
Debe (Existe 'HKCU\Software\Policies\Microsoft') 'lo que ya existía no se borra'

Write-Host '2. Registro: si otro programa guardó algo en el nivel intermedio, queda'
Nuevo-Respaldo
Aplicar-Reg -Modulo 'm1' -Ruta 'HKCU\Software\Policies\Microsoft\Windows\WindowsCopilot' -Nombre 'TurnOffWindowsCopilot' -Valor 1 -Tipo 'DWord'
Poner 'HKCU\Software\Policies\Microsoft\Windows\Explorer' 'Otro' 1 'DWord'
Deshacer-Reg @($Script:Respaldo)
Debe (-not (Existe 'HKCU\Software\Policies\Microsoft\Windows\WindowsCopilot')) 'la clave del ajuste se borra'
Debe ((Leer 'HKCU\Software\Policies\Microsoft\Windows\Explorer' 'Otro') -eq 1) 'lo que guardó otro programa queda'

Write-Host '3. Registro: respaldo de una versión anterior (sin ClaveBase)'
$Script:Raiz.HKCU = New-Object PruebaReg.Nodo; Crear 'HKCU\Software\Policies\Microsoft'
Nuevo-Respaldo
Aplicar-Reg -Modulo 'm1' -Ruta 'HKCU\Software\Policies\Microsoft\Windows\WindowsCopilot' -Nombre 'TurnOffWindowsCopilot' -Valor 1 -Tipo 'DWord'
$r = @($Script:Respaldo)[0]; $r.PSObject.Properties.Remove('ClaveBase')
Deshacer-Reg @($r)
Debe ((-not (Existe 'HKCU\Software\Policies\Microsoft\Windows\WindowsCopilot')) -and (Existe 'HKCU\Software\Policies\Microsoft\Windows')) 'se comporta como antes: solo se borra la última clave'

Write-Host '4. Registro: valores que ya existían vuelven con su tipo'
Nuevo-Respaldo
Poner 'HKCU\Control Panel\Mouse' 'MouseSpeed' '1' 'String'
Poner 'HKLM\SOFTWARE\Prueba' 'Dw' 7 'DWord'
Poner 'HKLM\SOFTWARE\Prueba' 'Exp' '%SystemRoot%\x' 'ExpandString'
Aplicar-Reg -Modulo 'm2' -Ruta 'HKCU\Control Panel\Mouse' -Nombre 'MouseSpeed' -Valor '0' -Tipo 'String'
Aplicar-Reg -Modulo 'm2' -Ruta 'HKLM\SOFTWARE\Prueba' -Nombre 'Dw' -Valor 0 -Tipo 'DWord'
Aplicar-Reg -Modulo 'm2' -Ruta 'HKLM\SOFTWARE\Prueba' -Nombre 'Exp' -Valor 'otro' -Tipo 'String'
Deshacer-Reg @($Script:Respaldo)
$bm = Obtener-Base 'HKLM\SOFTWARE\Prueba'; $km = $bm.Base.OpenSubKey($bm.Sub)
Debe ((Leer 'HKCU\Control Panel\Mouse' 'MouseSpeed') -eq '1') 'texto: vuelve el original'
Debe (((Leer 'HKLM\SOFTWARE\Prueba' 'Dw') -eq 7) -and ([string]$km.GetValueKind('Dw') -eq 'DWord')) 'DWORD: vuelve el valor y el tipo'
Debe (((Leer 'HKLM\SOFTWARE\Prueba' 'Exp') -eq '%SystemRoot%\x') -and ([string]$km.GetValueKind('Exp') -eq 'ExpandString')) 'texto expandible: vuelve sin expandir y con su tipo'
Debe (Existe 'HKCU\Control Panel\Mouse') 'una clave que ya existía no se borra'

Write-Host '5. Servicios: si sc.exe falla, el respaldo se conserva para reintentar'
function Test-Path { param([Parameter(ValueFromPipeline = $true, Position = 0)][string]$Path) return $true }
function sc.exe { $global:LASTEXITCODE = 5 }
function Set-Service { param([string]$Name, [string]$StartupType) [void]$Script:Log.Add(('Set-Service {0} {1}' -f $Name, $StartupType)) }
$Script:FallosDeshacer.Clear()
Restaurar-Servicio ([pscustomobject]@{ Tipo = 'Servicio'; Id = 'SVC|PruebaRetrasado'; Nombre = 'PruebaRetrasado'; Inicio = 2; Retraso = 1 })
Debe ($Script:FallosDeshacer -contains 'SVC|PruebaRetrasado') 'automático con inicio retrasado: el error de sc.exe queda como falla (no como restaurado)'
$Script:FallosDeshacer.Clear()
function sc.exe { $global:LASTEXITCODE = 0 }
Restaurar-Servicio ([pscustomobject]@{ Tipo = 'Servicio'; Id = 'SVC|PruebaOk'; Nombre = 'PruebaOk'; Inicio = 2; Retraso = 1 })
Debe ($Script:FallosDeshacer.Count -eq 0) 'con sc.exe correcto se restaura sin fallas'

Write-Host '6. Servicios: si no se pudo cambiar, no queda un respaldo de algo que no pasó'
Nuevo-Respaldo
Poner 'HKLM\SYSTEM\CurrentControlSet\Services\PruebaSvc' 'Start' 3 'DWord'
function Get-ItemProperty { param([string]$Path) return [pscustomobject]@{ Start = 3; DelayedAutostart = 0 } }
function Set-Service { param([string]$Name, [string]$StartupType) throw 'Acceso denegado (simulado)' }
Ajustar-Servicio 'm3' 'PruebaSvc' 'Disabled' 'Servicio de prueba'
Debe (@($Script:Respaldo).Count -eq 0) 'el respaldo agregado se saca cuando Set-Service falla'
Remove-Item function:Get-ItemProperty, function:Set-Service, function:Test-Path, function:sc.exe

Write-Host '7. Volver a fábrica sin respaldo'
Poner 'HKLM\SYSTEM\CurrentControlSet\Services\Ndu' 'Start' 4 'DWord'
Poner 'HKCU\Control Panel\Desktop' 'UserPreferencesMask' ([byte[]](144, 18, 3, 128, 16, 0, 0, 0)) 'Binary'
Poner 'HKCU\Control Panel\Desktop' 'MenuShowDelay' '100' 'String'
Poner 'HKLM\SOFTWARE\Policies\Microsoft\Windows\DataCollection' 'AllowTelemetry' 0 'DWord'
$aj = @{ Id = 'prueba'; Nombre = 'Prueba'; Acciones = @(
    @{ T = 'Reg'; Ruta = 'HKLM\SYSTEM\CurrentControlSet\Services\Ndu'; Nombre = 'Start'; Valor = 4; Tipo = 'DWord' },
    @{ T = 'Reg'; Ruta = 'HKCU\Control Panel\Desktop'; Nombre = 'UserPreferencesMask'; Valor = @(144); Tipo = 'Binary' },
    @{ T = 'Reg'; Ruta = 'HKCU\Control Panel\Desktop'; Nombre = 'MenuShowDelay'; Valor = '100'; Tipo = 'String' },
    @{ T = 'Reg'; Ruta = 'HKLM\SOFTWARE\Policies\Microsoft\Windows\DataCollection'; Nombre = 'AllowTelemetry'; Valor = 0; Tipo = 'DWord' }) }
Restaurar-Fabrica $aj
Debe ((Leer 'HKLM\SYSTEM\CurrentControlSet\Services\Ndu' 'Start') -eq 2) 'el inicio de Ndu vuelve a 2 (no se borra)'
Debe ((Leer 'HKCU\Control Panel\Desktop' 'MenuShowDelay') -eq '400') 'MenuShowDelay vuelve a 400'
Debe ($null -ne (Leer 'HKCU\Control Panel\Desktop' 'UserPreferencesMask')) 'la máscara binaria de efectos visuales no se borra'
Debe ($null -eq (Leer 'HKLM\SOFTWARE\Policies\Microsoft\Windows\DataCollection' 'AllowTelemetry')) 'una política (que de fábrica no existe) se quita'
Debe (($Script:SvcRetrasadoFabrica -contains 'PcaSvc') -and ($Script:SvcAutoFabrica -contains 'PcaSvc')) 'PcaSvc vuelve a automático con inicio retrasado'

Write-Host '8. Comandos: el deshacer vuelve a lo que había antes, no a un valor fijo'
foreach ($fn in 'Ejecutar-Cmd') {
    $f = $ast.Find({ param($n) $n -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $n.Name -eq $fn }, $true)
    if ($f) { . ([scriptblock]::Create($f.Extent.Text)) } else { Falla ('falta la función ' + $fn) }
}
function Correr-Proceso { param([string]$Exe, [string]$Argumentos, [string]$Texto) [void]$Script:Procesos.Add(('{0} {1}' -f $Exe, $Argumentos)); return 0 }
function Preparar-ArgsTimer { param([string]$Exe, [string]$Argumentos, [string]$Modulo = '') return $Argumentos }
$Script:Procesos = [System.Collections.ArrayList]::new()
$casos = @(
    @{ N = 'el valor anterior se puede leer'; De = { '/overlaysetactive 961cc777-2547-4f9d-8174-7d86181b8a7a' }; Espera = '/overlaysetactive 961cc777-2547-4f9d-8174-7d86181b8a7a' },
    @{ N = 'sin respuesta: el deshacer fijo de siempre'; De = { }; Espera = '/overlaysetactive 00000000-0000-0000-0000-000000000000' },
    @{ N = 'si la lectura falla: el deshacer fijo de siempre'; De = { throw 'no se pudo leer' }; Espera = '/overlaysetactive 00000000-0000-0000-0000-000000000000' })
foreach ($c in $casos) {
    Nuevo-Respaldo
    $ac = @{ T = 'Cmd'; Exe = 'powercfg.exe'; Aplicar = '/overlaysetactive ded574b5-45a0-4f42-8737-46345c09c238'; Deshacer = '/overlaysetactive 00000000-0000-0000-0000-000000000000'; Desc = 'Modo de energía'; Ya = { $false }; Tol = @(); DeshacerDe = $c.De }
    Ejecutar-Cmd 'cpu-modo-energia' $ac
    $r = @($Script:Respaldo)[0]
    Debe ($r -and [string]$r.Deshacer -eq $c.Espera) ($c.N + ' (' + [string]$r.Deshacer + ')')
}
# Las lecturas reales del catálogo, con valores simulados: último acceso de NTFS y Teredo
$cmdN = $ast.Find({ param($n) $n -is [System.Management.Automation.Language.CommandAst] -and $n.Extent.Text -like "AccCmd 'fsutil.exe' 'behavior set disablelastaccess 1'*" }, $true)
$cmdT = $ast.Find({ param($n) $n -is [System.Management.Automation.Language.CommandAst] -and $n.Extent.Text -like "AccCmd 'netsh.exe' 'interface teredo set state disabled'*" }, $true)
function Bloque-DeshacerDe($Cmd) {
    if (-not $Cmd) { return $null }
    $el = @($Cmd.CommandElements)
    for ($i = 0; $i -lt $el.Count - 1; $i++) { if ($el[$i] -is [System.Management.Automation.Language.CommandParameterAst] -and $el[$i].ParameterName -eq 'DeshacerDe') { return $el[$i + 1].ScriptBlock.GetScriptBlock() } }
    return $null
}
$bN = Bloque-DeshacerDe $cmdN; $bT = Bloque-DeshacerDe $cmdT
if (-not $bN -or -not $bT) { Falla 'el catálogo no tiene DeshacerDe en el último acceso de NTFS o en Teredo' }
else {
    $okN = $true
    foreach ($par in @(@(0, 0), @(2147483650, 2), @(-2147483646, 2))) {
        $Script:ValorNtfs = $par[0]
        function Get-ItemProperty { param($Path, $Name, $ErrorAction) return [pscustomobject]@{ NtfsDisableLastAccessUpdate = $Script:ValorNtfs } }
        $sal = [string](& $bN)
        if ($sal -ne ('behavior set disablelastaccess {0}' -f $par[1])) { $okN = $false; Write-Host ('     {0} -> {1}' -f $par[0], $sal) }
    }
    Remove-Item function:Get-ItemProperty
    Debe $okN 'último acceso de NTFS: 0 vuelve a 0 (a mano) y 0x80000002 vuelve a 2 (lo maneja Windows)'
    $okT = $true
    foreach ($par in @(@('EnterpriseClient', 'interface teredo set state enterpriseclient'), @('Default', 'interface teredo set state default'), @('Raro', ''))) {
        $Script:TipoTeredo = $par[0]
        function Get-NetTeredoConfiguration { param($ErrorAction) return [pscustomobject]@{ Type = $Script:TipoTeredo } }
        $sal = [string](& $bT); if ($null -eq $sal) { $sal = '' }   # sin respuesta, [string] da $null en PowerShell 5.1
        if ($sal -ne $par[1]) { $okT = $false; Write-Host ('     {0} -> "{1}"' -f $par[0], $sal) }
    }
    Remove-Item function:Get-NetTeredoConfiguration
    Debe $okT 'Teredo: vuelve al tipo que tenía (y un tipo desconocido usa el deshacer fijo)'
}

$cmdF = $ast.Find({ param($n) $n -is [System.Management.Automation.Language.CommandAst] -and $n.Extent.Text -like "AccCmd 'bcdedit.exe' '/set {current} bootmenupolicy legacy'*" }, $true)
$bF = Bloque-DeshacerDe $cmdF
if (-not $bF) { Falla 'el catálogo no tiene DeshacerDe en el menú F8' }
else {
    $okF = $true
    $base = @('', 'Windows Boot Loader', '-------------------', 'identifier              {current}', 'device                  partition=C:', 'path                    \WINDOWS\system32\winload.efi')
    foreach ($c in @(
            @{ S = ($base + 'bootmenupolicy          Standard'); X = 0; E = '' },
            @{ S = $base; X = 0; E = '/deletevalue {current} bootmenupolicy' },
            @{ S = @(); X = 1; E = '' })) {
        $Script:SalidaBcd = $c.S; $Script:CodigoBcd = $c.X
        function bcdedit.exe { $global:LASTEXITCODE = $Script:CodigoBcd; return $Script:SalidaBcd }
        $sal = [string](& $bF); if ($null -eq $sal) { $sal = '' }
        if ($sal -ne $c.E) { $okF = $false; Write-Host ('     {0} líneas, código {1} -> "{2}"' -f @($c.S).Count, $c.X, $sal) }
    }
    Remove-Item function:bcdedit.exe
    Debe $okF 'menú F8: si bootmenupolicy no estaba escrito, deshacer lo borra; si estaba en Standard o bcdedit falla, el deshacer de siempre'
}

Write-Host '9. Restablecer la red: los DNS fijos vuelven solos y una IP fija se avisa antes'
foreach ($fn in 'Reiniciar-Red', 'Texto-RedFija') {
    $f = $ast.Find({ param($n) $n -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $n.Name -eq $fn }, $true)
    if ($f) { . ([scriptblock]::Create($f.Extent.Text)) } else { Falla ('falta la función ' + $fn) }
}
$Script:Pasos = [System.Collections.ArrayList]::new()
function Correr-Proceso { param([string]$Exe, [string]$Argumentos, [string]$Texto) [void]$Script:Pasos.Add(('PROC {0} {1}' -f $Exe, $Argumentos)); return 0 }
function Set-DnsClientServerAddress { param($InterfaceIndex, $ServerAddresses, $ErrorAction) [void]$Script:Pasos.Add(('DNS {0} {1}' -f $InterfaceIndex, (@($ServerAddresses) -join ','))) }
function Confirmar { param([string]$Mensaje) [void]$Script:Pasos.Add('CONFIRMAR'); return $Script:Respuesta }
function Red-Fija { return @($Script:RedSimulada) }
$Script:LspSimulado = @()
function Winsock-Lsp { return @($Script:LspSimulado) }
$Script:RedSimulada = @(@{ Nombre = 'Ethernet'; Indice = 7; Dns = @('1.1.1.1', '1.0.0.1'); Ips = @() })
$Script:Pasos.Clear(); Reiniciar-Red -Confirmado
$p = @($Script:Pasos)
$iDns = [array]::IndexOf($p, 'DNS 7 1.1.1.1,1.0.0.1'); $iReset = [array]::IndexOf($p, 'PROC netsh.exe int ip reset')
Debe ($iReset -ge 0 -and $iDns -gt $iReset -and $p -notcontains 'CONFIRMAR') 'DNS fijos: se vuelven a poner después de "netsh int ip reset", sin preguntar de más'
$Script:RedSimulada = @(@{ Nombre = 'Ethernet'; Indice = 7; Dns = @(); Ips = @('192.168.0.50/24') })
$Script:Respuesta = $false; $Script:Pasos.Clear(); Reiniciar-Red
$p = @($Script:Pasos)
Debe (($p -contains 'CONFIRMAR') -and @($p | Where-Object { $_ -like 'PROC*' }).Count -eq 0) 'IP fija desde Herramientas: pregunta antes y, si decís que no, no toca nada'
$Script:Pasos.Clear(); Reiniciar-Red -Confirmado
$p = @($Script:Pasos)
Debe (($p -notcontains 'CONFIRMAR') -and ($p -contains 'PROC netsh.exe int ip reset')) 'IP fija desde Solucionar: el aviso ya estuvo en su pregunta'
Debe (@(Texto-RedFija @($Script:RedSimulada)).Count -eq 1 -and [string](Texto-RedFija @($Script:RedSimulada)) -match '192\.168\.0\.50/24') 'el aviso nombra la IP fija para poder anotarla'
$Script:RedSimulada = @(); $Script:Pasos.Clear(); Reiniciar-Red
$p = @($Script:Pasos)
Debe (($p -notcontains 'CONFIRMAR') -and @($p | Where-Object { $_ -like 'DNS*' }).Count -eq 0 -and ($p -contains 'PROC netsh.exe winsock reset')) 'sin nada fijo: igual que siempre, sin preguntas'

# NameServer con los nulos de relleno que deja Windows (así está guardado en una PC real)
foreach ($fn in 'Leer-DnsFijo', 'Restaurar-Dns') {
    $f = $ast.Find({ param($n) $n -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $n.Name -eq $fn }, $true)
    if ($f) { . ([scriptblock]::Create($f.Extent.Text)) } else { Falla ('falta la función ' + $fn) }
}
$nul = [string][char]0
function Get-ItemProperty { param($Path, $Name, $ErrorAction) return [pscustomobject]@{ NameServer = ('8.8.8.8,8.8.4.4' + $nul * 42) } }
$leidos = @(Leer-DnsFijo '{X}' 'Tcpip')
Remove-Item function:Get-ItemProperty
Debe ($leidos.Count -eq 2 -and $leidos[0] -eq '8.8.8.8' -and $leidos[1] -eq '8.8.4.4') 'NameServer con nulos de relleno: se leen las dos direcciones limpias'
# Placa sin IPv6: los DNS IPv4 se vuelven a poner igual (como en Ajustar-Dns)
function Set-DnsClientServerAddress { param($InterfaceIndex, $ServerAddresses, $ErrorAction) if (@($ServerAddresses | Where-Object { [string]$_ -match ':' }).Count) { throw 'IPv6 desactivado (simulado)' }; [void]$Script:Pasos.Add(('DNS {0} {1}' -f $InterfaceIndex, (@($ServerAddresses) -join ','))) }
$Script:RedSimulada = @(@{ Nombre = 'Ethernet'; Indice = 7; Dns = @('1.1.1.1', '2606:4700:4700::1111'); Ips = @() })
$Script:Pasos.Clear(); $Script:Log.Clear(); Reiniciar-Red -Confirmado
Debe ((@($Script:Pasos) -contains 'DNS 7 1.1.1.1') -and -not (@($Script:Log) -match '^ERROR')) 'placa sin IPv6: los DNS IPv4 se vuelven a poner igual'
$tx = [string](Texto-RedFija @(@{ Nombre = 'Ethernet'; Indice = 7; Dns = @(); Ips = @('192.168.0.50/24'); Puerta = @('192.168.0.254') }))
Debe ($tx.Contains('192.168.0.50/24') -and $tx.Contains('192.168.0.254')) 'el aviso de IP fija trae la puerta de enlace, para poder volver a ponerla completa'
# Respaldo de una versión anterior con esos nulos guardados: deshacer vuelve a poner las direcciones limpias
$Script:Dns = [System.Collections.ArrayList]::new()
function Set-DnsClientServerAddress { param($InterfaceIndex, $InterfaceAlias, $ServerAddresses, [switch]$ResetServerAddresses, $ErrorAction) if ($ResetServerAddresses) { [void]$Script:Dns.Add('RESET ' + $InterfaceAlias) } else { [void]$Script:Dns.Add(('SET {0} {1}' -f $InterfaceAlias, (@($ServerAddresses) -join ','))) } }
function Clear-DnsClientCache { }
$r = [pscustomobject]@{ Tipo = 'Dns'; Id = 'DNS|Ethernet'; Interfaz = 'Ethernet'; Direcciones = @('1.1.1.1', ('1.0.0.1' + $nul * 20)); EraDhcp = $false; Direcciones6 = @(('2606:4700:4700::1111' + $nul * 8)) }
$Script:FallosDeshacer.Clear()
Restaurar-Dns $r
Debe ((@($Script:Dns) -join '|') -eq 'RESET Ethernet|SET Ethernet 1.1.1.1,1.0.0.1,2606:4700:4700::1111' -and $Script:FallosDeshacer.Count -eq 0) 'respaldo viejo con nulos: deshacer el DNS vuelve a poner las direcciones limpias'

# Un programa en Winsock (LSP): Herramientas pregunta antes y Solucionar ya lo avisó en su pregunta
$Script:RedSimulada = @(); $Script:LspSimulado = @('nwws2nt.dll')
$Script:Respuesta = $false; $Script:Pasos.Clear(); Reiniciar-Red
$p = @($Script:Pasos)
Debe (($p -contains 'CONFIRMAR') -and @($p | Where-Object { $_ -like 'PROC*' }).Count -eq 0) 'programa en Winsock (LSP) desde Herramientas: pregunta antes y, si decís que no, no toca nada'
$Script:Pasos.Clear(); Reiniciar-Red -Confirmado
$p = @($Script:Pasos)
Debe (($p -notcontains 'CONFIRMAR') -and ($p -contains 'PROC netsh.exe winsock reset')) 'programa en Winsock desde Solucionar: el aviso ya estuvo en su pregunta'
$tl = [string](Texto-RedFija @() @('nwws2nt.dll'))
Debe ($tl.Contains('nwws2nt.dll')) 'el aviso nombra el programa metido en Winsock'
$Script:LspSimulado = @()

Write-Host '10. Lo que no se marca solo (sigue disponible para marcar a mano)'
$txtS = [IO.File]::ReadAllText($Script)
$lin = $txtS -split "`r`n"
$ini = [array]::FindIndex($lin, [Predicate[string]]{ $args[0] -like 'function AccReg*' })
$fin = [array]::FindIndex($lin, [Predicate[string]]{ $args[0] -like 'function Recom-Ajuste*' })
foreach ($fn in 'Coincide-Hw', 'Recom-Ajuste', 'Perfil-Incluye', 'Es-Minimo', 'Seleccion-Asistente', 'Resolver-Excluyentes', 'Es-S0') {
    $f = $ast.Find({ param($n) $n -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $n.Name -eq $fn }, $true)
    if ($f) { . ([scriptblock]::Create($f.Extent.Text)) } else { Falla ('falta la función ' + $fn) }
}
foreach ($v in 'Recom', 'IdsPlanesPropios', 'PlanesRetirados', 'PerfilMinimo') {
    $a = $ast.Find({ param($n) $n -is [System.Management.Automation.Language.AssignmentStatementAst] -and $n.Left.Extent.Text -eq ('$Script:' + $v) }, $true)
    if ($a) { . ([scriptblock]::Create($a.Extent.Text)) }
}
$Script:Build = 26100; $Script:EsWin10 = $false; $Script:S0 = $false
. ([scriptblock]::Create(($lin[$ini..($fin - 1)] -join "`n")))
function Equipo([bool]$Port, [bool]$Ins) { return @{ EsPortatil = $Port; Insider = $Ins; CpuVendor = 'intel'; CpuX3DDual = $false; Gpus = @('nvidia'); Almacenamiento = 'nvme'; RamGB = 16; EnDominio = $false; Vpn = @(); Disp = @{ Bluetooth = @('bt'); Biometric = @('h'); Sensor = @('s') }; CpuHibrido = $false } }
$usb = @($Script:Ajustes | Where-Object { $_.Id -eq 'in-usb-energia' })[0]
$tel = @($Script:Ajustes | Where-Object { $_.Id -eq 'priv-telemetria' })[0]
$resp = @{ uso = 'gaming'; bt = 'si'; imp = 'si'; xbox = 'si'; clips = 'si'; copilot = 'nose'; compartida = 'no'; remoto = 'nose'; vpn = 'no'; ubicacion = 'si'; buscar = 'si' }
$Script:Hw = Equipo $true $false
Debe ((Recom-Ajuste $usb).N -eq 'cond' -and -not (Perfil-Incluye $usb 'gaming') -and -not (Seleccion-Asistente $resp).ContainsKey('in-usb-energia')) 'notebook: "USB sin ahorro de energía" queda condicional y fuera del perfil y del asistente'
Debe ((Recom-Ajuste $tel).N -eq 'si' -and (Perfil-Incluye $tel 'trabajo') -and (Es-Minimo $tel)) 'notebook sin Insider: la telemetría sigue recomendada como siempre'
$Script:Hw = Equipo $false $false
Debe ((Recom-Ajuste $usb).N -eq 'si' -and (Perfil-Incluye $usb 'gaming')) 'escritorio: "USB sin ahorro de energía" sigue recomendado como siempre'
$Script:Hw = Equipo $false $true
Debe ((Recom-Ajuste $tel).N -eq 'no' -and -not (Perfil-Incluye $tel 'trabajo') -and -not (Es-Minimo $tel) -and -not (Seleccion-Asistente $resp).ContainsKey('priv-telemetria')) 'Windows Insider: la telemetría no se recomienda ni entra en perfiles, perfil mínimo ni asistente'

Write-Host '11. Todo el catálogo: aplicar y deshacer deja el registro idéntico'
foreach ($fn in 'Cant', 'Agregar-Coduenio', 'Soltar-Coduenio', 'Duenios-Reg', 'Registros-DeModulo', 'Deshacer-Modulo', 'Convertir-ValorReg', 'Dx-Tiene', 'Unir-Dx', 'Pares-Dx',
        'Ruta-PrefJuego', 'Pref-JuegoPuesta', 'Pref-JuegoNueva', 'Leer-PrefJuego', 'Leer-PrefsJuegos', 'Fijar-PrefJuego', 'Borrar-RegConRespaldo',
        'Leer-ValorReg', 'Revisar-Proxy', 'Ruta-Hosts', 'Revisar-Hosts', 'Falta-Carpeta', 'Revisar-PathWin', 'Lineas-Entorno', 'Corregir-Proxy', 'Corregir-Path', 'Corregir-Hosts',
        'Path-Con', 'Path-AlDeshacer', 'Huella-Bytes', 'Escribir-ArchivoSistema', 'Restaurar-Archivo') {
    $f = $ast.Find({ param($n) $n -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $n.Name -eq $fn }, $true)
    if ($f) { . ([scriptblock]::Create($f.Extent.Text)) } else { Falla ('falta la función ' + $fn) }
}
foreach ($v in 'RutaGpuPref', 'RutaCompat', 'MarcaFso', 'RutaInternet', 'RutasPath', 'MarcaHosts', 'HostsNormales', 'HostsDelicados') {
    $a = $ast.Find({ param($n) $n -is [System.Management.Automation.Language.AssignmentStatementAst] -and $n.Left.Extent.Text -eq ('$Script:' + $v) }, $true)
    if ($a) { . ([scriptblock]::Create($a.Extent.Text)) } else { Falla ('falta $Script:' + $v) }
}
function Nombre-Modulo { param([string]$M) return $M }
function Avisar-CambioModulo { param([string]$Modulo) [void]$Script:Avisos.Add($Modulo) }
$Script:Avisos = [System.Collections.ArrayList]::new()
function Volcar { $l = New-Object 'System.Collections.Generic.List[string]'; foreach ($h in 'HKLM', 'HKCU', 'HKU') { [PruebaReg.Clave]::Volcar($Script:Raiz[$h], $h, $l) }; $l.Sort([StringComparer]::Ordinal); return ($l -join "`n") }
# Registro vacío, con las claves que en Windows siempre existen (el deshacer nunca las borra)
function Vaciar {
    $Script:Raiz = @{ HKLM = (New-Object PruebaReg.Nodo); HKCU = (New-Object PruebaReg.Nodo); HKU = (New-Object PruebaReg.Nodo) }
    foreach ($k in 'HKLM\SOFTWARE\Policies\Microsoft', 'HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion', 'HKLM\SYSTEM\CurrentControlSet\Control', 'HKLM\SYSTEM\CurrentControlSet\Services', 'HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced', 'HKCU\Control Panel', 'HKU\.DEFAULT\Control Panel') { Crear $k }
    Nuevo-Respaldo; $Script:FallosDeshacer.Clear(); $Script:Log.Clear()
}
# Un registro "usado": una parte de los valores ya existe con otro valor, otra solo tiene la clave y el resto no tiene nada
function Sembrar($Acciones) {
    $i = 0
    foreach ($ac in $Acciones) {
        $i++
        if ($i % 3 -eq 1) { continue }
        if ($i % 3 -eq 2) { Crear $ac.Ruta; continue }
        $otro = $(switch ([string]$ac.Tipo) { 'DWord' { 5 } 'QWord' { [long]5 } 'Binary' { , ([byte[]](9, 8, 7)) } default { 'valor de antes' } })
        Poner $ac.Ruta $ac.Nombre $otro $(if ($ac.Tipo) { $ac.Tipo } else { 'DWord' })
    }
}
function Aplicar-Todos($Lista) {
    foreach ($a in $Lista) { foreach ($ac in @($a.Acciones | Where-Object { $_.T -eq 'Reg' })) { Aplicar-Reg -Modulo $a.Id -Ruta $ac.Ruta -Nombre $ac.Nombre -Valor $ac.Valor -Tipo $ac.Tipo -MinBuild ([int]$ac.MinBuild) } }
}
function Ciclo($Lista, [switch]$MismoOrden) {
    Vaciar
    Sembrar @($Lista | ForEach-Object { $_.Acciones } | Where-Object { $_.T -eq 'Reg' })
    $antes = Volcar
    Aplicar-Todos $Lista
    $con = @($Script:Respaldo).Count; $cambio = ((Volcar) -ne $antes)
    $ids = @($Lista | ForEach-Object { $_.Id }); if (-not $MismoOrden) { [array]::Reverse($ids) }
    foreach ($id in $ids) { if (@(Registros-DeModulo $id).Count) { Deshacer-Modulo $id $id } }
    return @{ Igual = ((Volcar) -ceq $antes); Cambios = $con; Cambio = $cambio; Quedan = @($Script:Respaldo).Count; Errores = @($Script:Log | Where-Object { $_ -like 'ERROR*' }).Count }
}
$conReg = @($Script:Ajustes | Where-Object { @($_.Acciones | Where-Object { $_.T -eq 'Reg' }).Count })
$c = Ciclo $conReg
Debe ($c.Igual -and $c.Cambio -and $c.Quedan -eq 0 -and $c.Errores -eq 0) ('{0} ajustes con registro, {1} valores guardados: al deshacer en el orden del rescate todo queda idéntico' -f $conReg.Count, $c.Cambios)

Write-Host '12. Barra de tareas: cada versión de Windows recibe sus valores y vuelve atrás'
$bloqueCat = [scriptblock]::Create(($lin[$ini..($fin - 1)] -join "`n"))
function Catalogo-De([int]$Compil) {
    $Script:Build = $Compil; $Script:EsWin10 = ($Compil -lt 22000)
    . $bloqueCat
    # El nombre del grupo cambia con el idioma: se busca por uno de sus ajustes
    $g = @($Script:Ajustes | Where-Object { $_.Id -eq 'bar-monitores' })[0].Grupo
    return @($Script:Ajustes | Where-Object { $_.Grupo -eq $g })
}
$adv = 'HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'
$espera = @{
    19045 = @{ TaskbarGlomLevel = 2; MMTaskbarGlomLevel = 2; TaskbarSmallIcons = 1; TaskbarBadges = 0; MMTaskbarEnabled = 1; MMTaskbarMode = 2; ShowSecondsInSystemClock = 1; TaskbarAl = $null; TaskbarSd = $null; TaskbarMn = $null; IconSizePreference = $null; TaskbarFlashing = $null }
    22621 = @{ TaskbarGlomLevel = $null; TaskbarAl = 0; TaskbarSmallIcons = $null; TaskbarBadges = 0; TaskbarFlashing = 0; TaskbarSd = 1; TaskbarMn = 0; MMTaskbarMode = 2; IconSizePreference = $null }
    22631 = @{ TaskbarGlomLevel = 2; MMTaskbarGlomLevel = 2; TaskbarAl = 0; TaskbarBadges = 0; TaskbarFlashing = 0; TaskbarSd = 1; TaskbarMn = $null; MMTaskbarEnabled = 1; MMTaskbarMode = 2; ShowSecondsInSystemClock = 1; IconSizePreference = $null }
    26100 = @{ TaskbarGlomLevel = 2; MMTaskbarGlomLevel = 2; TaskbarAl = 0; TaskbarBadges = 0; TaskbarFlashing = 0; TaskbarSd = 1; TaskbarMn = $null; MMTaskbarEnabled = 1; MMTaskbarMode = 2; ShowSecondsInSystemClock = 1; IconSizePreference = 0; TaskbarSmallIcons = $null }
}
foreach ($bd in 19045, 22621, 22631, 26100) {
    $bt = Catalogo-De $bd
    Vaciar; Aplicar-Todos $bt
    $mal = @(foreach ($v in $espera[$bd].Keys) { $t = Leer $adv $v; if ("$t" -ne "$($espera[$bd][$v])") { '{0}={1}' -f $v, $t } })
    $fin2 = $(if ($bd -ge 22631) { (Leer ($adv + '\TaskbarDeveloperSettings') 'TaskbarEndTask') -eq 1 } else { $null -eq (Leer ($adv + '\TaskbarDeveloperSettings') 'TaskbarEndTask') })
    Debe ($mal.Count -eq 0 -and $fin2) ('compilación {0}: {1} ajustes de barra de tareas con los valores que corresponden {2}' -f $bd, $bt.Count, ($mal -join ' '))
    $c1 = Ciclo $bt; $c2 = Ciclo $bt -MismoOrden
    Debe ($c1.Igual -and $c2.Igual -and $c1.Cambio -and ($c1.Quedan + $c2.Quedan) -eq 0) ('compilación {0}: deshacer en cualquier orden deja todo como estaba' -f $bd)
}
[void](Catalogo-De 26100)
$Script:Hw = Equipo $false $false
$gusto = 'ui-izquierda', 'ui-agrupar', 'sis-segundos', 'bar-iconos-chicos', 'bar-insignias', 'bar-destellos', 'bar-monitores', 'bar-escritorio', 'bar-chat'
$auto = Seleccion-Asistente $resp
$solos = @(foreach ($id in $gusto) { $a = @($Script:Ajustes | Where-Object { $_.Id -eq $id })[0]; if ($a -and ($auto.ContainsKey($id) -or (Es-Minimo $a) -or @('gaming', 'trabajo', 'streaming', 'todo', 'produccion', 'dev', 'bateria' | Where-Object { Perfil-Incluye $a $_ }).Count)) { $id } })
Debe ($solos.Count -eq 0) ('las preferencias estéticas de la barra no se marcan solas (asistente, mínimo ni perfiles) {0}' -f ($solos -join ' '))

Write-Host '13. Juegos: placa de video y pantalla completa por .exe'
$exe = 'C:\Juegos\Prueba\juego.exe'
$rg = 'HKCU\' + $Script:RutaGpuPref; $rc = 'HKCU\' + $Script:RutaCompat
Vaciar; Crear 'HKCU\Software\Microsoft'; $antes = Volcar
Fijar-PrefJuego 'gpu' $exe $true; Fijar-PrefJuego 'fso' $exe $true
Debe ((Leer $rg $exe) -eq 'GpuPreference=2;' -and (Leer $rc $exe) -eq '~ DISABLEDXMAXIMIZEDWINDOWEDMODE') 'juego sin nada guardado: se escriben los dos valores de Windows'
$pj = Leer-PrefsJuegos
Debe (@($pj.gpu) -contains $exe -and @($pj.fso) -contains $exe) 'la tarjeta lee el estado de los dos'
Fijar-PrefJuego 'gpu' $exe $false; Fijar-PrefJuego 'fso' $exe $false
Debe ((Volcar) -ceq $antes -and @($Script:Respaldo).Count -eq 0) 'al apagarlos no queda nada: ni valores, ni claves, ni respaldo'
Vaciar; Poner $rg $exe 'SwapEffectUpgradeEnable=1;GpuPreference=1;' 'String'; Poner $rc $exe '~ HIGHDPIAWARE RUNASADMIN' 'String'; Poner $rg 'C:\otro.exe' 'GpuPreference=1;' 'String'; $antes = Volcar
Fijar-PrefJuego 'gpu' $exe $true; Fijar-PrefJuego 'fso' $exe $true
Debe ((Leer $rg $exe) -eq 'SwapEffectUpgradeEnable=1;GpuPreference=2;' -and (Leer $rc $exe) -eq '~ HIGHDPIAWARE RUNASADMIN DISABLEDXMAXIMIZEDWINDOWEDMODE') 'con otras opciones del mismo .exe: se suman sin perderlas'
foreach ($m in @(@($Script:Respaldo) | ForEach-Object { [string]$_.Modulo })) { Deshacer-Modulo $m $m }
Debe ((Volcar) -ceq $antes -and @($Script:Respaldo).Count -eq 0) 'desde Historial o el rescate vuelve exactamente lo que había'
Fijar-PrefJuego 'gpu' $exe $true; Poner $rg $exe 'SwapEffectUpgradeEnable=0;GpuPreference=2;' 'String'; Fijar-PrefJuego 'gpu' $exe $false
Debe ((Leer $rg $exe) -eq 'SwapEffectUpgradeEnable=0;' -and @($Script:Respaldo).Count -eq 0) 'si Windows cambió otra opción después, al apagarlo se saca solo lo nuestro'
Vaciar; Poner $rg $exe 'GpuPreference=2;' 'String'; Poner $rc $exe '~ DISABLEDXMAXIMIZEDWINDOWEDMODE' 'String'; $antes = Volcar
Fijar-PrefJuego 'gpu' $exe $false; Fijar-PrefJuego 'fso' $exe $false
Debe ($null -eq (Leer $rg $exe) -and $null -eq (Leer $rc $exe) -and @($Script:Respaldo).Count -eq 2) 'si ya estaban puestos (a mano o por otro programa) también se pueden quitar, con respaldo'
foreach ($m in @(@($Script:Respaldo) | ForEach-Object { [string]$_.Modulo })) { Deshacer-Modulo $m $m }
Debe ((Volcar) -ceq $antes) 'y al deshacer vuelven a estar puestos'
$Script:Simulacion = $true; $antes = Volcar; Fijar-PrefJuego 'gpu' $exe $false; Fijar-PrefJuego 'fso' 'C:\x.exe' $true; $Script:Simulacion = $false
Debe ((Volcar) -ceq $antes) 'en modo simulación no se escribe nada'

Write-Host '14. Salud: proxy, PATH y archivo hosts'
function Get-NetTCPConnection { param($State, $LocalPort, $ErrorAction) if ($Script:PuertoVivo -eq $LocalPort) { return [pscustomobject]@{ OwningProcess = 4321 } }; throw 'sin resultados' }
function Get-Process { param($Id, $ErrorAction) return [pscustomobject]@{ ProcessName = 'filtro-prueba' } }
$Script:PuertoVivo = 0
Vaciar
Debe (-not (Revisar-Proxy).Activo) 'sin claves de proxy: no hay proxy'
Poner $Script:RutaInternet 'ProxyEnable' 0 'DWord'; Poner $Script:RutaInternet 'ProxyServer' '127.0.0.1:8080' 'String'
Debe (-not (Revisar-Proxy).Activo) 'proxy escrito pero apagado: no cuenta'
Poner $Script:RutaInternet 'ProxyEnable' 1 'DWord'
$x = Revisar-Proxy; $Script:PuertoVivo = 8080; $y = Revisar-Proxy
Debe ($x.Activo -and $x.Local -and -not $x.Escucha -and $y.Escucha -and $y.Programa -eq 'filtro-prueba') 'proxy local: distingue si alguien lo atiende y dice qué programa es'
Poner $Script:RutaInternet 'ProxyServer' 'http=localhost:9000;https=localhost:9000' 'String'; $x = Revisar-Proxy
Poner $Script:RutaInternet 'ProxyServer' 'proxy.empresa.local:3128' 'String'; $y = Revisar-Proxy
Debe ($x.Local -and $y.Activo -and -not $y.Local) 'formato por protocolo y proxy de otro equipo (empresa): bien clasificados'
$antes = Volcar; Corregir-Proxy
Debe ((Leer $Script:RutaInternet 'ProxyEnable') -eq 0 -and (Leer $Script:RutaInternet 'ProxyServer') -eq 'proxy.empresa.local:3128') 'desactivar el proxy no borra su dirección'
Deshacer-Modulo 'entorno-proxy' 'Proxy'
Debe ((Volcar) -ceq $antes -and @($Script:Avisos) -contains 'entorno-proxy') 'al deshacer vuelve a estar activo y se avisa a los programas abiertos'

Vaciar
$rp = 'HKCU\Environment'; $falta1 = Join-Path $env:TEMP 'chauri-no-existe-1'; $falta2 = Join-Path $env:TEMP 'chauri-no-existe-2'
$orig = '%SystemRoot%\system32;' + $falta1 + ';\\servidor\red\bin;relativa\bin;Q:\disco-desconectado;' + $env:windir + ';' + $falta2 + ';'
Poner $rp 'Path' $orig 'ExpandString'; Poner 'HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Environment' 'Path' $env:windir 'ExpandString'
$pa = @(Revisar-PathWin)
Debe ($pa.Count -eq 2 -and $pa[0].Entrada -eq $falta1 -and $pa[1].Entrada -eq $falta2) 'PATH: solo cuentan las que faltan de verdad (no las de red, relativas ni las de un disco desconectado)'
Corregir-Path $pa
Debe ((Leer $rp 'Path') -ceq ('%SystemRoot%\system32;\\servidor\red\bin;relativa\bin;Q:\disco-desconectado;' + $env:windir + ';')) 'PATH: se sacan esas dos y el resto queda igual'
Deshacer-Modulo 'entorno-path' 'PATH'
$b = Obtener-Base $rp; $k = $b.Base.OpenSubKey($b.Sub)
Debe ((Leer $rp 'Path') -ceq $orig -and [string]$k.GetValueKind('Path') -eq 'ExpandString' -and @($Script:Respaldo).Count -eq 0) 'PATH: al deshacer vuelve idéntico, en el mismo orden y sin expandir'
Corregir-Path @(Revisar-PathWin); Poner $rp 'Path' ((Leer $rp 'Path') + 'C:\Programa Nuevo\bin') 'ExpandString'
Deshacer-Modulo 'entorno-path' 'PATH'; $t = @((Leer $rp 'Path') -split ';')
Debe ($t -contains 'C:\Programa Nuevo\bin' -and $t -contains $falta1 -and $t -contains $falta2) 'PATH: si un programa agregó su carpeta después, al deshacer no se pierde'
Vaciar; Poner $rp 'Path' $orig 'ExpandString'
Corregir-Path @(@(Revisar-PathWin)[0]); Corregir-Path @(Revisar-PathWin)
$una = (@($Script:Respaldo).Count -eq 1 -and (Leer $rp 'Path') -notlike '*chauri-no-existe*')
Deshacer-Modulo 'entorno-path' 'PATH'
Debe ($una -and (Leer $rp 'Path') -ceq $orig) 'PATH: dos correcciones seguidas y un solo deshacer: vuelve idéntico'

Vaciar
$Script:HostsPrueba = Join-Path $env:TEMP ('chauri-hosts-{0}.txt' -f $PID)
function Ruta-Hosts { return $Script:HostsPrueba }
$lat = [Text.Encoding]::GetEncoding(28591)
# Con saltos mezclados, una tabulación, una letra acentuada en ANSI y sin salto al final, como puede estar en una PC real
$bytes = $lat.GetBytes("# Copyright (c) 1993-2009 Microsoft Corp.`r`n#`r`n127.0.0.1 localhost`r`n0.0.0.0`tvortex.data.microsoft.com # telemetr" + [char]237 + "a`r`n0.0.0.0 anuncios.ejemplo.com`n192.168.0.20 nas.casa`r`n203.0.113.9 banco.ejemplo.com`r`n192.168.65.254 host.docker.internal")
[IO.File]::WriteAllBytes($Script:HostsPrueba, $bytes)
$igual = { [Convert]::ToBase64String([IO.File]::ReadAllBytes($Script:HostsPrueba)) -ceq [Convert]::ToBase64String($bytes) }
try {
    $h = Revisar-Hosts
    Debe (@($h.Entradas).Count -eq 4 -and $h.Delicadas -eq 1 -and $h.Desvios -eq 1) 'hosts: separa lo normal (localhost, Docker), lo bloqueado, lo de la red local y lo desviado a internet'
    $inf = @(Lineas-Entorno) -join "`n"
    Debe ($inf -match 'RED Y ENTORNO|NETWORK AND ENVIRONMENT' -and $inf -match '\[ ! \] 1 (afectan|affect)' -and $inf -notmatch 'vortex|banco') 'el informe de Salud avisa sin nombrar los sitios (se suele compartir)'
    $dos = @($h.Entradas | Where-Object { $_.Delicada -or $_.Nombres -like 'banco*' } | ForEach-Object { $_.Linea })
    Corregir-Hosts $dos; $h2 = Revisar-Hosts
    Debe (@($h2.Entradas).Count -eq 2 -and $h2.Delicadas -eq 0 -and $h2.Desvios -eq 0) 'hosts: las líneas marcadas quedan en el archivo, sin efecto'
    Deshacer-Modulo 'entorno-hosts' 'hosts'
    Debe ((& $igual) -and @($Script:Respaldo).Count -eq 0) 'hosts: al deshacer vuelve byte por byte'
    Corregir-Hosts @($dos[0]); Corregir-Hosts @($dos[1])
    $uno = (@($Script:Respaldo).Count -eq 1); Deshacer-Modulo 'entorno-hosts' 'hosts'
    Debe ($uno -and (& $igual)) 'hosts: dos correcciones y un solo deshacer: vuelve byte por byte'
    Corregir-Hosts $dos; [IO.File]::AppendAllText($Script:HostsPrueba, "`r`n10.0.0.5 otro.programa", $lat); Deshacer-Modulo 'entorno-hosts' 'hosts'
    Debe ($lat.GetString([IO.File]::ReadAllBytes($Script:HostsPrueba)) -ceq ($lat.GetString($bytes) + "`r`n10.0.0.5 otro.programa")) 'hosts: si otro programa sumó una línea, al deshacer se conserva'
    [IO.File]::WriteAllBytes($Script:HostsPrueba, $bytes); [IO.File]::SetAttributes($Script:HostsPrueba, 'ReadOnly')
    Corregir-Hosts $dos; $sl = (([IO.File]::GetAttributes($Script:HostsPrueba) -band [IO.FileAttributes]::ReadOnly) -ne 0); Deshacer-Modulo 'entorno-hosts' 'hosts'
    Debe ($sl -and (& $igual) -and ([IO.File]::GetAttributes($Script:HostsPrueba) -band [IO.FileAttributes]::ReadOnly)) 'hosts de solo lectura: se corrige, se deshace y sigue siendo de solo lectura'
    [IO.File]::SetAttributes($Script:HostsPrueba, 'Normal'); $tomado = [IO.File]::Open($Script:HostsPrueba, 'Open', 'Read', 'Read')
    try { Corregir-Hosts $dos } finally { $tomado.Close() }
    Debe (@($Script:Respaldo).Count -eq 0 -and (& $igual)) 'hosts en uso: no se cambia nada y no queda un respaldo de algo que no pasó'
    # El respaldo tiene que sobrevivir al ida y vuelta por respaldo.json
    Corregir-Hosts $dos
    $ida = (@($Script:Respaldo) | ConvertTo-Json -Depth 6) | ConvertFrom-Json
    Nuevo-Respaldo; foreach ($r in @($ida)) { [void]$Script:Respaldo.Add($r) }
    Deshacer-Modulo 'entorno-hosts' 'hosts'
    Debe (& $igual) 'hosts: también con el respaldo leído de respaldo.json (el modo rescate)'
} finally { try { [IO.File]::SetAttributes($Script:HostsPrueba, 'Normal'); [IO.File]::Delete($Script:HostsPrueba) } catch { } }

Write-Host ''
if ($Script:Fallas) { Write-Host ('{0} falla(s).' -f $Script:Fallas) -ForegroundColor Red; exit 1 }
Write-Host 'Todo en orden.' -ForegroundColor Green
exit 0
