# Paso 2. Registro DNS, archivo hosts y prerrequisitos del Vault
# Ejecutar en PowerShell como administrador.

# --- En el DC ---
# Add-DnsServerResourceRecordA -ZoneName "o2security.com" -Name "O2SECURITYV01" -IPv4Address 192.168.100.31 -CreatePtr

# --- En el Vault ---
Add-Content -Path C:\Windows\System32\drivers\etc\hosts -Value "192.168.100.30    O2SECURITYDC01.o2security.com    O2SECURITYDC01"

New-Item -ItemType Directory -Path "C:\IDIRA\License" -Force
# Copiar License.xml a C:\IDIRA\License
Get-ChildItem "C:\IDIRA" -Recurse | Unblock-File

cd C:\IDIRA
Start-Process .\VC_redist.x86.exe -ArgumentList "/install /quiet /norestart" -Wait -PassThru | Select-Object ExitCode
Start-Process .\VC_redist.x64.exe -ArgumentList "/install /quiet /norestart" -Wait -PassThru | Select-Object ExitCode

# Verificación
Get-ItemProperty HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*, HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\* | Where-Object DisplayName -like "*Visual C++*" | Select-Object DisplayName, DisplayVersion
(Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\NET Framework Setup\NDP\v4\Full").Release
Resolve-DnsName O2SECURITYV01.o2security.com
Resolve-DnsName 192.168.100.31
Get-Content C:\Windows\System32\drivers\etc\hosts -Tail 3
