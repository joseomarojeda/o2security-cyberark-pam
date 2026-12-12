# Paso 5. PrivateArk Client y protección de las llaves
# Ejecutar en PowerShell como administrador, en el Vault.

# Instalar el PrivateArk Client con su setup.exe y dar de alta:
#   Server Name O2SECURITYV01 / Server Address 192.168.100.31 / Default User Name Administrator

# Borrar el juego master (solo después de respaldarlo fuera del servidor)
Remove-Item "C:\IDIRA\Keys\master" -Recurse -Force
Get-ChildItem "C:\IDIRA\Keys" -Recurse | Select-Object FullName

# Rutas de llaves que usa el Vault
Select-String "C:\Program Files (x86)\PrivateArk\Server\Conf\dbparm.ini" -Pattern "Key|\.pem|\.pvk"

# Permisos: solo SYSTEM y Administrators
icacls "C:\IDIRA\Keys" /inheritance:r /grant:r "SYSTEM:(OI)(CI)F" "Administrators:(OI)(CI)F"
icacls "C:\IDIRA\Keys\operator"

# Comprobar que el Vault sigue arriba
Restart-Service "PrivateArk Server" -Force
Get-Service "PrivateArk Server", "PrivateArk Database", "CyberArk Logic Container" | Select-Object Name, Status
Get-Content "C:\Program Files (x86)\PrivateArk\Server\Logs\italog.log" -Tail 5
