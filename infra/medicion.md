# A1.6: Medir el despliegue a mano

**Alumnos:** Carlos Velasco Sala y Anass Belghiti

## Dónde lo hemos hecho

Lo hemos hecho en el Proxmox que tenemos en VirtualBox en el PC de Carlos (nodo `hilario`), con `dev.grupo3` (VM 101) y `pro.grupo3` (VM 102). No pudimos hacerlo en el del instituto porque ese día las VM 119 y 120 no respondían.

Aquí las VM van sin KVM, así que todo es bastante más lento que en el aula. Cuando en la UD4 repitamos la medición con el despliegue automático, tendremos que hacerla en el mismo sitio para poder compararlas.

En la red no existe `grupo3.aula.local`, así que hemos usado nuestro dominio `pro.grupo3`. En el nodo lo añadimos a `/etc/hosts`:

```
192.168.50.12 pro.grupo3
```

## 1. Versión 1.1.0

En `dev.grupo3` hicimos una rama con dos cambios: el título de la web y el número de versión.

```
cd ~/tablon-avisos
git checkout -B version-1.1.0 930b528
sed -i 's#<h1>Tablón de avisos</h1>#<h1>Tablón de avisos del grupo 3</h1>#' web/index.html
sed -i 's#"version": "1.0.0"#"version": "1.1.0"#' api/package.json
git commit -am "Version 1.1.0: titulo del grupo 3"
```

El commit es `392df60`. Después construimos el `.tgz` igual que en la A1.5 y nos quedamos con los dos: `tablon-1.0.0.tgz`, el de la A1.5, y `tablon-1.1.0.tgz`.

Comprobamos qué lleva dentro con `tar tzf`:

```
api/
api/db.js
api/package-lock.json
api/package.json
api/server.js
api/.env.example
web/
web/index.html
web/config.js
web/app.js
web/styles.css
```

También lleva `api/node_modules/`. No lleva `.env`, así que el `.env` de `pro`, que tiene la contraseña de la base de datos, no se sobrescribe. El `config.js` sí viaja, pero ya apunta a `http://pro.grupo3`.

## 2. Testigo

Lo pusimos en el nodo `hilario`, que llega a `pro.grupo3` por la red interna. Es el mismo bucle del enunciado, cambiando el dominio:

```
while true; do
  echo "$(date +%T) $(curl -s -o /dev/null -w '%{http_code}' http://pro.grupo3/api/version)"
  sleep 1
done | tee testigo.txt
```

Estuvo funcionando de 17:20:10 a 17:23:45 y sacó 199 líneas. El resultado está en `testigo.txt`.

## 3. Cómo desplegamos

Seguimos el procedimiento de la A1.5. Para no equivocarnos con el cronómetro, lo metimos todo en un script (`desplegar.sh`) que se lanza desde el PC:

```
./desplegar.sh 1.1.0 392df60
```

Lo que hace:

1. Copia el `.tgz` a `/tmp` de `pro` con `scp`.
2. En `pro`: para `tablon-api`, descomprime el `.tgz` encima de `/opt/tablon` y cambia `APP_VERSION` y `GIT_COMMIT` en el `.env`.
3. Vuelve a poner los permisos (`chown tablon`, `.env` con `600`) y arranca `tablon-api`.
4. Espera a que `/api/version` diga la versión nueva y apunta cuánto ha tardado.

Después de cada despliegue miramos la versión y el `entorno` en `/api/version` y el título de la web.

## 4. Resultados

| Operación | Duración total | Segundos sin servicio |
| :--- | :--- | :--- |
| Desplegar 1.1.0 | 33 s | 18 s |
| Volver a 1.0.0 | 26 s | 14 s |
| Desplegar 1.1.0 otra vez | 22 s | 11 s |

- **Duración total:** desde que empieza el `scp` hasta que `/api/version` devuelve la versión nueva.
- **Segundos sin servicio:** líneas de `testigo.txt` que no son `200`. En los tres casos fueron `502`: Nginx sigue funcionando, pero la API está parada.

Los cortes según el testigo:

- Desplegar 1.1.0: de 17:21:37 a 17:21:56.
- Volver a 1.0.0: de 17:22:26 a 17:22:40.
- Desplegar 1.1.0 otra vez: de 17:23:10 a 17:23:20.

Comprobación después de cada operación:

```
1.1.0 -> {"version":"1.1.0","commit":"392df60","entorno":"produccion",...}  titulo: Tablón de avisos del grupo 3
1.0.0 -> {"version":"1.0.0","commit":"930b528","entorno":"produccion",...}  titulo: Tablón de avisos
1.1.0 -> {"version":"1.1.0","commit":"392df60","entorno":"produccion",...}  titulo: Tablón de avisos del grupo 3
```

La segunda vez que desplegamos la 1.1.0 tardó menos que la primera. Creemos que es porque la máquina ya tenía los ficheros en caché, pero no lo hemos comprobado.

El número que guardamos para la UD4: **unos 11-18 segundos sin servicio por despliegue a mano**, en este Proxmox sin KVM.

## 5. Problemas que hemos encontrado

1. **La versión no está en el `.tgz`, está en el `.env`.** `/api/version` saca la versión de `APP_VERSION` en el `.env` de `pro`, y el `.env` no viaja en el artefacto. Si no la cambias a mano, el testigo sigue dando `200` pero anuncia la versión que no es. Al volver a la 1.0.0 pasa lo mismo: no vuelve sola.
2. **Siempre hay corte.** Hay que parar la API para sustituir los ficheros, y mientras arranca Nginx devuelve `502`. No hemos encontrado forma de hacerlo a mano sin cortar.
3. **Descomprimir encima no borra nada.** Si una versión quita un fichero, se queda el de la versión anterior en `/opt/tablon`. En esta prueba no pasó porque las dos versiones tienen los mismos ficheros, pero puede pasar.
4. **Los permisos se pierden.** Al descomprimir, los ficheros salen con el dueño y los permisos del `.tgz`, así que hay que repetir el `chown` y el `chmod 600` del `.env` cada vez. En la A1.5 se nos quedó el `.env` legible por el grupo de Nginx sin darnos cuenta.
5. **`package-lock.json` no está en git.** Al cambiar de rama para la 1.1.0 se quedó fuera y la primera construcción falló. Tuvimos que recuperarlo y repetirla.
6. **El Proxmox de VirtualBox se colgó.** Se reinició solo mientras arrancábamos `pro`. Al volver, `/etc/hosts` del nodo tenía bytes nulos y hubo que limpiarlo. Además, con las dos VM encendidas a la vez el nodo se queda sin CPU, así que tuvimos que ir de una en una.
7. **El dominio y las IP no son fijos.** No existe `grupo3.aula.local` y las IP del instituto cambian por DHCP, así que hay que tocar `hosts` a mano en cada sitio.
