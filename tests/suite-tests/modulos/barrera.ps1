# Barrera de las copias de prueba. Comun-Suite.ps1 la pone al principio de cada copia, antes que el resto del script: lo que
# cambiaría Windows no se hace y queda anotado en efectos.log.
# Son alias constantes, no funciones: los comandos de tareas, red, DNS y Defender son funciones de un módulo, y cuando ese módulo
# se carga (Windows lo hace solo) reemplaza a cualquier función del mismo nombre. El alias se resuelve antes y no se puede pisar.
function Med-Bloqueado { param([string]$N) try { [IO.File]::AppendAllText((Join-Path $env:MED_DIR 'efectos.log'), ('{0:HH:mm:ss.fff} BLOQUEADO {1}' -f (Get-Date), $N) + "`r`n") } catch { } }
foreach ($n in 'Register-ScheduledTask', 'Set-ScheduledTask', 'Unregister-ScheduledTask', 'Start-ScheduledTask', 'Stop-ScheduledTask', 'Enable-ScheduledTask', 'Disable-ScheduledTask',
    'New-Service', 'Set-Service', 'Start-Service', 'Stop-Service', 'Restart-Service', 'Set-ItemProperty', 'New-ItemProperty', 'Remove-ItemProperty', 'Set-Acl', 'Stop-Process',
    'Checkpoint-Computer', 'Enable-ComputerRestore', 'Disable-ComputerRestore', 'Restart-Computer', 'Stop-Computer', 'Clear-RecycleBin', 'Remove-CimInstance', 'Set-CimInstance',
    'Set-NetAdapterAdvancedProperty', 'Set-NetAdapterPowerManagement', 'Enable-NetAdapterPowerManagement', 'Disable-NetAdapterPowerManagement', 'Set-DnsClientServerAddress', 'Clear-DnsClientCache',
    'Add-AppxPackage', 'Remove-AppxPackage', 'Remove-AppxProvisionedPackage', 'Set-MpPreference', 'Add-MpPreference', 'Remove-MpPreference') {
    Set-Item -Path ('function:script:Barrera-{0}' -f $n) -Value ([scriptblock]::Create("Med-Bloqueado '$n'"))
    Set-Alias -Name $n -Value ('Barrera-' + $n) -Option Constant, AllScope -Scope Script
}
# Los programas de Windows con los que la app cambia planes de energía, tareas, servicios, arranque y red: las consultas pasan, y todo lo
# demás se anota y no se hace.
$Script:BarreraConsulta = @{ 'powercfg' = '^[-/](getactivescheme|list|l|qh?|query|batteryreport|requests|a|lastwake|waketimers|devicequery|aliases)\b'; 'schtasks' = '^[-/]query\b'; 'sc' = '^(query|queryex|qc|qfailure)\b'
    'reg' = '^(query|export)\b'; 'netsh' = '\bshow\b'; 'bcdedit' = '^/enum\b'; 'fsutil' = '\bquery\b' }
foreach ($n in 'powercfg', 'powercfg.exe', 'schtasks', 'schtasks.exe', 'sc.exe', 'reg', 'reg.exe', 'netsh', 'netsh.exe', 'bcdedit', 'bcdedit.exe', 'fsutil', 'fsutil.exe') {
    Set-Item -Path ('function:script:Barrera-{0}' -f $n) -Value ([scriptblock]::Create(("if ((`$args -join ' ') -match `$Script:BarreraConsulta['{0}']) {{ & (Join-Path ([Environment]::SystemDirectory) '{0}.exe') @args; return }}; Med-Bloqueado ('{0} ' + (`$args -join ' ')); `$global:LASTEXITCODE = 0" -f ($n -replace '\.exe$', ''))))
    Set-Alias -Name $n -Value ('Barrera-' + $n) -Option Constant, AllScope -Scope Script
}
# Y las funciones de la app que cambian algo sin pasar por un comando: la que borra la carpeta de tareas (por COM) y la que cambia el formato
# del audio. El script las define después, pero el alias se resuelve antes.
foreach ($n in 'Quitar-CarpetaTareasVacia', 'Escribir-FormatoAudio') {
    Set-Item -Path ('function:script:Barrera-{0}' -f $n) -Value ([scriptblock]::Create("Med-Bloqueado '$n'"))
    Set-Alias -Name $n -Value ('Barrera-' + $n) -Option Constant, AllScope -Scope Script
}
