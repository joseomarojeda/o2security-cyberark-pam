# Paso 8. Instalación del PVWA
# Ejecutar en PowerShell como administrador, en O2SECURITYP01.

Resolve-DnsName O2SECURITYP01.o2security.com -Type A -Server 192.168.100.30

# Instalación con el asistente: C:\IDIRA\Password Vault Web Access-Rls-v15.2.3\setup.exe
#   Site: Default Web Site / Application: PasswordVault
#   Authentication: CyberArk + LDAP / Default: CyberArk / Fips: Unrestricted
#   Vault: 192.168.100.31:1858
#   PVWA URL: https://O2SECURITYP01.o2security.com/PasswordVault
# Reiniciar al terminar.

cd "C:\IDIRA\Password Vault Web Access-Rls-v15.2.3\InstallationAutomation"
Set-ExecutionPolicy Bypass -Scope Process -Force
.\PVWA_Hardening.ps1

# Comprobación: https://o2securityp01.o2security.com/PasswordVault (método CyberArk, usuario Administrator)
