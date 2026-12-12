# Paso 3. Generación de las llaves del Vault

El Vault cifra todo lo que guarda con llaves que genera uno mismo antes de instalarlo. Se manejan dos juegos:

| Juego | Archivos | Para qué |
|---|---|---|
| Master | `server.key`, `recpub.key`, `recprv.key`, `rndbase.dat` | Emergencias: arranque en modo recuperación, restauraciones y cambio de llaves |
| Operator | `server.key`, `recpub.key`, `rndbase.dat` | El que usa el Vault en el día a día para arrancar y cifrar |

La diferencia es `recprv.key`, la llave privada de recuperación. Con ella y la contraseña de Master se abre todo el Vault, por eso solo va en el juego Master y ese juego se guarda fuera del servidor.

## Comandos utilizados

Antes de empezar saqué un snapshot de la VM llamado "Antes del Vault".

En PowerShell como administrador, desde la carpeta del PA Key Gen:

```powershell
cd "C:\IDIRA\PA Key Gen-Rls-v15.2"
.\PAKeyGen.exe AES-256 RSA-2048 "C:\IDIRA\Keys" /l
```

`AES-256` es el algoritmo de la llave del servidor y `RSA-2048` el de las llaves de recuperación. En la versión 15.2, `PAKeyGen` separa los dos juegos por su cuenta: crea `Keys\master` con las cuatro llaves y `Keys\operator` con las tres que van al servidor.

## Verificación

```powershell
Get-ChildItem "C:\IDIRA\Keys" -Recurse | Select-Object FullName, Length
```

![Llaves generadas](../img/03-llaves-generadas.png)

En `master` quedaron las cuatro llaves y en `operator` tres, sin `recprv.key`.

## Respaldo del juego Master

Copié la carpeta `C:\IDIRA\Keys\master` fuera de la VM. Si esa carpeta se pierde no hay manera de recuperar el Vault en una emergencia. El contenido de las llaves nunca se abre ni se captura.
