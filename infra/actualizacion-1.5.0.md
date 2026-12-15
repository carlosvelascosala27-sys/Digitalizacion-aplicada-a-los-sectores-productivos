# Actualización del tablón a la versión 1.5.0

**Alumnos:** Carlos Velasco Sala y Anass Belghiti

**Fecha:** 15/12/2026

- `dev.grupo3`: `192.168.203.95`
- `pro.grupo3`: `192.168.203.101`
- Usuario `c27`.

Todos los comandos se copian tal cual, sin cambiar nada, y se pegan de uno en uno. El commit lo saca `git` solo y viaja dentro del paquete, en el archivo `api/COMMIT`, así en pro no hay que escribirlo a mano.

## 1. PRO: cómo está antes del cambio

Desde el Mac:

```
ssh c27@192.168.203.101
```

```
curl http://127.0.0.1/api/version
```

Salida:

```
PEGAR AQUÍ
```

Abrimos en el navegador `http://192.168.203.101` y hacemos captura antes del cambio:

![Pro antes](captura-pro-antes-1.5.0.png)

```
exit
```

## 2. DEV: hacer el cambio

Desde el Mac:

```
ssh c27@192.168.203.95
```

```
cd ~/tablon-avisos
```

```
nano web/index.html
```

Cambio hecho: en `web/index.html` cambiamos el título de la pestaña (`<title>`) de `Tablón de de de` a `Tablón de de anass`.

Para cambiar la versión no usamos `nano`: este comando cambia `package.json` y `package-lock.json` a la vez.

```
cd ~/tablon-avisos/api
```

```
npm version 1.5.0 --no-git-tag-version --allow-same-version
```

```
grep '"version"' package.json
```

Tiene que salir `"version": "1.5.0"`. Si no, no seguimos.

```
cd ~/tablon-avisos
```

```
git -C ~/tablon-avisos add api/package.json api/package-lock.json
```

`npm version` cambia también `package-lock.json`, y sin este `git add` no entraría en el commit.

```
git -C ~/tablon-avisos commit -am "Version 1.5.0"
```

```
git -C ~/tablon-avisos rev-parse --short HEAD
```

Salida:

```
ea5a0ff
```

En dev quedaron dos commits: `b43f889 Version 1.5.0` (cambio de versión en `package.json` y `package-lock.json`) y `ea5a0ff Version 1.5.0: cambio en index.html` (el cambio del título). El paquete se creó con el último, `ea5a0ff`.

## 3. DEV: crear el paquete

Seguimos en dev.

```
cd ~/tablon-avisos
```

```
rm -rf ~/build/tablon
```

```
mkdir -p ~/build/tablon/api
```

```
cp ~/tablon-avisos/api/server.js ~/tablon-avisos/api/db.js ~/tablon-avisos/api/package.json ~/tablon-avisos/api/package-lock.json ~/tablon-avisos/api/.env.example ~/build/tablon/api/
```

```
git -C ~/tablon-avisos rev-parse --short HEAD > ~/build/tablon/api/COMMIT
```

```
cp -r ~/tablon-avisos/web ~/build/tablon/web
```

```
sed -i "s#API_URL: 'http://localhost:3000'#API_URL: 'http://pro.grupo3'#" ~/build/tablon/web/config.js
```

```
cd ~/build/tablon/api
```

```
npm ci --omit=dev
```

```
cd ~/build
```

```
tar -czf tablon-1.5.0.tgz -C tablon api web
```

```
sha256sum tablon-1.5.0.tgz
```

Tiene que acabar en `tablon-1.5.0.tgz`. Salida:

```
f0791f06cbf26580226d17f2e42e802c50c353d51f8fb2c995e3a3731af23239  tablon-1.5.0.tgz
```

```
exit
```

## 4. MAC: copiar el paquete de dev a pro

Ya en el Mac (`MacBook-Pro-de-Mohamed:~`):

```
scp -3 c27@192.168.203.95:build/tablon-1.5.0.tgz c27@192.168.203.101:/tmp/
```

## 5. PRO: desplegar

```
ssh c27@192.168.203.101
```

```
sha256sum /tmp/tablon-1.5.0.tgz
```

Tiene que salir la misma huella que en dev (`f0791f06...`). Salida:

```
PEGAR AQUÍ
```

```
sudo systemctl stop tablon-api
```

```
sudo tar -xzf /tmp/tablon-1.5.0.tgz -C /opt/tablon
```

```
sudo cat /opt/tablon/api/COMMIT
```

Tiene que salir el mismo commit que en dev: `ea5a0ff`.

```
sudo sed -i "s/^APP_VERSION=.*/APP_VERSION=1.5.0/; s/^GIT_COMMIT=.*/GIT_COMMIT=$(sudo cat /opt/tablon/api/COMMIT)/" /opt/tablon/api/.env
```

```
sudo chown -R tablon:tablon /opt/tablon
```

```
sudo chmod -R g+rX,o-rwx /opt/tablon
```

```
sudo chmod 600 /opt/tablon/api/.env
```

```
sudo systemctl start tablon-api
```

```
rm /tmp/tablon-1.5.0.tgz
```

## 6. PRO: cómo está después del cambio

```
systemctl status tablon-api --no-pager
```

```
curl http://127.0.0.1/api/version
```

Tiene que salir `"version":"1.5.0"` y `"commit":"ea5a0ff"`. Salida:

```
PEGAR AQUÍ
```

Abrimos en el navegador `http://192.168.203.101` y hacemos captura después del cambio:

![Pro después](captura-pro-despues-1.5.0.png)

```
exit
```

## Si algo falla

- `No existe el fichero` con el `.tgz`: el paquete no se ha creado o no se ha copiado. Mirar desde el Mac con `ssh c27@192.168.203.95 ls -l build`.
- Sale `[200~` delante de un comando: se ha pegado mal. Borrar la línea y pegar el comando solo.
- `Permission denied (publickey)` en el `scp -3`: se ha lanzado desde dev o pro; hay que lanzarlo desde el Mac.
- `502` en el `curl`: la API está arrancando, esperar unos segundos. Si sigue, `sudo journalctl -u tablon-api -n 30`.
