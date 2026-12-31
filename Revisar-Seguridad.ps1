#Requires -Version 5.1
#Requires -RunAsAdministrator
<#
    Revisar-Seguridad.ps1
    Sin opciones : solo revisa. No cambia nada.
    -Aplicar     : muestra los ajustes recomendados del antivirus de Windows, pregunta y los activa.
    Nunca desinstala programas, ni apaga protecciones, ni borra exclusiones.
#>
param([switch]$Aplicar)
$Version = '0.1.0'
$ErrorActionPreference = 'Stop'

$hallazgos = [System.Collections.Generic.List[object]]::new()
function Paso($t) { Write-Host "`n=== $t ===" -ForegroundColor Cyan }
function Ok($t)   { Write-Host "  [BIEN] $t" -ForegroundColor Green }
function Nota($t) { Write-Host "  [NO SE PUDO REVISAR] $t" -ForegroundColor DarkYellow; $script:sinRevisar++ }
function Mal([string]$Nivel, [string]$Que, [string]$Hacer) {
    Write-Host "  [$Nivel] $Que" -ForegroundColor $(if ($Nivel -eq 'URGENTE') { 'Red' } else { 'Yellow' })
    Write-Host "      Qué hacer: $Hacer"
    $hallazgos.Add([pscustomobject]@{ Nivel = $Nivel; Que = $Que; Hacer = $Hacer })
}
$sinRevisar = 0

$carpeta = Join-Path ([Environment]::GetFolderPath('Desktop')) 'Registro seguridad'
$null = New-Item -ItemType Directory -Path $carpeta -Force
$log = Join-Path $carpeta ('Seguridad_{0}.txt' -f (Get-Date -Format 'yyyy-MM-dd_HH-mm'))
$null = Start-Transcript -Path $log -Force
Write-Host "`nREVISIÓN DE SEGURIDAD" -ForegroundColor White
if (-not $Aplicar) { Write-Host 'Solo revisa. No cambia nada.' }
Write-Host "Versión $Version. Las nuevas salen en github.com/ricardovargasa2788/revisar-seguridad/releases"

# ---------------------------------------------------------------- 1. Antivirus
Paso '1/4 Antivirus'
$usaWindows = $false
try {
    $st = Get-MpComputerStatus
    $usaWindows = $st.AMServiceEnabled -and $st.AMRunningMode -eq 'Normal'
} catch { $st = $null }
$otros = @()
try { $otros = @(Get-CimInstance -Namespace 'root/SecurityCenter2' -ClassName AntiVirusProduct | Where-Object { $_.displayName -notmatch 'Windows Defender|Microsoft Defender' }) } catch { }

if ($usaWindows) {
    if ($st.RealTimeProtectionEnabled) { Ok 'El antivirus de Windows está protegiendo.' }
    else { Mal 'URGENTE' 'La protección en tiempo real está apagada.' 'Seguridad de Windows > Protección contra virus y amenazas > Administrar la configuración.' }
    if ($st.AntivirusSignatureAge -le 3) { Ok "Está al día. Última actualización: $($st.AntivirusSignatureLastUpdated)." }
    else { Mal 'URGENTE' 'Las definiciones del antivirus están viejas.' 'Conecte la PC a internet y use APLICAR RECOMENDACIONES.' }
    if ($st.IsTamperProtected) { Ok 'La protección contra alteraciones está activa.' }
    else { Mal 'IMPORTANTE' 'La protección contra alteraciones está apagada. Impide que un virus desactive el antivirus.' 'Actívela a mano: Seguridad de Windows > Protección contra virus y amenazas > Administrar la configuración.' }
} elseif ($otros.Count) {
    foreach ($o in $otros) {
        # Windows guarda el estado en bits: 0x1000 = encendido, 0x10 = desactualizado.
        $n = $o.displayName; $e = [int]$o.productState
        if (-not ($e -band 0x1000)) { Mal 'URGENTE' "Según Windows, $n está apagado." "Abra $n y revise si venció. Si ya no lo paga, desinstálelo: Windows activa el suyo." }
        elseif ($e -band 0x10)      { Mal 'URGENTE' "Según Windows, $n está desactualizado." "Abra $n y actualícelo." }
        else { Ok "$n está activo y al día, según Windows." }
    }
} else { Mal 'URGENTE' 'No se encontró un antivirus activo.' 'Abra Seguridad de Windows y active la protección contra virus.' }

