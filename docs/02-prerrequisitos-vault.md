# Paso 2. Registro DNS, archivo hosts y prerrequisitos del Vault

Con el sistema operativo listo, toca dejar al Vault en condiciones de recibir el instalador de CyberArk. Son tres cosas: que el resto de la red lo encuentre por nombre, que él encuentre al DC aunque falle el DNS y que tenga las librerías que pide el setup.

## Registro en el DNS

Como el Vault no está en el dominio, no se registra solo en el DNS. Lo agregué a mano en el DC, junto con su registro inverso (PTR). Por interfaz gráfica es en DNS Manager > Forward Lookup Zones > `o2security.com` > New Host (A), marcando "Create associated pointer (PTR) record". El comando equivalente, en el DC:

```powershell
Add-DnsServerResourceRecordA -ZoneName "o2security.com" -Name "O2SECURITYV01" -IPv4Address 192.168.100.31 -CreatePtr
```

## Archivo hosts

El Vault va a consultar el AD por LDAP más adelante. Para que no dependa solo del DNS, agregué el DC a su archivo `hosts`. Con el Bloc de notas el cambio no se guardó (hallazgo #4), así que lo hice desde PowerShell como administrador:

```powershell
Add-Content -Path C:\Windows\System32\drivers\etc\hosts -Value "192.168.100.30    O2SECURITYDC01.o2security.com    O2SECURITYDC01"
```

## Instaladores

Creé `C:\IDIRA` y copié ahí los paquetes ya descomprimidos: el Server (Vault) 15.2, el PA Key Gen 15.2 y los Visual C++. El `License.xml` va en su propia carpeta, `C:\IDIRA\License`, para no mezclarlo con las llaves que se generan en el siguiente paso.

```powershell
New-Item -ItemType Directory -Path "C:\IDIRA\License" -Force
Move-Item "C:\IDIRA\Keys\License.xml" "C:\IDIRA\License\"
Get-ChildItem "C:\IDIRA" -Recurse | Unblock-File
```

`Unblock-File` quita la marca que Windows le pone a los archivos descargados de internet. Si se queda, PowerShell puede pedir confirmación en una ventana que no se ve y el instalador se detiene sin avisar.

![Carpeta C:\IDIRA](../img/02-carpeta-idira.png)

![Carpeta de la licencia](../img/02-carpeta-licencia.png)

El build del Server que descargué es `15.2.5.158` (hallazgo #3).

## Visual C++ 2015-2022

Windows Server 2025 no trae los Visual C++ que pide el Vault y sin ellos el setup falla. Se instalan los dos, x86 y x64:

```powershell
cd C:\IDIRA
Start-Process .\VC_redist.x86.exe -ArgumentList "/install /quiet /norestart" -Wait -PassThru | Select-Object ExitCode
Start-Process .\VC_redist.x64.exe -ArgumentList "/install /quiet /norestart" -Wait -PassThru | Select-Object ExitCode
```

Un ExitCode 0 es correcto, 3010 pide reinicio y 1638 significa que ya había una versión igual o más nueva.

En la primera revisión el x64 que aparecía era un 2015-2019 viejo (hallazgo #5). Después de instalar el x64 actual quedaron así:

```powershell
Get-ItemProperty HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*, HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\* | Where-Object DisplayName -like "*Visual C++*" | Select-Object DisplayName, DisplayVersion
```

![Visual C++ instalados](../img/02-visual-cpp.png)

## .NET Framework

El Vault necesita .NET Framework 4.8 o superior. El valor de `Release` tiene que ser 528040 o mayor:

```powershell
(Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\NET Framework Setup\NDP\v4\Full").Release
```

Regresó 533509, que corresponde a .NET 4.8.1. Windows Server 2025 ya lo trae, así que no hizo falta instalar nada.

![Versión de .NET](../img/02-dotnet.png)

## Verificación

```powershell
Resolve-DnsName O2SECURITYV01.o2security.com
Resolve-DnsName 192.168.100.31
Get-Content C:\Windows\System32\drivers\etc\hosts -Tail 3
```

El nombre resuelve a `192.168.100.31` y la IP regresa `O2SECURITYV01` por el PTR:

![Resolución del Vault](../img/02-resolucion-vault.png)

El `hosts` ya tiene la línea del DC:

![Archivo hosts](../img/02-hosts.png)
