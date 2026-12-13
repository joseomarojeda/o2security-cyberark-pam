# Paso 11. Confianza en el certificado del PVWA
# Ejecutar en PowerShell como administrador, en el PSM (O2SECURITYPS01).

$tcp = New-Object Net.Sockets.TcpClient("O2SECURITYP01.o2security.com", 443)
$ssl = New-Object Net.Security.SslStream($tcp.GetStream(), $false, ([Net.Security.RemoteCertificateValidationCallback]{ $true }))
$ssl.AuthenticateAsClient("O2SECURITYP01.o2security.com")
$cert = New-Object Security.Cryptography.X509Certificates.X509Certificate2($ssl.RemoteCertificate); $ssl.Close(); $tcp.Close()
$cert | Select-Object Subject, Thumbprint, NotAfter

# Comparar con el Thumbprint en el PVWA:
# Get-ChildItem Cert:\LocalMachine\My | Select-Object Subject, Thumbprint

[IO.File]::WriteAllBytes("C:\pvwa.cer", $cert.Export("Cert"))
Import-Certificate -FilePath C:\pvwa.cer -CertStoreLocation Cert:\LocalMachine\Root

Invoke-WebRequest "https://O2SECURITYP01.o2security.com/PasswordVault/" -UseBasicParsing | Select-Object StatusCode