# ---------------------------------------------------------------- 2. Ajustes del antivirus
Paso '2/4 Ajustes recomendados del antivirus'
$ajustes = @(
    @{ N = 'DisableRealtimeMonitoring'; Quiero = $false; Que = 'Revisar los archivos en el momento en que se abren' }
    @{ N = 'DisableBehaviorMonitoring'; Quiero = $false; Que = 'Detectar programas por cómo se comportan' }
    @{ N = 'DisableIOAVProtection';     Quiero = $false; Que = 'Revisar las descargas y los adjuntos' }
    @{ N = 'DisableScriptScanning';     Quiero = $false; Que = 'Revisar los scripts' }
    @{ N = 'MAPSReporting';             Quiero = 2; Que = 'Consultar a Microsoft en línea para detectar amenazas nuevas (envía datos de lo que detecta)' }
    @{ N = 'SubmitSamplesConsent';      Quiero = 1; Vale = 1, 3; Que = 'Enviar a Microsoft muestras sospechosas que normalmente no tienen datos personales' }
    @{ N = 'PUAProtection';             Quiero = 1; Que = 'Bloquear programas no deseados, como barras y publicidad' }
    @{ N = 'EnableNetworkProtection';   Quiero = 1; Que = 'Bloquear sitios peligrosos en todos los programas' }
)
function Pendientes {
    $p = Get-MpPreference
    foreach ($a in $ajustes) { if ($p.($a.N) -notin @($(if ($a.Vale) { $a.Vale } else { $a.Quiero }))) { $a } }
}
if (-not $usaWindows) { Write-Host '  Se omite: usa otro antivirus o el de Windows no está activo.' }
else {
    try {
        $faltan = @(Pendientes)
        if (-not $faltan.Count) { Ok 'Todos los ajustes recomendados están activos.' }
        elseif (-not $Aplicar) { foreach ($a in $faltan) { Mal 'IMPORTANTE' "Apagado: $($a.Que)." 'Use APLICAR RECOMENDACIONES.' } }
        else {
            Write-Host '  Se activaría:'
            foreach ($a in $faltan) { Write-Host "    - $($a.Que)" }
            if ((Read-Host "`n  Escriba S para activarlo (ENTER = no cambiar nada)") -match '^\s*[sS]') {
                $antes = Get-MpPreference
                foreach ($a in $faltan) {
                    Write-Host "    $($a.N): antes $($antes.($a.N)), ahora $($a.Quiero)"    # queda en el registro
                    $x = @{ $a.N = $a.Quiero }
                    try { Set-MpPreference @x } catch { Write-Host "    No aceptó el cambio: $($_.Exception.Message)" -ForegroundColor Yellow }
                }
                # Se vuelve a leer: Windows puede ignorar un cambio sin decirlo.
                $quedan = @(Pendientes)
                foreach ($a in $quedan) { Mal 'IMPORTANTE' "Windows no dejó activar: $($a.Que)." 'Puede que su edición no lo tenga o que lo administre una empresa.' }
                if (-not $quedan.Count) { Ok 'Ajustes activados y comprobados.' }
            } else { Write-Host '  No se cambió nada.' }
        }
        $pref = Get-MpPreference
        # Una exclusión es un lugar que el antivirus no revisa. Los virus las agregan para esconderse.
        $ex = @($pref.ExclusionPath) + @($pref.ExclusionExtension) + @($pref.ExclusionProcess) + @($pref.ExclusionIpAddress) | Where-Object { $_ }
        if ($ex) { Mal 'IMPORTANTE' "El antivirus no revisa: $($ex -join '; ')." 'Si no lo puso usted, quítelo: Seguridad de Windows > Protección contra virus y amenazas > Administrar la configuración > Exclusiones.' }
        else { Ok 'El antivirus no tiene exclusiones.' }
    } catch { Nota "los ajustes del antivirus: $($_.Exception.Message)" }
}
if ($Aplicar -and $usaWindows) {
    try { Write-Host '  Actualizando definiciones...'; Update-MpSignature; Ok 'Definiciones actualizadas.' }
    catch { Mal 'IMPORTANTE' 'No se pudieron actualizar las definiciones.' 'Revise su internet y vuelva a intentar.' }
}

