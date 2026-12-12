# Hallazgos y dificultades

Aquí voy anotando lo que no salió a la primera, qué lo causó y cómo lo resolví.

| # | Paso | Qué pasó | Causa | Solución |
|---|---|---|---|---|
| 1 | Paso 1 | Con la zona horaria de México ya aplicada, el Vault seguía marcando las 6:33 a. m. cuando eran las 10:35 p. m. | Igual que en el DC, el reloj del sistema arrancó con 8 horas de adelanto. La zona estaba bien. | Configuré el DC como fuente confiable (`w32tm /config /reliable:yes`) y apunté el Vault a él con `w32tm`. `w32tm /query /status` quedó con `Source: 192.168.100.30` y stratum 2. |
| 2 | Paso 1 | Le puse al Vault el nombre `O2SECURITYSERV01`, de 16 caracteres. | Windows corta el nombre NetBIOS a 15 caracteres (quedaba `O2SECURITYSERV0`). | Lo renombré a `O2SECURITYV01` (13 caracteres) antes de instalar nada de CyberArk, porque ese nombre se registra en el PrivateArk Client, en el DNS y en los demás componentes. |
| 3 | Paso 2 | El paquete del Vault que descargué es el build `15.2.5.158`, más nuevo que el que usé de referencia (`15.2.4.117`). | CyberArk publica builds de mantenimiento dentro de la misma versión 15.2. | No cambia la instalación, pero lo dejo anotado: un Vault de DR tendría que usar exactamente el mismo build. |
| 4 | Paso 2 | Después de editar el archivo `hosts` con el Bloc de notas, la línea del DC no aparecía al revisarlo con `Get-Content`. | El cambio no se guardó; el archivo está protegido y el editor tiene que abrirse como administrador. | Agregué la línea con `Add-Content` desde PowerShell como administrador. |
| 5 | Paso 2 | Al revisar los Visual C++ instalados, el x86 estaba en la versión 14.50 pero el x64 era un 2015-2019 versión 14.27. | Ese x64 ya venía en el servidor (probablemente con las VMware Tools) y el instalador x64 actual no se había copiado a `C:\IDIRA`. | Instalé el `VC_redist.x64.exe` actual. La lista quedó con `Visual C++ 2015-2022 Redistributable (x64) - 14.44.35211` en lugar del 2015-2019. |
| 6 | Paso 4 | En la pantalla de hardening la indicación que tenía era "desmarcar la opción", pero el instalador la presenta al revés. | La casilla es "Do not harden the machine": hay que marcarla para que no se aplique el hardening. | La marqué. Dejarla sin marcar habría cerrado el RDP y el único modo de revertirlo es reinstalar Windows. |
