# Paso 4. Instalación del Digital Vault
# La instalación es con el asistente: C:\IDIRA\Server-Rls-v15.2.5.158\setup.exe (Run as administrator)
#   Modo: Standalone Vault Installation
#   Licencia: C:\IDIRA\License
#   Operator CD Path: C:\IDIRA\Keys\operator
#   Remote Control Agent: Skip
#   Hardening: "Do not harden the machine" marcado (solo laboratorio)

# Verificación en el Vault (después del reinicio)
Get-Service "PrivateArk Server", "PrivateArk Database", "CyberArk Logic Container" | Select-Object Name, Status, StartType
Get-Content "C:\Program Files (x86)\PrivateArk\Server\Logs\italog.log" -Tail 20

# Verificación desde el DC
# Test-NetConnection 192.168.100.31 -Port 1858

# Si el puerto da False, en el Vault:
# New-NetFirewallRule -DisplayName "CyberArk Vault 1858" -Direction Inbound -Protocol TCP -LocalPort 1858 -Action Allow
