# Inventario de máquinas

Máquinas del grupo en el Proxmox del instituto (nodo `proxmox`, pool `pool-grupo3`). Las dos son clones de la plantilla 118 (`template-debian`, Debian 13).

| VM | Nombre | IP fija | Recursos | Para qué sirve |
| :--- | :--- | :--- | :--- | :--- |
| 119 | **dev.grupo3** | 192.168.195.3/20 | 1 vCPU, 2 GB RAM, PENDIENTE GB de disco | Desarrollo: aquí se programa y se prueba el tablón. |
| 120 | **pro.grupo3** | 192.168.195.13/20 | 1 vCPU, 2 GB RAM, PENDIENTE GB de disco | Producción: aquí está el tablón que usan los usuarios. |

Puerta de enlace: `192.168.200.1`. Antes las dos tenían IP por DHCP (192.168.205.114 y 192.168.205.115).

## 1. Cómo se preparó la plantilla

PENDIENTE: confirmar que se hizo así.

La plantilla 118 es un Debian 13 mínimo. Al instalarlo solo marcamos **servidor SSH** y **utilidades estándar del sistema**, sin entorno de escritorio. Después la actualizamos y comprobamos que el SSH arranca solo:

```
apt update
apt full-upgrade -y
apt install -y openssh-server
systemctl enable --now ssh
```

Comprobación:

```
PENDIENTE: pegar aquí la salida de
cat /etc/debian_version
apt list --upgradable
systemctl is-enabled ssh; systemctl is-active ssh
```

Luego la apagamos y en Proxmox hicimos **More > Convert to template**.

## 2. Los dos clones

Desde la plantilla, **Clone** con modo **Full Clone**:

- 119 `dev.grupo3`
- 120 `pro.grupo3`

Al ser clones, las dos tenían las mismas claves de servidor SSH. En `pro.grupo3` las regeneramos:

```
sudo rm -f /etc/ssh/ssh_host_*
sudo dpkg-reconfigure openssh-server
sudo systemctl restart ssh
```

## 3. IP fija

Lo hicimos desde la consola de Proxmox de cada VM, porque al cambiar la IP se corta el SSH. En `dev.grupo3`, en `/etc/network/interfaces`:

```
auto ens18
iface ens18 inet static
    address 192.168.195.3/20
    gateway 192.168.200.1
```

En `pro.grupo3` igual, con `192.168.195.13/20`. Después:

```
sudo systemctl restart networking
ip -br a
ip route
```

Resultado:

```
PENDIENTE: pegar la salida de ip -br a e ip route de las dos máquinas
```

## 4. Ping entre las dos máquinas

Desde `dev.grupo3`:

```
ping -c 4 192.168.195.13
```

```
PENDIENTE: pegar la salida
```

Desde `pro.grupo3`:

```
ping -c 4 192.168.195.3
```

```
PENDIENTE: pegar la salida
```

## 5. Instantánea `recien-clonada`

En Proxmox, en cada VM: **Snapshots > Take Snapshot**, nombre `recien-clonada`.

PENDIENTE: captura de la pestaña Snapshots de la 119 y de la 120.

Nota: la instantánea la hicimos tarde, cuando las máquinas ya tenían instalado lo de las A1.3 a A1.5, así que no guarda el estado de recién clonada de verdad. Si la VM se estropea, volver a ella deja la máquina como estaba ese día.

## Nota

Hasta el 1 de noviembre trabajamos con unas VM 101 y 102 en un Proxmox local (VirtualBox), con las IP 192.168.50.11 y 192.168.50.12.

