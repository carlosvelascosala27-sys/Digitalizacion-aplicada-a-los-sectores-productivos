#!/bin/bash
# Despliegue a mano del tablon en pro.grupo3, igual que en la A1.5.
# Uso: ./desplegar.sh 1.1.0 392df60
VERSION=$1
COMMIT=$2
PRO="-o BatchMode=yes -J root@127.0.0.1:2222 root@192.168.50.12"

inicio=$(date +%s)
echo "$(date +%T) empieza el despliegue de la $VERSION"

# 1. Copiar el artefacto a pro
scp -q -o BatchMode=yes -J root@127.0.0.1:2222 tablon-$VERSION.tgz root@192.168.50.12:/tmp/

# 2. Parar, descomprimir encima, cambiar la version en el .env y arrancar
ssh $PRO "
  systemctl stop tablon-api
  tar -xzf /tmp/tablon-$VERSION.tgz -C /opt/tablon
  sed -i 's/^APP_VERSION=.*/APP_VERSION=$VERSION/; s/^GIT_COMMIT=.*/GIT_COMMIT=$COMMIT/' /opt/tablon/api/.env
  chown -R tablon:tablon /opt/tablon
  chmod -R g+rX,o-rwx /opt/tablon
  chmod 600 /opt/tablon/api/.env
  systemctl start tablon-api
  rm -f /tmp/tablon-$VERSION.tgz
"

# 3. Esperar a que /api/version diga la version nueva
until ssh $PRO "curl -s -m 3 http://127.0.0.1:3000/api/version" | grep -q "\"version\":\"$VERSION\""; do sleep 1; done

fin=$(date +%s)
echo "$(date +%T) termina el despliegue de la $VERSION: $((fin - inicio)) s"
ssh $PRO "curl -s http://127.0.0.1:3000/api/version"; echo
