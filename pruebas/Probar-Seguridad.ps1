# Prueba la revisión con un Windows imitado. No cambia nada. Uso: pwsh -File pruebas/Probar-Seguridad.ps1
$ErrorActionPreference = 'Stop'
$s = Join-Path (Split-Path $PSScriptRoot) 'Revisar-Seguridad.ps1'
$global:Fallas = 0; $global:W = $null; $env:SystemDrive = 'C:'
function Comprobar($que, $bien) { if ($bien) { "ok     $que" } else { $global:Fallas++; "FALLA  $que" } }
function App($n, $v) { [pscustomobject]@{ DisplayName = $n; DisplayVersion = $v; SystemComponent = 0; ParentKeyName = $null } }
function Nuevo {
    $global:W = @{ Resp = @(); Cambios = @(); Otros = @(); Firewall = 'True'; Ignora = @(); Lua = 1; Rdp = 1; Smb = $false; Bit = 'On'
        St = @{ AMServiceEnabled = $true; AMRunningMode = 'Normal'; RealTimeProtectionEnabled = $true; AntivirusSignatureAge = 0; AntivirusSignatureLastUpdated = 'hoy'; IsTamperProtected = $true }
        Pref = @{ DisableRealtimeMonitoring = $false; DisableBehaviorMonitoring = $false; DisableIOAVProtection = $false; DisableScriptScanning = $false; MAPSReporting = [byte]2; SubmitSamplesConsent = [byte]1; PUAProtection = [byte]1; EnableNetworkProtection = [byte]1; ExclusionPath = $null }
        Apps = @((App 'Google Chrome' '140.1')) }
}
function Join-Path { param([Parameter(Position = 0)]$Path, [Parameter(Position = 1)]$ChildPath) "$Path/$ChildPath" }
function Read-Host($t) { if ($t -like '*Escriba S*') { $W.Pregunto = $true; $W.Resp } }
function Start-Transcript { param($Path, [switch]$Force) }; function Stop-Transcript { }
function New-Item { param($ItemType, $Path, [switch]$Force) }
function Get-MpComputerStatus { if (-not $W.St) { throw 'no hay' }; [pscustomobject]$W.St }
function Get-MpPreference { [pscustomobject]$W.Pref }
function Set-MpPreference { foreach ($i in 0..($args.Count / 2 - 1)) { $n = $args[2 * $i].Trim('-', ':'); $W.Cambios += $n; if ($W.Ignora -notcontains $n) { $W.Pref[$n] = $args[2 * $i + 1] } } }
function Update-MpSignature { $W.Cambios += 'definiciones' }
function Get-CimInstance { param($Namespace, $ClassName) if ($ClassName -eq 'AntiVirusProduct') { $W.Otros } }
function Get-NetFirewallProfile { param($PolicyStore) [pscustomobject]@{ Name = 'Public'; Enabled = $W.Firewall } }
function Get-SmbServerConfiguration { @{ EnableSMB1Protocol = $W.Smb } }
function Get-BitLockerVolume { param($MountPoint) if ($W.Bit -eq 'x') { throw 'no' }; @{ ProtectionStatus = $W.Bit } }
function Get-ItemProperty { param([Parameter(Position = 0)]$Path)
    if ("$Path" -like '*Policies*') { return @{ EnableLUA = $W.Lua } }; if ("$Path" -like '*Terminal*') { return @{ fDenyTSConnections = $W.Rdp } }; $W.Apps }
function Correr([switch]$Aplicar) { (& $s -Aplicar:$Aplicar *>&1 | Out-String -Width 500) }

