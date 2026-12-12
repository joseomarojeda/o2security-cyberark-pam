# Paso 9. Instalación del CPM
# Ejecutar en PowerShell como administrador, en O2SECURITYP01.

Get-ChildItem "C:\IDIRA\Central Policy Manager-Rls-v15.2.3" -Recurse | Unblock-File
cd "C:\IDIRA\Central Policy Manager-Rls-v15.2.3\InstallationAutomation"
Set-ExecutionPolicy Bypass -Scope Process -Force
.\CPM_PreInstallation.ps1
# Reiniciar

# Instalación con el asistente: setup.exe del CPM
#   Setup Type: No Policy Manager was previously installed
#   Vault: 192.168.100.31:1858, Use TLS sin marcar
#   Usuario: Administrator

Set-ExecutionPolicy Bypass -Scope Process -Force
.\CPM_Hardening.ps1

# Arranque retrasado y reinicio automático (cada comando en una sola línea)
$svcs = (Get-Service | Where-Object DisplayName -like "*CyberArk*").Name
foreach ($s in $svcs) { sc.exe config $s start= delayed-auto }
foreach ($s in $svcs) { sc.exe failure $s reset= 86400 actions= restart/60000/restart/120000/restart/300000 }

# Verificación
Get-CimInstance Win32_Service | Where-Object DisplayName -like "*CyberArk*" | Select-Object Name, State, StartMode, DelayedAutoStart
