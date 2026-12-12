# Paso 7. Prerrequisitos del PVWA
# Ejecutar en PowerShell como administrador, en O2SECURITYP01.

Get-ChildItem "C:\IDIRA" -Recurse | Unblock-File

cd C:\IDIRA
Start-Process .\VC_redist.x86.exe -ArgumentList "/install /quiet /norestart" -Wait -PassThru | Select-Object ExitCode
Start-Process .\VC_redist.x64.exe -ArgumentList "/install /quiet /norestart" -Wait -PassThru | Select-Object ExitCode

# .NET 8 Runtime (instaladores .exe de la columna "Instaladores")
Get-ChildItem "dotnet-runtime-8*-x64.exe" | ForEach-Object { Start-Process $_.FullName -ArgumentList "/install /quiet /norestart" -Wait -PassThru | Select-Object ExitCode }
Get-ChildItem "dotnet-runtime-8*-x86.exe" | ForEach-Object { Start-Process $_.FullName -ArgumentList "/install /quiet /norestart" -Wait -PassThru | Select-Object ExitCode }
# En una ventana nueva:
# dotnet --list-runtimes

cd "C:\IDIRA\Password Vault Web Access-Rls-v15.2.3\InstallationAutomation"
Set-ExecutionPolicy Bypass -Scope Process -Force
.\PVWA_Prerequisites.ps1

# Reiniciar y verificar
# Get-Service W3SVC | Select-Object Name, Status
