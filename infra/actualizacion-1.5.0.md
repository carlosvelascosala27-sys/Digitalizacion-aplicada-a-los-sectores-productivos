# Actualización del tablón a la versión 1.5.0

**Alumnos:** Carlos Velasco Sala y Anass Belghiti

**Fecha:** 15/12/2026

- `dev.grupo3`: `192.168.203.95`
- `pro.grupo3`: `192.168.203.101`
- Usuario `c27`.

Todos los comandos se copian tal cual, sin cambiar nada. La versión se escribe una sola vez al principio de cada máquina (`VERSION=1.5.0`) y el commit lo saca `git` solo. El commit viaja dentro del paquete, en el archivo `api/COMMIT`, así en pro no hay que escribirlo a mano.

Cada vez que se entra en una máquina hay que volver a lanzar la línea `VERSION=1.5.0`, porque al salir se pierde.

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
VERSION=1.5.0
```

```
cd ~/tablon-avisos
```

```
nano web/index.html
```

Cambio hecho: DESCRIBIR AQUÍ

Para cambiar la versión no usamos `nano`: este comando cambia `package.json` y `package-lock.json` a la vez.

```
cd ~/tablon-avisos/api
```

```
npm version $VERSION --no-git-tag-version --allow-same-version
```

```
grep '"version"' package.json
```

Tiene que salir `"version": "1.5.0"`. Si no, no seguimos.

```
cd ~/tablon-avisos
```

```
git commit -am "Version $VERSION"
```

```
COMMIT=$(git rev-parse --short HEAD)
```

```
echo $COMMIT
```

Salida:

```
PEGAR AQUÍ
```

## 3. DEV: crear el paquete

Seguimos en dev, sin salir (si se sale, hay que repetir `VERSION=1.5.0` y `COMMIT=$(git -C ~/tablon-avisos rev-parse --short HEAD)`).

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
cp api/server.js api/db.js api/package.json api/package-lock.json api/.env.example ~/build/tablon/api/
```

```
echo $COMMIT > ~/build/tablon/api/COMMIT
```

```
cp -r web ~/build/tablon/web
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
tar -czf tablon-$VERSION.tgz -C tablon api web
```

```
sha256sum tablon-$VERSION.tgz
```

Tiene que acabar en `tablon-1.5.0.tgz`. Salida:

```
PEGAR AQUÍ
```

```
exit
```

## 4. MAC: copiar el paquete de dev a pro

Ya en el Mac (`MacBook-Pro-de-Mohamed:~`):

```
VERSION=1.5.0
```

```
scp -3 c27@192.168.203.95:build/tablon-$VERSION.tgz c27@192.168.203.101:/tmp/
```

## 5. PRO: desplegar

```
ssh c27@192.168.203.101
```

```
VERSION=1.5.0
```

```
sha256sum /tmp/tablon-$VERSION.tgz
```

Tiene que salir la misma huella que en dev. Salida:

```
PEGAR AQUÍ
```

```
sudo systemctl stop tablon-api
```

```
sudo tar -xzf /tmp/tablon-$VERSION.tgz -C /opt/tablon
```

```
COMMIT=$(sudo cat /opt/tablon/api/COMMIT)
```

```
echo $COMMIT
```

Tiene que salir el mismo commit que en dev.

```
sudo sed -i "s/^APP_VERSION=.*/APP_VERSION=$VERSION/; s/^GIT_COMMIT=.*/GIT_COMMIT=$COMMIT/" /opt/tablon/api/.env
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
rm /tmp/tablon-$VERSION.tgz
```

## 6. PRO: cómo está después del cambio

```
systemctl status tablon-api --no-pager
```

```
curl http://127.0.0.1/api/version
```

Tiene que salir `"version":"1.5.0"` y el commit de dev. Salida:

```
PEGAR AQUÍ
```

Abrimos en el navegador `http://192.168.203.101` y hacemos captura después del cambio:

![Pro después](captura-pro-despues-1.5.0.png)

```
exit
```

## Si algo falla

- `No existe el fichero` con el `.tgz`: no se ha lanzado `VERSION=1.5.0` en esa máquina, o el `package.json` no dice `1.5.0` (paso 2).
- `Permission denied (publickey)` en el `scp -3`: se ha lanzado desde dev o pro; hay que lanzarlo desde el Mac.
- `502` en el `curl`: la API está arrancando, esperar unos segundos. Si sigue, `sudo journalctl -u tablon-api -n 30`.
