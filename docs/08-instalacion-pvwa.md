# Paso 8. Instalación del PVWA

Con IIS listo, instalé el portal. Antes saqué un snapshot llamado "Antes del PVWA" y comprobé que el nombre del servidor resolviera, porque es el que va en la URL del portal y el que van a usar los demás componentes para registrarse:

```powershell
Resolve-DnsName O2SECURITYP01.o2security.com -Type A -Server 192.168.100.30
```

![Resolución del nombre del PVWA](../img/08-resolucion-local.png)

## Instalación

Ejecuté como administrador `setup.exe` de `C:\IDIRA\Password Vault Web Access-Rls-v15.2.3`. Los valores que usé:

| Pantalla | Valor | Por qué |
|---|---|---|
| Site Name | `Default Web Site` | El script de prerrequisitos ya le agregó HTTPS en el 443, aunque el instalador lo muestre con el puerto 80 |
| Application Name | `PasswordVault` | Así queda la URL `https://servidor/PasswordVault` |
| Authentication type | CyberArk y LDAP (con Ctrl + clic) | CyberArk para el usuario interno `Administrator`, LDAP para los usuarios del AD |
| Default Authentication | CyberArk | LDAP todavía no está configurado |
| Fips mode | Unrestricted | El modo FIPS solo se usa cuando una regulación lo exige |
| Remember last used authentication | Marcado | El navegador recuerda el último método de acceso |
| Vault address / port | `192.168.100.31` / `1858` | |
| PVWA URL | `https://O2SECURITYP01.o2security.com/PasswordVault` | Es la dirección que usan el CPM y el PSM |
| Usuario del Vault | `Administrator` | Con este usuario el instalador registra el PVWA en el Vault |

![Detalles de la aplicación web](../img/08-01-aplicacion-web.png)

![Instalación terminada](../img/08-02-instalacion-terminada.png)

Al terminar reinicié el servidor.

## Hardening del PVWA

El paquete trae otro script en `InstallationAutomation`, `PVWA_Hardening.ps1`, que endurece el servidor del portal. Entre sus tareas están quitar la autenticación anónima y la navegación de directorios en IIS, deshabilitar WebDAV y los verbos TRACE, ajustar los protocolos SSL/TLS, configurar la auditoría avanzada y el tamaño de los registros de eventos, ajustar permisos de registro y de sistema de archivos y deshabilitar servicios que el PVWA no usa.

```powershell
cd "C:\IDIRA\Password Vault Web Access-Rls-v15.2.3\InstallationAutomation"
Set-ExecutionPolicy Bypass -Scope Process -Force
.\PVWA_Hardening.ps1
```

Terminó con `isSucceeded: 0` y "Operation Succeeded". Igual que en los prerrequisitos, los "Skipping prerequisites check" son informativos.

![Resultado del hardening](../img/08-hardening.png)

## Comprobación

En Edge entré a `https://o2securityp01.o2security.com/PasswordVault`, acepté la advertencia del certificado autofirmado y elegí el método CyberArk. El pie de la página confirma la versión instalada, 15.2.3.

![Pantalla de inicio de sesión](../img/08-03-login.png)

Entré con `Administrator`. En System Health el Vault aparece como PRIMARY con `192.168.100.31` y el portal con una instancia conectada:

![System Health](../img/08-estado-sistema.png)

En el PrivateArk Client aparecieron los safes que crea el PVWA al registrarse (PVWAConfig, PVWAReports, PVWAPrivateUserPrefs, PVWAPublicData, PVWATaskDefinitions, PVWATicketingSystem, PVWAUserPrefs y SharedAuth_Internal):

![Safes del PVWA](../img/08-safes-pvwa.png)
