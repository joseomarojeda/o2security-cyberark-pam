# Laboratorio O2SECURITY.COM: instalación de CyberArk PAM 15.2 on-premise

En este repositorio documento cómo instalé CyberArk PAM Self-Hosted 15.2 en mi laboratorio, sobre el dominio `O2SECURITY.COM` que monté antes ([o2security-ad-dns](https://github.com/joseomarojeda/o2security-ad-dns)). Quedaron instalados los cuatro componentes base: Digital Vault, PVWA, CPM y PSM. Cada paso tiene la explicación de lo que hice, los comandos que usé y capturas de cómo quedó. Lo que no salió a la primera también está anotado, con la causa y cómo lo resolví.

En la consola, el producto ya aparece con la marca nueva, "IDIRA by Palo Alto Networks".

![System Health con los cuatro componentes conectados](img/12-17-estado-sistema.png)

## Servidores

| Servidor | IP | Componente | Dominio |
|---|---|---|---|
| `O2SECURITYDC01` | 192.168.100.30 | Controlador de dominio y DNS | `o2security.com` |
| `O2SECURITYV01` | 192.168.100.31 | Digital Vault | Fuera del dominio |
| `O2SECURITYP01` | 192.168.100.32 | PVWA y CPM | `o2security.com` |
| `O2SECURITYPS01` | 192.168.100.33 | PSM | `o2security.com` |

Todos son Windows Server 2025 en VMware. El Vault va en un servidor dedicado que no se une al dominio, como lo pide CyberArk.

![Infraestructura PAM del laboratorio](img/00-infraestructura-pam.png)

## Versiones

| Componente | Versión |
|---|---|
| Digital Vault (Server) | 15.2.5.158 |
| PVWA | 15.2.3 |
| CPM | 15.2.3 |
| PSM | 15.2.2.45 |
| .NET 8 Runtime (servidor del PVWA y el CPM) | 8.0.34 |

## Pasos

Digital Vault

1. [Preparación del servidor del Vault](docs/01-preparacion-vault.md)
2. [Registro DNS, archivo hosts y prerrequisitos](docs/02-prerrequisitos-vault.md)
3. [Generación de las llaves del Vault](docs/03-llaves-vault.md)
4. [Instalación del Digital Vault](docs/04-instalacion-vault.md)
5. [PrivateArk Client y protección de las llaves](docs/05-privateark-client.md)

PVWA y CPM

6. [Preparación del servidor del PVWA](docs/06-preparacion-pvwa.md)
7. [Prerrequisitos del PVWA](docs/07-prerrequisitos-pvwa.md)
8. [Instalación del PVWA](docs/08-instalacion-pvwa.md)
9. [Instalación del CPM](docs/09-instalacion-cpm.md)

PSM

10. [Preparación del servidor del PSM](docs/10-preparacion-psm.md)
11. [Confianza en el certificado del PVWA](docs/11-certificado-pvwa.md)
12. [Instalación del PSM](docs/12-instalacion-psm.md)

Los comandos de cada paso también están juntos en la carpeta [scripts](scripts/), uno por paso. Son mi referencia, no un instalador: hay partes que se hacen con el asistente gráfico y están indicadas como comentario.

## Hallazgos

Anoté 16 problemas en [HALLAZGOS.md](HALLAZGOS.md). Los que más tiempo me costaron fueron del PSM:

- El instalador del PSM trae sus propios Visual C++. Si antes instalas unos más nuevos, truena con el error -5006. En ese servidor no hay que adelantarse.
- Si no le quitas la marca de "descargado de internet" al paquete con `Unblock-File`, uno de los scripts que lanza el instalador se queda esperando una confirmación en una ventana oculta y la instalación se congela en "Installing service...".
- El script de prerrequisitos del PSM pide reiniciar a medio camino. Si lo cortas y lo vuelves a correr sin reiniciar, falla la instalación de RDS.
- Después del hardening del PVWA ya no se puede copiar por RDP. El certificado del PVWA lo saqué desde el PSM con `SslStream`.

## Estructura del repositorio

```
.
├── README.md
├── HALLAZGOS.md
├── docs/      un archivo por paso
├── scripts/   los comandos de cada paso
└── img/       capturas, nombradas por número de paso
```

## Lo que no está en el repositorio

No hay contraseñas, llaves del Vault, licencia ni archivos de instalación de CyberArk. Las pantallas donde se escribía una contraseña no las capturé. Las IPs son de mi red de laboratorio.
