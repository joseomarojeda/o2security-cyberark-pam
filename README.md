# Laboratorio O2SECURITY.COM: instalación de CyberArk PAM 15.2 on-premise

En este repositorio documento la instalación de CyberArk PAM Self-Hosted 15.2 sobre el dominio `O2SECURITY.COM` que monté antes ([o2security-ad-dns](https://github.com/joseomarojeda/o2security-ad-dns)). Cada paso tiene su explicación, los comandos que usé y capturas de cómo quedó.

> Documento en construcción. Se completa conforme avanza el laboratorio.

## Pasos

1. [Preparación del servidor del Vault](docs/01-preparacion-vault.md)
2. [Registro DNS, archivo hosts y prerrequisitos](docs/02-prerrequisitos-vault.md)
3. [Generación de las llaves del Vault](docs/03-llaves-vault.md)
4. [Instalación del Digital Vault](docs/04-instalacion-vault.md)
5. [PrivateArk Client y protección de las llaves](docs/05-privateark-client.md)
6. [Preparación del servidor del PVWA](docs/06-preparacion-pvwa.md)
7. [Prerrequisitos del PVWA](docs/07-prerrequisitos-pvwa.md)
8. [Instalación del PVWA](docs/08-instalacion-pvwa.md)
9. [Instalación del CPM](docs/09-instalacion-cpm.md)
10. [Preparación del servidor del PSM](docs/10-preparacion-psm.md)
11. [Confianza en el certificado del PVWA](docs/11-certificado-pvwa.md)
12. [Instalación del PSM](docs/12-instalacion-psm.md)

Los problemas que encontré en el camino están en [HALLAZGOS.md](HALLAZGOS.md).
