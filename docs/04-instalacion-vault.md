# Paso 4. Instalación del Digital Vault

Con las llaves generadas y la licencia en su carpeta, instalé el Vault. Antes de empezar dejé a la mano mi hoja de contraseñas, porque aquí se definen la de Master y la de Administrator del Vault. La de Master no tiene forma de recuperarse si se pierde.

## Instalación

Abrí `C:\IDIRA\Server-Rls-v15.2.5.158` y ejecuté `setup.exe` con clic derecho > Run as administrator.

![Bienvenida del instalador](../img/04-01-bienvenida.png)

Acepté la licencia y en User Information puse el nombre y la empresa.

![Contrato de licencia](../img/04-02-licencia.png)

![Información de usuario](../img/04-03-usuario.png)

En el modo de instalación elegí Standalone Vault Installation. La opción Cluster-node es para dos nodos con almacenamiento compartido, que no es el caso de este laboratorio.

![Modo de instalación](../img/04-04-modo-instalacion.png)

Las rutas de instalación (`C:\Program Files (x86)\PrivateArk`) y de los safes (`C:\PrivateArk\Safes`) las dejé como venían.

![Ruta de instalación](../img/04-05-ruta-instalacion.png)

![Ruta de los safes](../img/04-06-ruta-safes.png)

Para la licencia indiqué la carpeta `C:\IDIRA\License`. El instalador copia el `License.xml` a la carpeta de instalación.

![Ruta de la licencia](../img/04-07-ruta-licencia.png)

En Operator CD Path puse `C:\IDIRA\Keys\operator`. Esta pantalla hay que revisarla con cuidado: si se elige la carpeta `master`, el Vault queda usando un juego que incluye la llave privada de recuperación y esa llave se queda en el disco del servidor.

![Llaves del Operator](../img/04-08-llaves-operator.png)

El Remote Control Agent sirve para administrar el Vault desde otra máquina (ver estado, arrancar o detener el servicio, leer logs) cuando el servidor ya no permite RDP. En el laboratorio entro al Vault por escritorio remoto, así que lo salté.

![Remote Control Agent](../img/04-09-remote-control-agent.png)

En la pantalla de hardening marqué "Do not harden the machine". Si se deja sin marcar, el instalador deshabilita servicios de Windows, cierra el RDP y en el firewall solo deja el puerto 1858; para quitarlo hay que reinstalar el sistema operativo. En producción el hardening es obligatorio. Aquí no lo apliqué para poder entrar al servidor y revisarlo sin restricciones.

![Hardening](../img/04-10-hardening.png)

Después definí las contraseñas de Master y de Administrator (de esa pantalla no hay captura), terminé el asistente y reinicié.

## Verificación

Después del reinicio, en el Vault:

```powershell
Get-Service "PrivateArk Server", "PrivateArk Database", "CyberArk Logic Container" | Select-Object Name, Status, StartType
Get-Content "C:\Program Files (x86)\PrivateArk\Server\Logs\italog.log" -Tail 20
```

Los tres servicios quedaron en Running y con arranque automático:

![Servicios del Vault](../img/04-servicios.png)

En el log aparecen las líneas que confirman que el Vault levantó bien: `ITADM114I Successfully connected to Database`, `ITAFW001I Firewall is open for client communication` e `ITADB313I Server 15.2.5 (15.2.5.158) is up`. También se ve el cifrado con el que trabaja: AES de 256 bits, RSA de 2048 bits y SHA2-512.

![Log del Vault](../img/04-italog.png)

Hay dos advertencias que son normales en un laboratorio: `ITATP044W`, porque el certificado del Vault es autofirmado, e `ITATS319W`, porque el firewall de Windows tiene reglas que no son de CyberArk (justo las que se conservan al no aplicar el hardening). El `ITADB320W` de las 23:52 corresponde al reinicio posterior a la instalación; justo después aparece `ITADB315I Server has normally terminated` y el Vault vuelve a subir a las 23:53.

En Server Central Administration el semáforo quedó en verde y la consola muestra los mismos mensajes del log:

![Server Central Administration](../img/04-server-central-admin.png)

Desde el DC probé que el puerto del Vault responde:

```powershell
Test-NetConnection 192.168.100.31 -Port 1858
```

![Prueba del puerto 1858](../img/04-puerto-1858.png)

`TcpTestSucceeded : True`, así que los demás componentes van a poder llegar al Vault.
