# Paso 6. Preparación del servidor del PVWA O2SECURITYP01
# Ejecutar en PowerShell como administrador, en el servidor del PVWA.

New-NetIPAddress -InterfaceAlias "Ethernet0" -IPAddress 192.168.100.32 -PrefixLength 24 -DefaultGateway 192.168.100.1
Set-DnsClientServerAddress -InterfaceAlias "Ethernet0" -ServerAddresses 192.168.100.30
Set-TimeZone -Id "Central Standard Time (Mexico)"
Enable-NetFirewallRule -Name FPS-ICMP4-ERQ-In

# Reinicio pendiente (los dos deben regresar False)
Test-Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending"
Test-Path "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\PendingFileRenameOperations"

Get-Date

Add-Computer -DomainName "o2security.com" -NewName "O2SECURITYP01" -OUPath "OU=Servidores,OU=IDIRA,DC=o2security,DC=com" -Credential O2SECURITY\Administrator -Restart

# Si la cuenta quedó en Computers, en el DC:
# Get-ADComputer O2SECURITYP01 | Move-ADObject -TargetPath "OU=Servidores,OU=IDIRA,DC=o2security,DC=com"

# Verificación
# hostname
# (Get-CimInstance Win32_ComputerSystem).Domain
# w32tm /query /source
# Test-NetConnection 192.168.100.31 -Port 1858
