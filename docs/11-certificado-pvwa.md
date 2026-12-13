# Paso 11. Confianza en el certificado del PVWA

Cuando el PSM se registra, se conecta a la API del PVWA por HTTPS. El PVWA tiene el certificado autofirmado que creó el script de prerrequisitos, y si el PSM no confía en él, el registro se cae con "Vault environment creation was aborted". Por eso, antes de instalar el PSM, hay que agregar ese certificado a las entidades raíz de confianza del servidor del PSM.

## Obtener el certificado sin copiar archivos

La forma habitual es exportar el certificado en el PVWA y llevarlo al PSM. En mi caso no se pudo: el hardening del PVWA bloquea el portapapeles y el copiado de archivos en las sesiones de RDP (hallazgo #13).

La solución fue no llevar nada. El PVWA le presenta su certificado a cualquiera que se conecte al puerto 443, así que desde el PSM abrí una conexión TLS al portal y guardé el certificado que entregó. En PowerShell como administrador, en el PSM:

```powershell
$tcp = New-Object Net.Sockets.TcpClient("O2SECURITYP01.o2security.com", 443)
$ssl = New-Object Net.Security.SslStream($tcp.GetStream(), $false, ([Net.Security.RemoteCertificateValidationCallback]{ $true }))
$ssl.AuthenticateAsClient("O2SECURITYP01.o2security.com")
$cert = New-Object Security.Cryptography.X509Certificates.X509Certificate2($ssl.RemoteCertificate); $ssl.Close(); $tcp.Close()
$cert | Select-Object Subject, Thumbprint, NotAfter
```

El callback que regresa `$true` acepta el certificado aunque todavía no sea de confianza; si no, la conexión se rechaza antes de poder leerlo. Para asegurarse de que es el correcto se compara su Thumbprint con el que muestra `Get-ChildItem Cert:\LocalMachine\My` en el PVWA.

![Certificado obtenido del PVWA](../img/11-certificado-pvwa.png)

## Importarlo y probar

```powershell
[IO.File]::WriteAllBytes("C:\pvwa.cer", $cert.Export("Cert"))
Import-Certificate -FilePath C:\pvwa.cer -CertStoreLocation Cert:\LocalMachine\Root
```

![Certificado importado](../img/11-importar-certificado.png)

```powershell
Invoke-WebRequest "https://O2SECURITYP01.o2security.com/PasswordVault/" -UseBasicParsing | Select-Object StatusCode
```

![Prueba HTTPS al PVWA](../img/11-prueba-https.png)

La respuesta 200 confirma que el PSM ya confía en el portal. Al final saqué un snapshot llamado "PSM preparado".
