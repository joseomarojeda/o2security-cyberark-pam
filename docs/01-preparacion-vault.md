# Paso 1. Preparación del servidor del Vault

El Digital Vault es la bóveda donde CyberArk guarda las contraseñas, las configuraciones y las grabaciones, todo cifrado. Es la pieza más delicada del laboratorio, así que va en un servidor dedicado que no se une al dominio y donde no se instala nada más. Solo apunta su DNS al controlador de dominio para poder resolver nombres.

En este paso dejé listo el sistema operativo: nombre, red, zona horaria, hora sincronizada con el DC y actualizaciones al día.

## Configuración aplicada

| Parámetro | Valor |
|---|---|
| Sistema operativo | Windows Server 2025 con Desktop Experience |
| Nombre del equipo | `O2SECURITYV01` |
| IP | `192.168.100.31/24` |
| Puerta de enlace | `192.168.100.1` |
| DNS | `192.168.100.30` (el DC) |
| Zona horaria | Central Standard Time (Mexico) |
| Fuente de hora | `192.168.100.30` |
| Dominio | Ninguno. El Vault se queda en grupo de trabajo |

## Comandos utilizados

Todo va en PowerShell como administrador, en el Vault salvo donde digo lo contrario.

Nombre del equipo. Primero le puse `O2SECURITYSERV01` y lo tuve que cambiar porque pasaba de 15 caracteres (hallazgo #2):

```powershell
Rename-Computer -NewName "O2SECURITYV01" -Restart
```

IP fija y DNS apuntando al DC. La tarjeta se llama `Ethernet0`; si en otro equipo tiene otro nombre, se ve con `Get-NetAdapter`:

```powershell
New-NetIPAddress -InterfaceAlias "Ethernet0" -IPAddress 192.168.100.31 -PrefixLength 24 -DefaultGateway 192.168.100.1
Set-DnsClientServerAddress -InterfaceAlias "Ethernet0" -ServerAddresses 192.168.100.30
```

Zona horaria:

```powershell
Set-TimeZone -Id "Central Standard Time (Mexico)"
```

Ping de entrada. Windows Server 2025 lo trae bloqueado y lo necesito para probar la red desde los demás servidores:

```powershell
Enable-NetFirewallRule -Name FPS-ICMP4-ERQ-In
```

Después instalé todas las actualizaciones desde Windows Update y reinicié hasta que no quedó ninguna. Para confirmar que no hay reinicio pendiente, los dos comandos deben regresar `False`:

```powershell
Test-Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending"
Test-Path "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\PendingFileRenameOperations"
```

### Sincronización de la hora con el DC

Aunque la zona horaria quedó bien, el reloj marcaba 8 horas de más (hallazgo #1). CyberArk depende mucho de que todos los servidores tengan la misma hora, así que el Vault toma la suya del DC.

En el DC, para que entregue la hora aunque no tenga un NTP externo:

```powershell
w32tm /config /reliable:yes /update
Restart-Service w32time
```

En el Vault:

```powershell
w32tm /config /manualpeerlist:"192.168.100.30" /syncfromflags:manual /update
Restart-Service w32time
w32tm /resync /force
```

## Verificación

```powershell
hostname
Get-NetIPConfiguration
Get-TimeZone
Resolve-DnsName o2security.com -Type A
w32tm /query /status
```

El nombre ya es `O2SECURITYV01`:

![hostname](../img/01-hostname.png)

La red quedó con la IP, la puerta de enlace y el DNS del DC:

![Configuración de red](../img/01-red.png)

Zona horaria de la Ciudad de México:

![Zona horaria](../img/01-zona-horaria.png)

El Vault resuelve el dominio a través del DC:

![Resolución DNS](../img/01-resolucion-dns.png)

Sin reinicios pendientes:

![Reinicio pendiente](../img/01-reinicio-pendiente.png)

El DC alcanza al Vault por ping:

![Ping desde el DC](../img/01-ping-desde-dc.png)

La hora se sincroniza contra el DC (`Source: 192.168.100.30`, stratum 2):

![Sincronización de hora](../img/01-sincronizacion-hora.png)

Al final saqué un snapshot de la VM llamado "Base limpia".
