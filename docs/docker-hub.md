# Lab Linux — Docker Hub overview

Laboratorio interactivo de administración de servidores Linux con 11 unidades internas, 110 retos prácticos, evaluación automática y una frase secreta que se revela al completar las unidades.

## Contenido

| Unidad | Tema |
|---|---|
| I | Fundamentos de Linux y WSL2 |
| II | Gestión de paquetes y APT |
| III | Scripting Bash |
| IV | Gestión de usuarios |
| V | Gestión de procesos y servicios |
| VI | Almacenamiento |
| VII | Hardening del sistema |
| VIII | Contenedores con Docker (complementaria) |
| IX | Servidor web con Nginx |
| X | Certificados TLS/SSL (complementaria) |
| XI | Respaldo y recuperación de archivos (complementaria) |

## Inicio rápido (x86_64)

> **Seguridad:** usa una VM dedicada y desechable. Esta imagen requiere modo privilegiado y acceso al daemon Docker del host. No es un sandbox.

```bash
docker pull --platform linux/amd64 statick/lab-linux:latest
docker volume create lab-data
DOCKER_GID="$(stat -c '%g' /var/run/docker.sock)"

docker run --platform linux/amd64 --name lab --privileged --group-add "$DOCKER_GID" \
  -v lab-data:/home/estudiante/laboratorio \
  -v /var/run/docker.sock:/var/run/docker.sock \
  -it statick/lab-linux:latest bash
```

La imagen publicada está disponible para `linux/amd64` (x86_64).

Dentro del contenedor, usa `menu`, `jugar`, `retos`, `tareas`, `evaluar`, `revelar-frase` y `progreso`.

Para una tarea curricular:

```bash
tareas
```

Elige un número. Ejecuta el comando mostrado y valida cada paso con:

```bash
verificar
```

Para la tarea Docker, confirma antes Compose v2:

```bash
docker compose version --short
```

`comprobar` no existe; usa `pista` si necesitas ayuda. El laboratorio conserva el avance en `lab-data`.

## Reanudar y limpiar

```bash
# Reanudar una sesión detenida; conserva el progreso.
docker start -ai lab

# Eliminar la sesión y todo su progreso.
docker rm -f lab
docker volume rm lab-data
```

## Requisitos y seguridad

- Docker rootful con el socket disponible en `/var/run/docker.sock`; `--group-add "$DOCKER_GID"` permite al usuario no root del laboratorio usarlo.
- Docker rootless no funciona con la configuración publicada sin adaptarla.
- El contenedor tiene control efectivo sobre el daemon Docker del host mediante el socket montado.

Consulta el repositorio para la guía completa, instalación mediante Compose y documentación para Arch Linux y Omarchy:

https://github.com/statick88/lab-linux
