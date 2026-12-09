**Alumnos:** Carlos Velasco Sala y Anass Belghiti

## Punto de partida

Hemos mirado el proyecto `proyecto_pistas` de Carlos, que funciona con XAMPP en Windows, y hemos contestado las cuatro preguntas.

1. **Usuario de la base de datos.** El proyecto entra en MySQL con el usuario `root` y la contraseña vacía.
   - **Con usuarios reales:** cualquiera que llegue a la base de datos entra como administrador sin contraseña y puede ver, cambiar o borrar todos los datos, los de las pistas y los de cualquier otra base de datos del servidor.

2. **Qué hay que hacer después de reiniciar.** Hay que abrir el panel de XAMPP y arrancar a mano Apache y MySQL. Si no, la web no funciona.
   - **Con usuarios reales:** si el servidor se reinicia de noche, por un corte de luz o por una actualización, la web se queda caída hasta que alguien se dé cuenta y lo arranque. Mientras tanto nadie puede reservar.

3. **Dónde queda registrado un error.** Provocamos un error en el código PHP y quedó apuntado en el log de errores de Apache:

   ```
   C:\xampp\apache\logs\error.log
   ```

   Las líneas salen con la etiqueta `[php:error]`, la hora, la IP del cliente y el fichero y la línea del error. En `php.ini` aparece `error_log="C:\xampp\php\logs\php_error_log"`, pero esa carpeta no existe, así que PHP lo acaba escribiendo en el `error.log` de Apache.
   - **Con usuarios reales:** el usuario solo ve una página en blanco o un error y no sabe qué ha pasado. Para enterarnos tendríamos que entrar en el PC y abrir el fichero a mano. Nadie nos avisa, y el fichero crece sin límite.

4. **Versión del lenguaje.** Los dos tenemos la misma versión de PHP:

   ```
   PHP 8.2.12 (cli) (built: Oct 24 2023 21:15:15) (ZTS Visual C++ 2019 x64)
   ```

   - **Con usuarios reales:** ahora coincide, pero es casualidad porque cada uno se ha instalado XAMPP por su cuenta. Si el servidor tuviera otra versión, algo que funciona en nuestro PC podría fallar en producción y no nos daríamos cuenta hasta que lo usara alguien.

## Máquinas del grupo (A1.2)

El inventario de las dos máquinas está en [`infra/maquinas.md`](infra/maquinas.md).

