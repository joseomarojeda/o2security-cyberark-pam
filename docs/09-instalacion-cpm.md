# Paso 9. Instalación del CPM

El CPM (Central Policy Manager) es el componente que se encarga de las contraseñas de las cuentas privilegiadas: las verifica, las cambia según la política y las reconcilia cuando dejan de coincidir con lo que guarda el Vault. Lo instalé en el mismo servidor del PVWA, `O2SECURITYP01`. El .NET 8 que se instaló en el paso 7 es para él.

Antes de empezar saqué un snapshot llamado "Antes del CPM".

## Preinstalación

Igual que el PVWA, el paquete del CPM trae un script que prepara el servidor. Según su log revisa la configuración TLS, verifica las versiones de .NET Framework y .NET y ejecuta `openssl fipsinstall` para el módulo FIPS de OpenSSL que usa el CPM.

```powershell
Get-ChildItem "C:\IDIRA\Central Policy Manager-Rls-v15.2.3" -Recurse | Unblock-File
cd "C:\IDIRA\Central Policy Manager-Rls-v15.2.3\InstallationAutomation"
Set-ExecutionPolicy Bypass -Scope Process -Force
.\CPM_PreInstallation.ps1
```

Terminó con "Operation Succeeded" e `isSucceeded: 0`. Después reinicié.

![Preinstalación del CPM](../img/09-preinstalacion.png)

## Instalación

Ejecuté como administrador el `setup.exe` de la carpeta del CPM (versión 15.2.3).

![Bienvenida](../img/09-01-bienvenida.png)

![Licencia](../img/09-02-licencia.png)

![Información del cliente](../img/09-03-cliente.png)

La ruta de instalación la dejé como venía, `C:\Program Files (x86)\CyberArk\`.

![Ruta de instalación](../img/09-04-ruta.png)

Como es el primer CPM del entorno, elegí "No Policy Manager was previously installed".

![Tipo de instalación](../img/09-05-tipo-instalacion.png)

En la conexión al Vault puse `192.168.100.31` y el puerto `1858`, con Use TLS sin marcar. El Vault tiene un certificado autofirmado y con TLS el registro falla.

![Conexión al Vault](../img/09-06-conexion-vault.png)

Luego el instalador pide un usuario del Vault para crear el entorno del CPM (sus safes y su usuario interno). Usé `Administrator`.

![Creación del entorno en el Vault](../img/09-07-creando-entorno.png)

![Instalación terminada](../img/09-08-terminado.png)

## Hardening del CPM

```powershell
Set-ExecutionPolicy Bypass -Scope Process -Force
.\CPM_Hardening.ps1
```

El script aplica la plantilla de seguridad, la auditoría avanzada, el tamaño de los registros de eventos, permisos de registro y de sistema de archivos, configura los servicios del CPM para correr con un usuario local dedicado y deshabilita la prevención de ejecución de datos (DEP) para los ejecutables que usa el CPM al conectarse a otros sistemas. Al final arranca los servicios del CPM.

![Hardening del CPM](../img/09-hardening.png)

## Arranque retrasado y reinicio automático

Si el servidor prende antes que el Vault, los servicios del CPM pueden arrancar, no encontrar al Vault y quedarse detenidos. Para evitarlo los dejé con arranque automático retrasado y con reinicio automático si fallan (al minuto, a los dos y a los cinco minutos).

El primer intento con un bloque de varias líneas falló (hallazgo #11). Lo que funcionó fue tomar los nombres de los servicios del sistema y correr cada comando en una sola línea:

```powershell
$svcs = (Get-Service | Where-Object DisplayName -like "*CyberArk*").Name
foreach ($s in $svcs) { sc.exe config $s start= delayed-auto }
foreach ($s in $svcs) { sc.exe failure $s reset= 86400 actions= restart/60000/restart/120000/restart/300000 }
```

El espacio después de `start=`, `reset=` y `actions=` es obligatorio en `sc.exe`.

## Verificación

```powershell
Get-CimInstance Win32_Service | Where-Object DisplayName -like "*CyberArk*" | Select-Object Name, State, StartMode, DelayedAutoStart
```

Los dos servicios del CPM y el de tareas programadas del PVWA quedaron en Running, automáticos y con arranque retrasado:

![Servicios del CPM](../img/09-servicios.png)

En System Health del PVWA ya aparece "CPM and Accounts Discovery" con una instancia conectada:

![System Health con el CPM](../img/09-estado-sistema.png)
