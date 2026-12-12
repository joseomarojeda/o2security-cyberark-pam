# Paso 6. Preparación del servidor del PVWA

El PVWA (Password Vault Web Access) es el portal web de CyberArk: ahí entran los usuarios a pedir acceso y los administradores a gestionar safes, cuentas y políticas. A diferencia del Vault, este servidor sí va unido al dominio, porque los usuarios del AD van a entrar por LDAP. En este mismo servidor se instala después el CPM.

## Configuración aplicada

| Parámetro | Valor |
|---|---|
| Sistema operativo | Windows Server 2025 con Desktop Experience |
| Nombre del equipo | `O2SECURITYP01` |
| IP | `192.168.100.32/24` |
| Puerta de enlace | `192.168.100.1` |
| DNS | `192.168.100.30` (el DC) |
| Zona horaria | Central Standard Time (Mexico) |
| Dominio | `o2security.com`, cuenta de equipo en `IDIRA\Servidores` |

## Comandos utilizados

Red, zona horaria y ping de entrada:

```powershell
New-NetIPAddress -InterfaceAlias "Ethernet0" -IPAddress 192.168.100.32 -PrefixLength 24 -DefaultGateway 192.168.100.1
Set-DnsClientServerAddress -InterfaceAlias "Ethernet0" -ServerAddresses 192.168.100.30
Set-TimeZone -Id "Central Standard Time (Mexico)"
Enable-NetFirewallRule -Name FPS-ICMP4-ERQ-In
```

Instalé todas las actualizaciones y confirmé que no quedara un reinicio pendiente:

```powershell
Test-Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending"
Test-Path "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\PendingFileRenameOperations"
```

![Sin reinicio pendiente](../img/06-reinicio-pendiente.png)

Antes de unirlo al dominio revisé la hora con `Get-Date`. Kerberos rechaza la autenticación si la diferencia con el DC pasa de 5 minutos.

Después le puse el nombre y lo uní al dominio. El comando para hacerlo en un solo paso y dejar la cuenta del equipo directo en su OU es:

```powershell
Add-Computer -DomainName "o2security.com" -NewName "O2SECURITYP01" -OUPath "OU=Servidores,OU=IDIRA,DC=o2security,DC=com" -Credential O2SECURITY\Administrator -Restart
```

En mi caso el equipo quedó en el contenedor `Computers` (hallazgo #9) y lo moví desde el DC:

```powershell
Get-ADComputer O2SECURITYP01 | Move-ADObject -TargetPath "OU=Servidores,OU=IDIRA,DC=o2security,DC=com"
```

![Cuenta de equipo en Computers](../img/06-equipo-en-computers.png)

![Cuenta de equipo en IDIRA\Servidores](../img/06-equipo-en-servidores.png)

## Verificación

Ya con sesión de `O2SECURITY\Administrator`:

```powershell
hostname
(Get-CimInstance Win32_ComputerSystem).Domain
w32tm /query /source
Test-NetConnection 192.168.100.31 -Port 1858
```

![Verificación del servidor del PVWA](../img/06-verificacion-pvwa.png)

El servidor está en `o2security.com`, toma la hora del DC sin configurar nada (al estar en el dominio la sincronización es automática) y llega al Vault por el puerto 1858.

Al final saqué un snapshot llamado "Base limpia".
