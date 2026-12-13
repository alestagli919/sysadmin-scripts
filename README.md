# 🛠️ Scripts de administración de sistemas

Scripts que uso para automatizar tareas repetitivas de administración en Linux y Windows Server: copias de seguridad, revisión del estado de un servidor, alta masiva de usuarios y diagnóstico de red.

| Script | Sistema | Qué hace |
|---|---|---|
| [`linux/backup.sh`](linux/backup.sh) | Linux | Copia comprimida de carpetas con rotación (borra las antiguas) y log |
| [`linux/healthcheck.sh`](linux/healthcheck.sh) | Linux | Informe rápido: CPU, RAM, disco, servicios caídos y últimos errores |
| [`linux/alta-usuarios.sh`](linux/alta-usuarios.sh) | Linux | Crea usuarios y grupos en lote desde un CSV |
| [`windows/Alta-UsuariosAD.ps1`](windows/Alta-UsuariosAD.ps1) | Windows Server | Crea usuarios de Active Directory en su OU desde un CSV |
| [`red/diagnostico-red.sh`](red/diagnostico-red.sh) | Linux | Comprueba paso a paso IP, puerta de enlace, DNS e Internet |

## Uso rápido

```bash
git clone https://github.com/alestagli919/sysadmin-scripts.git
cd sysadmin-scripts
chmod +x linux/*.sh red/*.sh

sudo ./linux/backup.sh /etc /home        # copia en /var/backups/auto
./linux/healthcheck.sh                    # estado del servidor
sudo ./linux/alta-usuarios.sh linux/usuarios.csv
./red/diagnostico-red.sh
```

Programar la copia todas las noches a las 3:00 con cron:

```
0 3 * * * /opt/sysadmin-scripts/linux/backup.sh /etc /home >> /var/log/backup.log 2>&1
```

En Windows Server (PowerShell como administrador, con el módulo ActiveDirectory):

```powershell
.\windows\Alta-UsuariosAD.ps1 -Csv .\windows\usuarios.csv -Dominio "empresa.local"
```

> Todos los scripts se han probado en Ubuntu 24.04 y Windows Server 2022 en mi [homelab](https://github.com/alestagli919/homelab).
