# Paso 5. PrivateArk Client y protección de las llaves

Con el Vault arriba falta comprobar que se puede entrar a él y dejar las llaves bien resguardadas. Para lo primero se usa el PrivateArk Client, la consola de escritorio para administrar el Vault directamente.

## Instalación del PrivateArk Client

Desbloqueé la carpeta del cliente con `Unblock-File` y ejecuté su `setup.exe` como administrador, con las opciones por defecto.

Al abrirlo por primera vez salió un aviso de proxy (hallazgo #7). Le di OK y apagué la detección automática de proxy de Windows.

![Aviso de proxy](../img/05-aviso-proxy.png)

Al terminar, el cliente pide dar de alta un servidor. El usuario `Administrator` de esta pantalla es el usuario interno del Vault que se creó durante la instalación, no el de Windows.

![Alta del servidor](../img/05-alta-servidor.png)

Entré con `Administrator` y su contraseña. Aparecen los tres safes que crea el Vault al instalarse: Notification Engine, System y VaultInternal.

![Safes iniciales](../img/05-safes-iniciales.png)

## Llave de recuperación fuera del servidor

Con el respaldo de `C:\IDIRA\Keys\master` ya guardado fuera de la VM, borré esa carpeta del Vault:

```powershell
Remove-Item "C:\IDIRA\Keys\master" -Recurse -Force
Get-ChildItem "C:\IDIRA\Keys" -Recurse | Select-Object FullName
```

![Contenido de Keys después de borrar master](../img/05-llaves-operator-final.png)

En `operator` ya no estaban solo las tres llaves. El instalador escribió ahí el certificado del Vault, la llave de respaldo y las credenciales de usuarios internos (hallazgo #8). Para saber qué usa el Vault revisé su `dbparm.ini`:

```powershell
Select-String "C:\Program Files (x86)\PrivateArk\Server\Conf\dbparm.ini" -Pattern "Key|\.pem|\.pvk"
```

```
RecoveryPubKey=C:\IDIRA\Keys\operator\RecPub.key
ServerKey=C:\IDIRA\Keys\operator\Server.key
DatabaseConnectionPasswordFile=C:\IDIRA\Keys\operator\VaultUser.pass
ServerCertificateFile=C:\IDIRA\Keys\operator\Server.pem
ServerPrivateKey=C:\IDIRA\Keys\operator\Server.pvk
RecoveryPrvKey=D:\RecPrv.key
BackupKey=C:\IDIRA\Keys\operator\Backup.key
```

Todo lo que el Vault necesita para operar está en `Keys\operator`, así que esa carpeta se queda. `RecoveryPrvKey` apunta a `D:\RecPrv.key`, una unidad que no existe en el servidor: la llave privada de recuperación solo se conecta en una emergencia, desde el respaldo.

## Permisos de la carpeta de llaves

`icacls` mostró que `BUILTIN\Users` podía leer la carpeta y crear archivos dentro. Cualquier usuario local habría podido copiar `Server.key`, el certificado o los `.pass`. Le quité la herencia y la dejé solo para SYSTEM y Administrators:

```powershell
icacls "C:\IDIRA\Keys" /inheritance:r /grant:r "SYSTEM:(OI)(CI)F" "Administrators:(OI)(CI)F"
icacls "C:\IDIRA\Keys\operator"
```

![Permisos de la carpeta de llaves](../img/05-permisos-llaves.png)

El servicio del Vault corre como SYSTEM, así que el cambio no lo afecta. Lo comprobé reiniciándolo:

```powershell
Restart-Service "PrivateArk Server" -Force
Get-Content "C:\Program Files (x86)\PrivateArk\Server\Logs\italog.log" -Tail 5
```

![Vault después del reinicio](../img/05-vault-reiniciado.png)

Terminó con `ITADB313I Server 15.2.5 (15.2.5.158) is up`. Al final saqué un snapshot de la VM llamado "Vault OK".
