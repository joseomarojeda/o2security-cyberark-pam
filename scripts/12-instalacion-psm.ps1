# Paso 12. Instalación del PSM
# Ejecutar en PowerShell como administrador, en O2SECURITYPS01, con O2SECURITY\cyberark.admin.

$pkg = "C:\Users\Administrator\Desktop\Privileged Access Manager Self-Hosted-15.2\Privileged Session Manager (PSM)\Privileged Session Manager-Rls-v15.2.2.45"

# Desbloquear el paquete antes de cualquier cosa (hallazgo #16)
Get-ChildItem $pkg -Recurse -File | Unblock-File

# Prerrequisitos (cuando pida reiniciar, contestar con Enter; hallazgo #14)
cd "$pkg\InstallationAutomation"
Set-ExecutionPolicy Bypass -Scope Process -Force
.\Execute-Stage.ps1 "$pkg\InstallationAutomation\Prerequisites\PrerequisitesConfig.xml"

# No instalar Visual C++ por adelantado: el instalador pone los suyos (hallazgo #15)
Get-ItemProperty HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*, HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\* | Where-Object DisplayName -like "*Visual C++*" | Select-Object DisplayName, DisplayVersion

# Instalación con el asistente: setup.exe como administrador
#   Vault: 192.168.100.31:1858, usuario Administrator, TLS sin marcar
#   API Gateway: HTTPS, host O2SECURITYP01.o2security.com
#   PKI, SAML y ticketing sin marcar
#   Hardening marcado
#   Reiniciar al terminar

# Solo si se queda en "Installing service..." (hallazgo #16)
# powershell.exe -ExecutionPolicy Bypass -File "$pkg\InstallationAutomation\Installation\PSMEnvironmentVariables.ps1" "CyberArk Privileged Session Manager" "OPENSSL_CONF=C:\Program Files (x86)\CyberArk\PSM\Components\openssl32.cnf,OPENSSL_MODULES=C:\Program Files (x86)\CyberArk\PSM\Components\ossl-modules32"
# (Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Services\CyberArk Privileged Session Manager").Environment
# Stop-Process -Id <Id del powershell atorado> -Force

# Arranque retrasado y reinicio automático
sc.exe config "CyberArk Privileged Session Manager" start= delayed-auto
sc.exe failure "CyberArk Privileged Session Manager" reset= 86400 actions= restart/60000/restart/60000/restart/60000

# Verificación
Get-Service "CyberArk Privileged Session Manager" | Select-Object Name, Status, StartType
Select-String -Path "C:\Program Files (x86)\CyberArk\PSM\Logs\PSMConsole.log" -Pattern "PSMSR1494I|PSMSR\d+E" | Select-Object -Last 10
