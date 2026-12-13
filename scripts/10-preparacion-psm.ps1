# Paso 10. Preparación del servidor del PSM O2SECURITYPS01
# Ejecutar en PowerShell como administrador.

New-NetIPAddress -InterfaceAlias "Ethernet0" -IPAddress 192.168.100.33 -PrefixLength 24 -DefaultGateway 192.168.100.1
Set-DnsClientServerAddress -InterfaceAlias "Ethernet0" -ServerAddresses 192.168.100.30
Set-TimeZone -Id "Central Standard Time (Mexico)"
Enable-NetFirewallRule -Name FPS-ICMP4-ERQ-In

Add-Computer -DomainName "o2security.com" -NewName "O2SECURITYPS01" -OUPath "OU=Servidores,OU=IDIRA,DC=o2security,DC=com" -Credential O2SECURITY\Administrator -Restart

# Con O2SECURITY\Administrator
Add-LocalGroupMember -Group "Administrators" -Member "O2SECURITY\CyberArk_Admins"

# A partir de aquí, con sesión de O2SECURITY\cyberark.admin
whoami /groups | findstr /i "CyberArk_Admins"

Start-Process C:\IDIRA\dotnet-runtime-8.0.34-win-x64.exe -ArgumentList "/install /quiet /norestart" -Wait
Start-Process C:\IDIRA\dotnet-runtime-8.0.34-win-x86.exe -ArgumentList "/install /quiet /norestart" -Wait
Start-Process C:\IDIRA\VC_redist.x86.exe -ArgumentList "/install /quiet /norestart" -Wait
Start-Process C:\IDIRA\VC_redist.x64.exe -ArgumentList "/install /quiet /norestart" -Wait
Get-ChildItem "C:\IDIRA" -Recurse | Unblock-File

# Verificación (ventana nueva)
dotnet --list-runtimes
Test-NetConnection 192.168.100.31 -Port 1858
Test-NetConnection O2SECURITYP01.o2security.com -Port 443
