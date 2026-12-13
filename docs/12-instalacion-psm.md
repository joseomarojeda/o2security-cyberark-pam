# Paso 12. Instalación del PSM

El PSM (Privileged Session Manager) es el componente por el que pasan las sesiones privilegiadas: el usuario se conecta desde el PVWA, el PSM abre la sesión hacia el servidor destino con la credencial que guarda el Vault y la graba. El usuario nunca ve la contraseña. Lo instalé en `O2SECURITYPS01` (192.168.100.33), con la cuenta de dominio `O2SECURITY\cyberark.admin`.

Fue el componente que más trabajo dio de todo el laboratorio. Hubo tres tropiezos antes de que quedara (hallazgos #14, #15 y #16).

En los comandos uso `$pkg` para la carpeta del paquete, que en mi caso quedó en el escritorio:

```powershell
$pkg = "C:\Users\Administrator\Desktop\Privileged Access Manager Self-Hosted-15.2\Privileged Session Manager (PSM)\Privileged Session Manager-Rls-v15.2.2.45"
```

## Desbloquear el paquete

Lo primero, antes de cualquier script, es quitar la marca de "descargado de internet" a todos los archivos. Yo lo hice hasta que el instalador ya estaba atorado (hallazgo #16), y no se lo recomiendo a nadie:

```powershell
Get-ChildItem $pkg -Recurse -File | Unblock-File
```

## Prerrequisitos

El paquete trae un script que prepara Windows para el PSM. Revisa .NET, instala el rol de Remote Desktop Services (RD Session Host y RD Connection Broker) y deshabilita NLA, que el PSM necesita para abrir sesiones.

```powershell
cd "$pkg\InstallationAutomation"
Set-ExecutionPolicy Bypass -Scope Process -Force
.\Execute-Stage.ps1 "$pkg\InstallationAutomation\Prerequisites\PrerequisitesConfig.xml"
```

![Instalando RDS](../img/12-prerrequisitos-instalando-rds.png)

A media ejecución pide reiniciar. Hay que contestar con Enter. Yo lo corté con Ctrl+C, volví a correr el script sin reiniciar y falló InstallRDS (hallazgo #14).

![El script pide reiniciar](../img/12-prerrequisitos-reinicio.png)

Después de reiniciar y volver a correr el script completo, los tres pasos (VerifyDotNet, InstallRDS y DisableNLA) terminaron bien:

![Prerrequisitos completados](../img/12-prerrequisitos-ok.png)

## Visual C++

El instalador del PSM trae sus propios Visual C++ 2015-2022 y los instala él. En el paso 10 yo había puesto los más recientes (14.52) y por eso el instalador tronaba con el error -5006 (hallazgo #15):

![Requisitos del instalador](../img/12-requisitos-vcpp.png)

![Error -5006](../img/12-error-5006.png)

Lo resolví desinstalando los Visual C++ 14.52 desde Configuración > Aplicaciones y reiniciando. Para confirmar que ya no estaban:

```powershell
Get-ItemProperty HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*, HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\* | Where-Object DisplayName -like "*Visual C++*" | Select-Object DisplayName, DisplayVersion
```

Con eso el instalador ya pasó de la preparación:

![Preparando el instalador](../img/12-preparando-setup.png)

## Instalación

Ejecuté `setup.exe` como administrador. La versión es 15.2.2.45.

![Bienvenida](../img/12-01-bienvenida.png)

![Licencia](../img/12-02-licencia.png)

![Información del cliente](../img/12-03-datos-cliente.png)

La ruta de instalación y la carpeta temporal de grabaciones las dejé como venían. Las grabaciones se guardan ahí mientras se suben al Vault.

![Ruta de instalación](../img/12-04-carpeta-destino.png)

![Carpeta de grabaciones](../img/12-05-carpeta-grabaciones.png)

En la conexión al Vault puse `192.168.100.31` y el puerto `1858`. Después pide un usuario del Vault para crear el entorno del PSM; usé `Administrator`. TLS hacia el Vault lo dejé sin marcar, igual que en el PVWA y el CPM.

![Conexión al Vault](../img/12-06-conexion-vault.png)

![Sin TLS hacia el Vault](../img/12-07-sin-tls.png)

En API Gateway dejé HTTPS y puse como host `O2SECURITYP01.o2security.com`, el nombre que trae el certificado del PVWA que importé en el paso 11. Va sin `https://` y sin `/PasswordVault`.

![API Gateway](../img/12-08-api-gateway.png)

PKI, SAML y la integración con sistemas de ticketing quedaron sin marcar porque en el laboratorio no se usan.

![PKI y SAML](../img/12-09-pki-saml.png)

![Ticketing](../img/12-10-ticketing.png)

El hardening lo dejé marcado, sin cambiar nada en Advanced.

![Hardening](../img/12-11-hardening.png)

La instalación avanzó hasta "Installing service..." y ahí se quedó más de 30 minutos.

![Instalando](../img/12-12-instalando.png)

![Installing service](../img/12-13-instalando-servicio.png)

Revisando los procesos y el log del instalador encontré un `powershell.exe` sin consumo de CPU corriendo `PSMEnvironmentVariables.ps1`. El script estaba esperando una confirmación de ejecución en una ventana que no se ve (hallazgo #16). Estos fueron los comandos para encontrarlo:

```powershell
Get-Process | Where-Object StartTime -gt (Get-Date).AddMinutes(-40) | Sort-Object StartTime | Select-Object Name, Id, StartTime, CPU
Get-CimInstance Win32_Process -Filter "ProcessId=5048" | Select-Object ProcessId, CommandLine | Format-List
Copy-Item C:\Windows\Temp\PSM\PSMInstall.log C:\Temp\PSMInstall-copia.log -Force; Get-Content C:\Temp\PSMInstall-copia.log -Tail 40
```

El log se copia antes de leerlo porque el instalador lo tiene bloqueado. Para destrabarlo desbloqueé el paquete, corrí el script a mano con los mismos parámetros, revisé que el servicio tuviera sus variables y terminé el proceso atorado:

```powershell
Get-ChildItem $pkg -Recurse -File | Unblock-File
powershell.exe -ExecutionPolicy Bypass -File "$pkg\InstallationAutomation\Installation\PSMEnvironmentVariables.ps1" "CyberArk Privileged Session Manager" "OPENSSL_CONF=C:\Program Files (x86)\CyberArk\PSM\Components\openssl32.cnf,OPENSSL_MODULES=C:\Program Files (x86)\CyberArk\PSM\Components\ossl-modules32"
(Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Services\CyberArk Privileged Session Manager").Environment
Stop-Process -Id 5048 -Force
```

El instalador siguió de inmediato con la creación de usuarios y grupos del PSM y terminó pidiendo reinicio.

![Creando usuarios y grupos](../img/12-14-usuarios-grupos.png)

![Instalación terminada](../img/12-15-instalacion-terminada.png)

## Arranque retrasado y reinicio automático

Igual que con el CPM, para que el servicio no se quede detenido si el servidor prende antes que el Vault:

```powershell
sc.exe config "CyberArk Privileged Session Manager" start= delayed-auto
sc.exe failure "CyberArk Privileged Session Manager" reset= 86400 actions= restart/60000/restart/60000/restart/60000
```

## Verificación

```powershell
Get-Service "CyberArk Privileged Session Manager" | Select-Object Name, Status, StartType
Select-String -Path "C:\Program Files (x86)\CyberArk\PSM\Logs\PSMConsole.log" -Pattern "PSMSR1494I|PSMSR\d+E" | Select-Object -Last 10
```

El servicio está en Running y el log tiene "PSMSR1494I Privileged Session Manager Service is up", sin errores:

![Servicio y log del PSM](../img/12-16-servicio-y-log.png)

En System Health del PVWA ya aparecen los cuatro componentes: el Vault, el portal, el CPM y "PSM and PSM for SSH" con una instancia conectada.

![System Health con el PSM](../img/12-17-estado-sistema.png)

Desde el PrivateArk Client en el Vault también se ven los safes que creó el instalador del PSM: `PSM`, `PSMLiveSessions`, `PSMNotificationEngine`, `PSMUniversalConnectors` y `PSMUnmanagedSessionAccounts`, junto a los del PVWA y el CPM.

![Safes del PSM en el Vault](../img/12-18-safes-psm.png)
