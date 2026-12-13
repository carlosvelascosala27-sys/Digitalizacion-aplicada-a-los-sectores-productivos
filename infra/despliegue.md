# A1.5: Poner el tablón en producción

**Alumnos:** Carlos Velasco Sala y Anass Belghiti

**Máquinas:** dev.grupo3 (VM 119, 192.168.205.114) y pro.grupo3 (VM 120, 192.168.205.115), Proxmox del instituto

**Dominio:** `pro.grupo3`

## Entorno

Este documento recoge lo hecho en el Proxmox del instituto. El aula no tiene DNS para `pro.grupo3`, así que el PC desde el que se comprueba resuelve el dominio con esta línea en `C:\Windows\System32\drivers\etc\hosts`:

```
192.168.205.115 pro.grupo3
```

## 1. Preparar pro.grupo3

Node 20.19.2 y PostgreSQL 17.11 se instalaron en `pro.grupo3`:

```
sudo apt-get install -y --no-install-recommends postgresql nodejs
```

`init.sql` no viaja en el artefacto. Se copió aparte desde `dev.grupo3` a `/tmp/init.sql` de `pro.grupo3`. La contraseña de la base de datos es aleatoria y solo está en el `.env` de producción:

```
cd /tmp
DBPASS=$(head -c 18 /dev/urandom | base64 | tr -dc 'A-Za-z0-9' | head -c 20)
sudo -u postgres psql -v ON_ERROR_STOP=1 -c "CREATE ROLE tablon LOGIN PASSWORD '$DBPASS';"
sudo -u postgres createdb tablon --owner=tablon
PGPASSWORD=$DBPASS psql -v ON_ERROR_STOP=1 -h localhost -U tablon -d tablon -f /tmp/init.sql
rm /tmp/init.sql
```

Resultado: tabla `avisos` con 3 avisos de ejemplo.

## 2. Construir el artefacto en dev.grupo3

En `dev.grupo3`, como `c27`:

```
cd ~/tablon-avisos
VERSION=$(node -p "require('./api/package.json').version")
rm -rf ~/build && mkdir -p ~/build/tablon/api
cp api/server.js api/db.js api/package.json api/package-lock.json api/.env.example ~/build/tablon/api/
cp -r web ~/build/tablon/web
sed -i "s#API_URL: 'http://localhost:3000'#API_URL: 'http://pro.grupo3'#" ~/build/tablon/web/config.js
cd ~/build/tablon/api && npm ci --omit=dev
cd ~/build && tar -czf tablon-$VERSION.tgz -C tablon api web
sha256sum tablon-$VERSION.tgz
```

Resultado: `tablon-1.0.0.tgz` (821 KB), con SHA256 `fb3ec3235d2ba506ac0a0a7eff9c97c02cd9dbe1d925ccf0e20511a3b6173f84`. Contiene `api/`, con sus dependencias de producción, y `web/`. No incluye `.env` ni `init.sql`. El `.tgz` no se sube al repositorio.

## 3. Copiar y desplegar en /opt/tablon

Desde el PC, se trajo el artefacto de `dev.grupo3` y se llevó a `pro.grupo3`:

```
scp c27@192.168.205.114:build/tablon-1.0.0.tgz c27@192.168.205.114:tablon-avisos/db/init.sql .
scp tablon-1.0.0.tgz init.sql tablon-api.service tablon.nginx.conf c27@192.168.205.115:/tmp/
```

En `pro.grupo3`, `sha256sum /tmp/tablon-1.0.0.tgz` dio la misma huella. Después:

```
sudo tar -xzf /tmp/tablon-1.0.0.tgz -C /opt/tablon
printf 'PORT=3000\nENTORNO=produccion\nDB_HOST=localhost\nDB_PORT=5432\nDB_NAME=tablon\nDB_USER=tablon\nDB_PASSWORD=%s\nAPP_VERSION=1.0.0\nGIT_COMMIT=930b528\nMIN_CLIENT_VERSION=0.0.0\n' "$DBPASS" | sudo tee /opt/tablon/api/.env >/dev/null
sudo chown -R tablon:tablon /opt/tablon
sudo chmod -R g+rX,o-rwx /opt/tablon
sudo chmod 600 /opt/tablon/api/.env
sudo usermod -aG tablon www-data
```

`www-data` entra en el grupo `tablon` para que Nginx pueda leer `web/`. El `.env` queda con permisos `600`, así que solo lo lee `tablon`. Se comprobó que `www-data` no puede leerlo.

## 4. Unidad de systemd

Fichero `infra/tablon-api.service`, instalado en `/etc/systemd/system/tablon-api.service`:

```
sudo install -m 644 /tmp/tablon-api.service /etc/systemd/system/tablon-api.service
sudo systemctl daemon-reload
sudo systemctl enable --now tablon-api.service
```

Resultado: `enabled` y `active`. El registro muestra `Version 1.0.0 (930b528) en entorno produccion`.

## 5. Nginx

Fichero `infra/tablon.nginx.conf`, instalado en `/etc/nginx/sites-available/tablon`. Sirve `/opt/tablon/web` y redirige `/api/` a `http://127.0.0.1:3000`:

```
sudo install -m 644 /tmp/tablon.nginx.conf /etc/nginx/sites-available/tablon
sudo ln -sf /etc/nginx/sites-available/tablon /etc/nginx/sites-enabled/tablon
sudo rm -f /etc/nginx/sites-enabled/default
sudo nginx -t
sudo systemctl restart nginx
```

El cortafuegos de la A1.4 no cambia: solo están abiertos el 22, el 80 y el 443. La API solo se alcanza a través de Nginx.

## 6. config.js

Durante la construcción del artefacto (paso 2), `web/config.js` se ajustó a:

```
const CONFIG = {
  API_URL: 'http://pro.grupo3',
};
```

## 7. Reinicio completo

```
sudo systemctl reboot
```

Tras el reinicio, sin tocar nada:

```
for s in postgresql nginx tablon-api ufw; do echo "$s: $(systemctl is-enabled $s) $(systemctl is-active $s)"; done
```

```
postgresql: enabled active
nginx: enabled active
tablon-api: enabled active
ufw: enabled active
```

Resultado: todo vuelve solo después del reinicio.

## 8. Comprobación

Desde el navegador del PC:

- `http://pro.grupo3/api/version`: `{"version":"1.0.0","commit":"930b528","entorno":"produccion","minClientVersion":"0.0.0"}`
- `http://pro.grupo3/`: el tablón muestra los 3 avisos y la versión abajo.

![Tablón en pro.grupo3](captura-tablon-instituto.png)
