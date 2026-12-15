# Actualización del tablón a la versión 1.8.0

- `dev.grupo3`: `192.168.203.95`
- `pro.grupo3`: `192.168.203.101`
- Cambio: en `web/index.html`, el `<h1>` pasa de `Tablón o` a `Tablón o2`.
- Commit: `7e47d23`

## 1. PRO: antes del cambio

```
ssh c27@192.168.203.101
```

```
curl localhost/api/version
```

```
{"version":"1.7.0","commit":"5adb4d7","entorno":"produccion","minClientVersion":"0.0.0"}
```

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

```
nano api/package.json
```

```
git commit -am "Version 1.8.0"
```

```
git log --oneline -1
```

```
7e47d23 (HEAD -> main) Version 1.8.0
```

## 3. DEV: el tar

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
tar -czf /tmp/tablon-1.8.0.tgz -C ~/build/tablon api web
```

```
exit
```

## 4. MAC: copiar de dev a pro

```
scp -3 c27@192.168.203.95:/tmp/tablon-1.8.0.tgz c27@192.168.203.101:/tmp/
```

## 5. PRO: desplegar

```
ssh c27@192.168.203.101
```

```
sudo systemctl stop tablon-api
```

```
sudo tar -xzf /tmp/tablon-1.8.0.tgz -C /opt/tablon
```

```
sudo nano /opt/tablon/api/.env
```

```
APP_VERSION=1.8.0
GIT_COMMIT=7e47d23
```

```
sudo systemctl start tablon-api
```

```
curl localhost/api/version
```

```
{"version":"1.8.0","commit":"7e47d23","entorno":"produccion","minClientVersion":"0.0.0"}
```

En `http://pro.grupo3` tiene que salir `Tablón o2`.
