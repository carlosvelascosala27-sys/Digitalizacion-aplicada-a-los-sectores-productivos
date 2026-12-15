# Digitalización aplicada a los sectores productivos

Repositorio de la práctica de la asignatura Digitalización aplicada a los sectores productivos (2º DAM).

**Alumnos:**
- Carlos Velasco Sala
- Anass Belghiti

## Contenido

| Ruta | Descripción |
| :--- | :--- |
| `bitacora.md` | Bitácora de la práctica A1.1 (punto de partida). |
| `infra/maquinas.md` | Inventario de máquinas del grupo (A1.2). |
| `infra/acceso.md` | Acceso y entorno de desarrollo (A1.3). |
| `infra/produccion.md` | Endurecimiento de la máquina de producción (A1.4). |
| `infra/despliegue.md` | Despliegue del tablón en producción (A1.5). |
| `infra/tablon-api.service` | Unidad de systemd de la API (A1.5). |
| `infra/tablon.nginx.conf` | Configuración de Nginx para `pro.grupo3` (A1.5). |
| `infra/actualizar.md` | Cómo llevar una versión nueva de dev a pro. |
| `infra/actualizacion-1.5.0.md` | Actualización del tablón a la versión 1.5.0, paso a paso. |
| `infra/actualizacion-1.8.0.md` | Actualización del tablón a la versión 1.8.0, paso a paso. |
| `infra/medicion.md` | Medición del despliegue a mano (A1.6). |
| `infra/desplegar.sh` | Script del despliegue a mano (A1.6). |
| `infra/testigo.txt` | Salida del testigo durante los despliegues (A1.6). |

## Estado de las actividades

- **A1.1:** completada en `bitacora.md`.
- **A1.2:** inventario de máquinas en `infra/maquinas.md`.
- **A1.3:** documentada en `infra/acceso.md`, en el Proxmox del instituto.
- **A1.4:** documentada en `infra/produccion.md`, en el Proxmox del instituto.
- **A1.5:** documentada en `infra/despliegue.md`, en el Proxmox del instituto. El tablón funciona en `http://pro.grupo3` con `entorno: produccion`.
- **A1.6:** documentada en `infra/medicion.md`, en el Proxmox local de VirtualBox.