# ---------------------------------------------------------------- 3. Windows
Paso '3/4 Protecciones de Windows'
try {
    $fw = @(); try { $fw = @(Get-CimInstance -Namespace 'root/SecurityCenter2' -ClassName FirewallProduct) } catch { }
    $ap = @(Get-NetFirewallProfile -PolicyStore ActiveStore | Where-Object { "$($_.Enabled)" -ne 'True' })
    if (-not $ap.Count) { Ok 'El firewall de Windows está activo.' }
    elseif ($fw.Count) { Ok "El firewall lo maneja $($fw[0].displayName)." }
    else { Mal 'URGENTE' "El firewall está apagado en: $($ap.Name -join ', ')." 'Seguridad de Windows > Firewall y protección de red. Actívelo en las tres redes.' }
} catch { Nota "el firewall: $($_.Exception.Message)" }
try {
    if ((Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System').EnableLUA -eq 0) { Mal 'URGENTE' 'Windows no pide permiso antes de cambios importantes (UAC apagado).' 'Busque "Cambiar configuración de Control de cuentas de usuario" y suba la barra al nivel recomendado.' }
    else { Ok 'Windows pide permiso antes de cambios importantes.' }
} catch { Nota "el control de cuentas: $($_.Exception.Message)" }
try {
    if ((Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server').fDenyTSConnections -eq 0) { Mal 'IMPORTANTE' 'El Escritorio remoto está encendido.' 'Si no lo usa, apáguelo en Configuración > Sistema > Escritorio remoto.' }
    else { Ok 'El Escritorio remoto está apagado.' }
} catch { Nota "el Escritorio remoto: $($_.Exception.Message)" }
try {
    if ((Get-SmbServerConfiguration).EnableSMB1Protocol) { Mal 'IMPORTANTE' 'SMB 1 está encendido. Es una forma vieja e insegura de compartir archivos.' 'Desactívelo en "Activar o desactivar las características de Windows". Un disco de red o impresora muy vieja podría dejar de funcionar.' }
    else { Ok 'SMB 1 está apagado.' }
} catch { Nota "SMB 1: $($_.Exception.Message)" }
try {
    $v = Get-BitLockerVolume -MountPoint $env:SystemDrive
    if ("$($v.ProtectionStatus)" -eq 'On') { Ok 'El disco de Windows está cifrado. Confirme que tiene su clave: https://aka.ms/myrecoverykey' }
    else { Mal 'CONSEJO' 'El disco de Windows no está cifrado. Si roban la PC, podrían leer sus archivos.' 'Configuración > Privacidad y seguridad > Cifrado del dispositivo. Antes, guarde la clave de recuperación: sin ella puede perder sus archivos.' }
} catch { Nota 'el cifrado del disco.' }

# ---------------------------------------------------------------- 4. Programas
Paso '4/4 Programas de riesgo'
try {
    $lista = Import-PowerShellDataFile -LiteralPath (Join-Path $PSScriptRoot 'apps-de-riesgo.psd1')
    $claves = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*', 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*', 'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*'
    $apps = @(Get-ItemProperty -Path $claves -ErrorAction SilentlyContinue | Where-Object { $_.DisplayName -and $_.SystemComponent -ne 1 -and -not $_.ParentKeyName } | Sort-Object DisplayName, DisplayVersion -Unique)
    if (-not $apps.Count) { throw 'no se pudo leer la lista de programas' }
    $antes = $hallazgos.Count
    foreach ($a in $apps) {
        foreach ($r in $lista.Programas) {
            if ($a.DisplayName -notmatch $r.Nombre) { continue }
            if ($r.Minima) {
                $tiene = $null
                if ("$($a.DisplayVersion)" -notmatch '^\d+(\.\d+){1,3}' -or -not [version]::TryParse($Matches[0], [ref]$tiene)) { Nota "la versión de $($a.DisplayName)."; continue }
                if ($tiene -ge [version]$r.Minima) { continue }
            }
            Mal 'IMPORTANTE' "$($a.DisplayName) $($a.DisplayVersion): $($r.Motivo)" "$($r.Accion). Alternativa: $($r.Alternativa)."
        }
    }
    if ($hallazgos.Count -eq $antes) { Ok "Ninguno de sus $($apps.Count) programas está en la lista de riesgo." }
    Write-Host "  La lista es corta y se revisó el $($lista.Revisada). No detecta todas las fallas que existen."
} catch { Nota "los programas: $($_.Exception.Message)" }
$wg = Get-Command winget.exe -ErrorAction SilentlyContinue
if ($wg) {
    Write-Host "`n  Programas con actualización disponible, según winget:"
    & $wg.Source upgrade --accept-source-agreements --disable-interactivity | Out-Host
    Write-Host '  Para actualizarlos: https://github.com/ricardovargasa2788/actualizar-equipos'
}

# ---------------------------------------------------------------- Resumen
Write-Host "`n==================== RESUMEN ====================" -ForegroundColor White
$orden = 'URGENTE', 'IMPORTANTE', 'CONSEJO'
foreach ($h in ($hallazgos | Sort-Object { $orden.IndexOf($_.Nivel) })) { Write-Host "- [$($h.Nivel)] $($h.Que)`n      $($h.Hacer)" }
if (-not $hallazgos.Count) { Write-Host 'No se encontraron problemas en lo que se revisó.' -ForegroundColor Green }
if ($sinRevisar) { Write-Host "No se pudieron revisar $sinRevisar punto(s). Vea arriba cuáles." -ForegroundColor Yellow }
Write-Host 'Esta revisión ayuda, pero no garantiza que la PC esté libre de virus o fallas.'
Write-Host "`nRegistro: $log"
$null = Stop-Transcript
$null = Read-Host "`nPresione ENTER para cerrar"
