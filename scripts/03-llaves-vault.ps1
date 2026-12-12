# Paso 3. Generación de las llaves del Vault
# Ejecutar en PowerShell como administrador, en el Vault.

cd "C:\IDIRA\PA Key Gen-Rls-v15.2"
.\PAKeyGen.exe AES-256 RSA-2048 "C:\IDIRA\Keys" /l

# Verificación: Keys\master con 4 archivos y Keys\operator con 3 (sin recprv.key)
Get-ChildItem "C:\IDIRA\Keys" -Recurse | Select-Object FullName, Length

# Después: respaldar C:\IDIRA\Keys\master fuera del servidor
