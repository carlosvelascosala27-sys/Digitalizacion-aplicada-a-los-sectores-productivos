# A1.4: Endurecer la máquina de producción

**Alumnos:** Carlos Velasco Sala y Anass Belghiti

**Máquina:** pro.grupo3 (VM 120, Proxmox del instituto), IP 192.168.205.115 (DHCP), usuario `c27`

## Entorno

Este documento recoge lo hecho en el Proxmox del instituto. Todas las órdenes se ejecutaron en `pro.grupo3` como `c27` con `sudo`, salvo la comprobación del punto 5, que se hizo desde `dev.grupo3`.

La aplicación no se ha instalado en esta máquina. Node y PostgreSQL ya estaban instalados como preparación para la A1.5.

Paquetes usados en esta práctica:

```
sudo apt-get install -y --no-install-recommends ufw nginx curl
```

Versiones: ufw 0.36.2 y nginx 1.26.3.

## 1. Usuario de servicio

```
sudo useradd --system --no-create-home --shell /usr/sbin/nologin tablon
getent passwd tablon
ls -d /home/tablon
sudo passwd -S tablon
sudo su - tablon
```

Salida:

```
tablon:x:999:989::/home/tablon:/usr/sbin/nologin
ls: no se puede acceder a '/home/tablon': No existe el fichero o el directorio
tablon L 2026-11-12 -1 -1 -1 -1
Actualmente esta cuenta no está disponible.
```

Resultado: no se puede iniciar sesión con `tablon`. No tiene intérprete de órdenes, su contraseña está bloqueada (`L`) y su carpeta personal no existe, aunque `/etc/passwd` muestre la ruta.

## 2. Directorio de la aplicación

```
sudo mkdir -p /opt/tablon
sudo chown tablon:tablon /opt/tablon
sudo chmod 750 /opt/tablon
ls -ld /opt/tablon
```

Salida:

```
drwxr-x--- 2 tablon tablon 4096 nov 12 16:35 /opt/tablon
```

## 3. Cortafuegos

```
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow 22/tcp
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw --force enable
sudo ufw status verbose
```

Salida de `ufw status verbose`:

```
Status: active
Logging: on (low)
Default: deny (incoming), allow (outgoing), disabled (routed)
New profiles: skip

To                         Action      From
--                         ------      ----
22/tcp                     ALLOW IN    Anywhere
80/tcp                     ALLOW IN    Anywhere
443/tcp                    ALLOW IN    Anywhere
22/tcp (v6)                ALLOW IN    Anywhere (v6)
80/tcp (v6)                ALLOW IN    Anywhere (v6)
443/tcp (v6)               ALLOW IN    Anywhere (v6)
```

Después de activarlo, se comprobó que `c27` sigue entrando por SSH con su clave.

## 4. Nginx

```
echo '<h1>pro.grupo3 - pagina de prueba</h1>' | sudo tee /var/www/html/index.html
sudo rm -f /var/www/html/index.nginx-debian.html
sudo systemctl enable --now nginx
systemctl is-active nginx
curl -s -m 5 http://localhost/
```

Salida:

```
active
<h1>pro.grupo3 - pagina de prueba</h1>
```

## 5. Comprobación desde dev.grupo3

En `dev.grupo3`:

```
curl -sS -m 5 http://192.168.205.115:3000
curl -sS -m 5 http://192.168.205.115/
```

Salida:

```
curl: (28) Connection timed out after 5002 milliseconds
<h1>pro.grupo3 - pagina de prueba</h1>
```

Resultado: el puerto 3000 de producción **no responde**, y el 80 sí. El timeout indica que el cortafuegos descarta la conexión, porque un puerto permitido sin servicio la rechazaría de inmediato. Además, nada escucha en el 3000, ya que la aplicación no está instalada.

El puerto 443 queda permitido en el cortafuegos, pero todavía no hay ningún servicio escuchando en él.
