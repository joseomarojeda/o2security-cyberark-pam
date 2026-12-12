# Paso 7. Prerrequisitos del PVWA

Antes de instalar el PVWA el servidor necesita tres cosas: las librerías de Visual C++, el runtime de .NET 8 (lo pide el CPM, que va en este mismo servidor) e IIS configurado como lo espera CyberArk. Lo último lo resuelve un script que viene en el paquete del PVWA.

## Instaladores

Copié a `C:\IDIRA` la carpeta de Password Vault Web Access 15.2 (`Password Vault Web Access-Rls-v15.2.3`), la del Central Policy Manager 15.2, los Visual C++ y el .NET 8 Runtime, y los desbloqueé:

```powershell
Get-ChildItem "C:\IDIRA" -Recurse | Unblock-File
```

## Visual C++ 2015-2022

```powershell
cd C:\IDIRA
Start-Process .\VC_redist.x86.exe -ArgumentList "/install /quiet /norestart" -Wait -PassThru | Select-Object ExitCode
Start-Process .\VC_redist.x64.exe -ArgumentList "/install /quiet /norestart" -Wait -PassThru | Select-Object ExitCode
```

## .NET 8 Runtime

Aquí tuve una confusión que vale la pena aclarar (hallazgo #10). .NET Framework 4.8 y .NET 8 son productos distintos. El primero ya viene en Windows Server 2025; el segundo es el .NET moderno y se instala aparte. En dotnet.microsoft.com, dentro de la versión 8.0, hay que bajar el ".NET Runtime 8.0.x" (no el SDK, ni ASP.NET Core, ni Desktop) desde la columna "Instaladores", x64 y x86. Los de "Archivos binarios" son .zip que no se registran en Windows.

Para comprobarlo hay que abrir una ventana nueva de PowerShell, porque la que ya estaba abierta no ve el PATH actualizado:

```powershell
dotnet --list-runtimes
```

![.NET 8 instalado](../img/07-dotnet8.png)

## Script de prerrequisitos

El paquete del PVWA trae en `InstallationAutomation` un script, `PVWA_Prerequisites.ps1`, que deja el servidor listo para el portal sin tener que configurar IIS a mano. Según su propio log, ejecuta estas tareas:

| Tarea | Qué hace |
|---|---|
| Install Redistributable | Revisa los Visual C++ que necesita el PVWA |
| Verify OS version | Comprueba que el sistema operativo esté soportado |
| Verify .Net Version | Comprueba la versión de .NET Framework |
| PVWA Install Web Server Roles | Instala el rol de IIS con los módulos que usa el portal |
| Verify IIS Settings | Revisa que IIS quede configurado como lo espera el PVWA |
| PVWA Config Self Certificate | Crea un certificado autofirmado y lo enlaza al sitio en el puerto 443, para que el portal funcione por HTTPS desde el inicio |
| Setting IIS SSL TLS Configuration | Deshabilita los protocolos viejos (SSL, TLS 1.0 y 1.1) y deja TLS 1.2 |

En producción el certificado autofirmado se cambia por uno emitido por una CA de confianza. En el laboratorio se queda el autofirmado.

```powershell
cd "C:\IDIRA\Password Vault Web Access-Rls-v15.2.3\InstallationAutomation"
Set-ExecutionPolicy Bypass -Scope Process -Force
.\PVWA_Prerequisites.ps1
```

`Set-ExecutionPolicy Bypass -Scope Process` permite correr el script solo en esa ventana, sin cambiar la política del servidor.

El script terminó con "Operation Succeeded" e `isSucceeded: 0` (cero quiere decir que no hubo errores). Los mensajes "Skipping prerequisites check" de `errorData` son informativos: indican que el script no corrió la validación previa de cada tarea, no que la tarea fallara. El detalle completo queda en `InstallationAutomation\prerequesites_<fecha>\Script.log`.

![Resultado del script de prerrequisitos](../img/07-prerrequisitos-resultado.png)

Después reinicié el servidor.

## Verificación

Después del reinicio:

```powershell
Get-Service W3SVC | Select-Object Name, Status
Get-ItemProperty HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*, HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\* | Where-Object DisplayName -like "*Visual C++*" | Select-Object DisplayName, DisplayVersion
```

IIS (`W3SVC`) quedó en Running y los Visual C++ x86 y x64 en la versión 2015-2022:

![IIS y Visual C++](../img/07-verificacion-iis.png)
