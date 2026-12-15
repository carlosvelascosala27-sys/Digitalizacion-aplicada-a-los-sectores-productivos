# Actualización del tablón a la versión 1.5.0

**Alumnos:** Carlos Velasco Sala y Anass Belghiti

**Fecha:** 15/12/2026

- `dev.grupo3`: `192.168.203.95`
- `pro.grupo3`: `192.168.203.101`
- Usuario `c27`.

Los comandos se pegan de uno en uno.

## 1. PRO: cómo está antes del cambio

Desde el Mac:

```
ssh c27@192.168.203.101
```

```
curl localhost/api/version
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

```
nano api/package.json
```

Cambiamos `"version"` a `"1.5.0"`. Guardar con Ctrl+O y Enter, salir con Ctrl+X.

```
git commit -am "Version 1.5.0"
```

```
git log --oneline -1
```

Salida:

```
ea5a0ff (HEAD -> main) Version 1.5.0: cambio en index.html
```

## 3. DEV: el tar

Antes del `tar` hay que preparar la carpeta `~/build/tablon` con `api` y `web`. Si no, el `tar` falla con `web: No se puede efectuar stat`.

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
tar -czf /tmp/tablon-1.5.0.tgz -C ~/build/tablon api web
```

```
exit
```

## 4. MAC: copiar de dev a pro

```
scp -3 c27@192.168.203.95:/tmp/tablon-1.5.0.tgz c27@192.168.203.101:/tmp/
```

## 5. PRO: desplegar

```
ssh c27@192.168.203.101
```

```
sudo systemctl stop tablon-api
```

```
sudo tar -xzf /tmp/tablon-1.5.0.tgz -C /opt/tablon
```

```
sudo nano /opt/tablon/api/.env
```

Cambiamos estas dos líneas y guardamos:

```
APP_VERSION=1.5.0
GIT_COMMIT=ea5a0ff
```

```
sudo systemctl start tablon-api
```

## 6. PRO: cómo está después del cambio

```
curl localhost/api/version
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
