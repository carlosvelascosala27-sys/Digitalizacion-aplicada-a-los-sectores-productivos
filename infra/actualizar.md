# Actualizar el tablón a una versión nueva

Pasos para llevar una versión nueva de `dev.grupo3` a `pro.grupo3` en el Proxmox del instituto. Es lo mismo que la A1.5, pero sobre un `pro` que ya está funcionando.

- `dev.grupo3`: `192.168.205.114`
- `pro.grupo3`: `192.168.205.115`
- Usuario `c27`, entrando con clave SSH.

## 0. Antes de empezar

Levantar los servidores: en Proxmox, **Start** en la VM 119 y en la 120. En pro todo arranca solo (PostgreSQL, Nginx, `tablon-api`). En dev la API no es un servicio y se arranca a mano:

```
cd ~/tablon-avisos/api
nohup node --env-file=.env server.js > ~/api.log 2>&1 &
curl http://localhost:3000/api/version
```

En pro lo comprobamos así:

```
systemctl is-active postgresql nginx tablon-api
```

Las IP van por DHCP y pueden cambiar. Lo miramos en la consola de cada VM en Proxmox (`https://192.168.200.14:8006`):

```
ip -br a
```

Si han cambiado, usamos las nuevas en todos los comandos.

Comprobamos que entramos sin contraseña:

```
ssh c27@192.168.205.114
ssh c27@192.168.205.115
```

En el PC que abre el navegador, `pro.grupo3` tiene que apuntar a pro. En Windows, desde PowerShell como administrador:

```
Add-Content C:\Windows\System32\drivers\etc\hosts "192.168.205.115 pro.grupo3"
```

En Mac, `sudo nano /etc/hosts` y añadimos la misma línea. Si había una línea `127.0.0.1 pro.grupo3` de cuando lo hicimos en local, la borramos.

## 1. Dev: hacer el cambio

```
ssh c27@192.168.205.114
cd ~/tablon-avisos
nano web/index.html
nano api/package.json
git commit -am "Version 1.1.0"
git log --oneline -1
```

En `index.html` cambiamos lo que haga falta. En `package.json` subimos `"version"`, por ejemplo a `1.1.0`. Del `git log` nos quedamos con el commit corto.

## 2. Dev: construir el artefacto

```
cd ~/tablon-avisos
VERSION=$(node -p "require('./api/package.json').version")
rm -rf ~/build/tablon && mkdir -p ~/build/tablon/api
cp api/server.js api/db.js api/package.json api/package-lock.json api/.env.example ~/build/tablon/api/
cp -r web ~/build/tablon/web
sed -i "s#API_URL: 'http://localhost:3000'#API_URL: 'http://pro.grupo3'#" ~/build/tablon/web/config.js
cd ~/build/tablon/api && npm ci --omit=dev
cd ~/build && tar -czf tablon-$VERSION.tgz -C tablon api web
sha256sum tablon-$VERSION.tgz
```

Solo se borra `~/build/tablon`, no los `.tgz`, así nos quedan los de las versiones anteriores para poder volver atrás.

## 3. PC: copiar el artefacto de dev a pro

```
scp -3 c27@192.168.205.114:build/tablon-1.1.0.tgz c27@192.168.205.115:/tmp/
```

Con `-3` la copia pasa por el PC, así dev y pro no necesitan conectarse entre ellas. Para hacerlo, la clave SSH del PC tiene que valer en las dos máquinas.

Si no vale en las dos, lo hacemos en dos pasos:

```
scp c27@192.168.205.114:build/tablon-1.1.0.tgz .
scp tablon-1.1.0.tgz c27@192.168.205.115:/tmp/
```

## 4. Pro: desplegar

```
ssh c27@192.168.205.115
sha256sum /tmp/tablon-1.1.0.tgz
sudo systemctl stop tablon-api
sudo tar -xzf /tmp/tablon-1.1.0.tgz -C /opt/tablon
sudo sed -i 's/^APP_VERSION=.*/APP_VERSION=1.1.0/; s/^GIT_COMMIT=.*/GIT_COMMIT=<commit>/' /opt/tablon/api/.env
sudo chown -R tablon:tablon /opt/tablon
sudo chmod -R g+rX,o-rwx /opt/tablon
sudo chmod 600 /opt/tablon/api/.env
sudo systemctl start tablon-api
rm /tmp/tablon-1.1.0.tgz
```

La huella tiene que ser la misma que en dev. El `.env` no se vuelve a crear, porque ya tiene la contraseña de la base de datos: solo se cambian `APP_VERSION` y `GIT_COMMIT`.

## 5. Comprobar

```
systemctl status tablon-api --no-pager
curl http://127.0.0.1/api/version
```

Y en el navegador del PC: `http://pro.grupo3/`. Tienen que verse el cambio y la versión nueva en el pie.

Si sale `502`, la API está arrancando: esperamos unos segundos. Si no arranca, miramos `sudo journalctl -u tablon-api -n 30`.

## Volver a la versión anterior

Lo mismo que el paso 4, con `tablon-1.0.0.tgz`, `APP_VERSION=1.0.0` y `GIT_COMMIT=930b528`.
