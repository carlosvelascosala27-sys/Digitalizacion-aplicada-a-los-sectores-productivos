# Actualización del tablón a la versión 1.3.0

**Alumnos:** Carlos Velasco Sala y Anass Belghiti

**Fecha:** 14/12/2026

- `dev.grupo3`: `192.168.203.95`
- `pro.grupo3`: `192.168.203.101`
- Usuario `c27`, con clave SSH.

## 1. PRO: cómo está antes del cambio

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

![Pro antes](captura-pro-antes-1.3.0.png)

```
exit
```

## 2. DEV: hacer el cambio

```
ssh c27@192.168.203.95
```

```
cd ~/tablon-avisos
```

```
nano web/index.html
```

Cambio hecho: DESCRIBIR AQUÍ

```
nano api/package.json
```

Cambiamos `"version"` a `"1.3.0"`. Este número tiene que ser el mismo en todos los comandos.

```
git commit -am "Version 1.3.0"
```

```
git log --oneline -1
```

Salida:

```
PEGAR AQUÍ
```

## 3. DEV: crear el paquete

```
cd ~/tablon-avisos
```

```
VERSION=$(node -p "require('./api/package.json').version")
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

Salida:

```
PEGAR AQUÍ
```

## 4. DEV: copiar el paquete a pro

Seguimos dentro de dev. Primero apuntamos el commit, que hace falta en el paso 5:

```
git -C ~/tablon-avisos log --oneline -1
```

```
ls -l ~/build
```

Tiene que salir `tablon-1.3.0.tgz`.

```
scp ~/build/tablon-1.3.0.tgz c27@192.168.203.101:/tmp/
```

```
exit
```

## 5. PRO: desplegar

```
ssh c27@192.168.203.101
```

```
sha256sum /tmp/tablon-1.3.0.tgz
```

Salida (tiene que ser la misma huella que en dev):

```
PEGAR AQUÍ
```

```
sudo systemctl stop tablon-api
```

```
sudo tar -xzf /tmp/tablon-1.3.0.tgz -C /opt/tablon
```

```
sudo sed -i 's/^APP_VERSION=.*/APP_VERSION=1.3.0/; s/^GIT_COMMIT=.*/GIT_COMMIT=COMMIT/' /opt/tablon/api/.env
```

`COMMIT` es el código corto del paso 2 (el que sale en `git log --oneline -1`).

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
rm /tmp/tablon-1.3.0.tgz
```

## 6. PRO: cómo está después del cambio

```
systemctl status tablon-api --no-pager
```

```
curl http://127.0.0.1/api/version
```

Salida:

```
PEGAR AQUÍ
```

Abrimos en el navegador `http://192.168.203.101` y hacemos captura después del cambio:

![Pro después](captura-pro-despues-1.3.0.png)

```
exit
```

## 7. PC: subirlo a git

```
git clone https://github.com/carlosvelascosala27-sys/Digitalizacion-aplicada-a-los-sectores-productivos.git
```

```
cd Digitalizacion-aplicada-a-los-sectores-productivos
```

Copiamos este archivo y las dos capturas en `infra/`.

```
git add infra/
```

```
git commit -m "Actualizacion a 1.3.0"
```

```
git push
```
