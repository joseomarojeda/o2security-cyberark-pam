# Paso 10. Preparación del servidor del PSM

El PSM (Privileged Session Manager) es el intermediario de las sesiones privilegiadas. El usuario se conecta al PSM, el PSM saca la contraseña del Vault, abre la sesión contra el servidor destino y la graba. El usuario nunca ve la contraseña. Va en un servidor propio, unido al dominio.

## Configuración aplicada

| Parámetro | Valor |
|---|---|
| Sistema operativo | Windows Server 2025 con Desktop Experience |
| Nombre del equipo | `O2SECURITYPS01` |
| IP | `192.168.100.33/24` |
| Puerta de enlace | `192.168.100.1` |
| DNS | `192.168.100.30` (el DC) |
| Zona horaria | Central Standard Time (Mexico) |
| Dominio | `o2security.com`, cuenta de equipo en `IDIRA\Servidores` |
| Cuenta de instalación | `O2SECURITY\cyberark.admin` |

## Sistema operativo y dominio

Red, zona horaria y ping, igual que en el PVWA:

```powershell
New-NetIPAddress -InterfaceAlias "Ethernet0" -IPAddress 192.168.100.33 -PrefixLength 24 -DefaultGateway 192.168.100.1
Set-DnsClientServerAddress -InterfaceAlias "Ethernet0" -ServerAddresses 192.168.100.30
Set-TimeZone -Id "Central Standard Time (Mexico)"
Enable-NetFirewallRule -Name FPS-ICMP4-ERQ-In
```

Después de las actualizaciones, el nombre y la unión al dominio en un solo comando, indicando la OU para que la cuenta del equipo no termine en `Computers` (hallazgo #9):

```powershell
Add-Computer -DomainName "o2security.com" -NewName "O2SECURITYPS01" -OUPath "OU=Servidores,OU=IDIRA,DC=o2security,DC=com" -Credential O2SECURITY\Administrator -Restart
```

## Cuenta de instalación

El PSM no se instala con el Administrator. Se usa la cuenta técnica `cyberark.admin`, miembro del grupo `CyberArk_Admins`, y ese grupo se agrega a los administradores locales del servidor. Con `O2SECURITY\Administrator`:

```powershell
Add-LocalGroupMember -Group "Administrators" -Member "O2SECURITY\CyberArk_Admins"
```

Luego cerré sesión, entré con `O2SECURITY\cyberark.admin` y confirmé que tenía el grupo:

```powershell
hostname
(Get-CimInstance Win32_ComputerSystem).Domain
whoami
whoami /groups | findstr /i "CyberArk_Admins"
```

![Cuenta de instalación](../img/10-cuenta-instalacion.png)

## Prerrequisitos

El PSM necesita .NET 8 Runtime y Visual C++ 2015-2022. Instalé los dos .NET 8 (x64 y x86) con los instaladores .exe. Por PowerShell el `ExitCode` salió vacío, así que lo confirmé revisando que existiera `dotnet.exe`:

```powershell
Test-Path "C:\Program Files\dotnet\dotnet.exe"
Test-Path "C:\Program Files (x86)\dotnet\dotnet.exe"
dotnet --list-runtimes
```

Al revisar los Visual C++ aparecieron otra vez los 2015-2019 versión 14.27 (hallazgo #12), así que instalé los 2015-2022 x86 y x64:

```powershell
Start-Process C:\IDIRA\VC_redist.x86.exe -ArgumentList "/install /quiet /norestart" -Wait
Start-Process C:\IDIRA\VC_redist.x64.exe -ArgumentList "/install /quiet /norestart" -Wait
```

![.NET 8 y Visual C++ antes de actualizar](../img/10-dotnet-vcpp-antes.png)

Después de instalarlos quedaron en la versión 14.52. Esto fue un error: el instalador del PSM trae sus propios Visual C++, más viejos, y con los 14.52 ya instalados falló (hallazgo #15). En el paso 12 los tuve que desinstalar. En el PSM conviene instalar solo el .NET 8 y dejar los Visual C++ al instalador.

![Visual C++ 2015-2022](../img/10-visual-cpp.png)

También copié el paquete del PSM 15.2 al servidor.

## Conexión con el Vault y el PVWA

```powershell
Test-NetConnection 192.168.100.31 -Port 1858
Test-NetConnection O2SECURITYP01.o2security.com -Port 443
```

![Pruebas de conexión](../img/10-conexiones.png)

El PSM llega al Vault por el 1858 y al PVWA por el 443.
