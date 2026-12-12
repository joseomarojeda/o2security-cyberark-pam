# Paso 1. Preparación del servidor del Vault O2SECURITYV01
# Ejecutar en PowerShell como administrador, en el Vault.

Get-NetAdapter

New-NetIPAddress -InterfaceAlias "Ethernet0" -IPAddress 192.168.100.31 -PrefixLength 24 -DefaultGateway 192.168.100.1
Set-DnsClientServerAddress -InterfaceAlias "Ethernet0" -ServerAddresses 192.168.100.30

Set-TimeZone -Id "Central Standard Time (Mexico)"

Enable-NetFirewallRule -Name FPS-ICMP4-ERQ-In

# Hora: en el DC primero
# w32tm /config /reliable:yes /update
# Restart-Service w32time

# Hora: en el Vault
w32tm /config /manualpeerlist:"192.168.100.30" /syncfromflags:manual /update
Restart-Service w32time
w32tm /resync /force

# Reinicio pendiente (los dos deben regresar False)
Test-Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending"
Test-Path "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\PendingFileRenameOperations"

Rename-Computer -NewName "O2SECURITYV01" -Restart

# Verificación (después del reinicio)
# hostname
# Get-NetIPConfiguration
# Get-TimeZone
# Resolve-DnsName o2security.com -Type A
# w32tm /query /status