Nuevo; $r = Correr
Comprobar 'PC sana: sin hallazgos ni cambios' ($r -like '*No se encontraron problemas*' -and -not $W.Cambios -and $r -notlike '*NO SE PUDO*')
Nuevo; $W.Pref.PUAProtection = [byte]0; $W.Pref.EnableNetworkProtection = [byte]2; $r = Correr
Comprobar 'Revisar informa y no cambia' ($r -like '*Apagado: Bloquear programas no deseados*' -and $r -like '*Apagado: Bloquear sitios*' -and -not $W.Cambios -and -not $W.Pregunto)
$W.Resp = ''; $r = Correr -Aplicar
Comprobar 'Aplicar pregunta; ENTER no cambia ajustes' ($W.Pregunto -and $W.Pref.PUAProtection -eq 0)
$W.Resp = 's'; $r = Correr -Aplicar
Comprobar 'Con S cambia solo lo que falta' ($W.Pref.PUAProtection -eq 1 -and $W.Pref.EnableNetworkProtection -eq 1 -and $W.Cambios -notcontains 'MAPSReporting' -and $r -like '*activados y comprobados*')
Nuevo; $W.Pref.PUAProtection = [byte]0; $W.Ignora = , 'PUAProtection'; $W.Resp = 's'; $r = Correr -Aplicar
Comprobar 'Si Windows ignora el cambio, lo dice' ($r -like '*Windows no dejó activar*' -and $r -notlike '*activados y comprobados*')
Nuevo; $W.Pref.SubmitSamplesConsent = [byte]3; $r = Correr
Comprobar 'Respeta un ajuste más estricto' ($r -like '*No se encontraron problemas*')
Nuevo; $W.St.RealTimeProtectionEnabled = $false; $W.St.AntivirusSignatureAge = 20; $W.St.IsTamperProtected = $false; $W.Pref.ExclusionPath = 'C:\'; $r = Correr
Comprobar 'Antivirus apagado, viejo, alterable y con exclusión' ($r -like '*tiempo real está apagada*' -and $r -like '*están viejas*' -and $r -like '*alteraciones está apagada*' -and $r -like '*no revisa: C:\*')
Nuevo; $W.St.AMRunningMode = 'Not running'; $W.Pref.PUAProtection = [byte]0; $W.Resp = 's'
$W.Otros = @(@{ displayName = 'Otro AV'; productState = 266240 }); $r = Correr -Aplicar
Comprobar 'Con otro antivirus al día no toca nada' ($r -like '*Otro AV está activo*' -and -not $W.Cambios)
$W.Otros = @(@{ displayName = 'Vencido'; productState = 262144 }); $r1 = Correr; $W.Otros = @(@{ displayName = 'Viejo'; productState = 266256 }); $r2 = Correr
Comprobar 'Otro antivirus apagado o desactualizado' ($r1 -like '*Vencido está apagado*' -and $r2 -like '*Viejo está desactualizado*')
Nuevo; $W.St = $null; $r = Correr; Comprobar 'Sin antivirus: urgente' ($r -like '*No se encontró un antivirus activo*')
Nuevo; $W.Firewall = 'False'; $W.Lua = 0; $W.Rdp = 0; $W.Smb = $true; $W.Bit = 'Off'; $r = Correr
Comprobar 'Windows: las cinco protecciones' ($r -like '*firewall está apagado*' -and $r -like '*UAC apagado*' -and $r -like '*remoto está encendido*' -and $r -like '*SMB 1 está encendido*' -and $r -like '*no está cifrado*')
Nuevo; $W.Bit = 'x'; $r = Correr; Comprobar 'Lo que no se pudo revisar no cuenta como bien' ($r -like '*No se pudieron revisar 1 punto*')

$malas = @(@('Adobe Flash Player 32 NPAPI', '32.0'), @('QuickTime 7', '7.7'), @('Microsoft Silverlight', '5.1'), @('Adobe Reader XI (11.0.10)', '11.0'), @('Java 7 Update 80', '7.0.800'), @('Python 2.7.18 (64-bit)', '2.7'), @('Microsoft Office Home and Business 2019 - es-es', '16.0'), @('Microsoft Office Professional Plus 2021 - es-es', '16.0'), @('WinRAR 7.12 (64-bit)', '7.12.0'), @('7-Zip 26.01 (x64)', '26.01'), @('7-Zip 24.09 (x64 edition)', '24.09.00.0'))
$buenas = @(@('Microsoft 365 - es-es', '16.0'), @('Microsoft Office Home 2024 - es-es', '16.0'), @('Adobe Acrobat Reader (64-bit)', '25.1'), @('Java 8 Update 471', '8.0.4710'), @('Python 3.13.1 (64-bit)', '3.13'), @('WinRAR 7.13 (64-bit)', '7.13.0'), @('7-Zip 26.02 (x64)', '26.02'), @('Microsoft Visual C++ 2010 x64', '10.0'), @('Microsoft Project Zomboid', '1'))
foreach ($m in $malas) { Nuevo; $W.Apps = @((App @m)); $r = Correr; Comprobar "Detecta $($m[0])" ($r -like '*Alternativa:*') }
foreach ($b in $buenas) { Nuevo; $W.Apps = @((App @b)); $r = Correr; Comprobar "Deja pasar $($b[0])" ($r -like '*No se encontraron problemas*') }
Nuevo; $W.Apps = @(); $r = Correr; Comprobar 'Lista de programas vacía no cuenta como bien' ($r -like '*no se pudo leer la lista*')
"`nFallas: $global:Fallas"; exit $global:Fallas
