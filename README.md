# Laboratorio Interactivo: Administración de Servidores Linux

11 unidades internas progresivas · 110 retos prácticos · evaluación automática · frase secreta oculta. Todo corre en Docker.

> El conteo interno I–XI no equivale por sí solo a las doce unidades oficiales. Consulta el [mapa curricular y de brechas](docs/curriculo.md) para la correspondencia, evidencia y entornos.

> **⚠️ ADVERTENCIA DE SEGURIDAD — usa una VM dedicada y desechable.** No ejecutes este laboratorio en un equipo con datos del host, montajes del host o un demonio Docker compartido. El Compose publicado ejecuta el contenedor con privilegios y monta `/var/run/docker.sock`: no es un sandbox ni Docker-in-Docker. Antes de iniciar, asegúrate de que la VM no contenga datos que debas conservar y que su daemon Docker no sea usado por otras cargas.

> **Reto VIII.10:** el ejercicio de decisión de limpieza usa un inventario sintético y un plan local; no se conecta al daemon Docker ni elimina recursos.

## Quick path

```bash
docker compose version --short
git clone https://github.com/statick88/lab-linux.git
cd lab-linux
export DOCKER_GID="$(stat -c '%g' /var/run/docker.sock)"
docker compose build
docker compose up -d
docker compose exec lab-linux bash
```

Dentro del contenedor: `menu` · `jugar` · `retos` · `tareas` · `evaluar` · `progreso`.

Comprueba Compose antes de la tarea Docker:

```bash
docker compose version --short
```

## Ejecutar la imagen publicada en Docker Hub (x86_64)

Si solo necesitas usar el laboratorio, no hace falta clonar el repositorio. En una VM dedicada y desechable, crea primero el volumen que conserva tu progreso y luego inicia el laboratorio:

```bash
docker volume create lab-data
# En Arch/Omarchy y otros Linux rootful: permite al usuario estudiante acceder al socket.
export DOCKER_GID="$(stat -c '%g' /var/run/docker.sock)"

docker run --name lab --privileged --group-add "$DOCKER_GID" \
  -v lab-data:/home/estudiante/laboratorio \
  -v /var/run/docker.sock:/var/run/docker.sock \
  -it statick/lab-linux:latest bash
```

La imagen publicada contiene `linux/amd64` (x86_64). `--privileged` y el montaje del socket son necesarios para los retos de almacenamiento y Docker; ambos conceden al contenedor control efectivo sobre el daemon Docker del host. `--group-add` incorpora el GID real del socket para que el usuario `estudiante` pueda ejecutar la práctica Docker. No elimines estas opciones si quieres realizar las 11 unidades completas, y no ejecutes este comando en un equipo con datos o cargas que debas preservar.

Al salir con `exit`, el contenedor se detiene y conserva el progreso en `lab-data`. Para reanudarlo, ejecuta `docker start -ai lab`. Para comprobar la plataforma antes de iniciarlo:

```bash
docker manifest inspect statick/lab-linux:latest --verbose
```

## Comandos del contenedor

| Comando | Acción | Alcance |
|---------|--------|---------|
| `menu` | Menú principal con progreso global | Alias |
| `jugar` | Modo interactivo: instrucción → comando → verificar | Alias |
| `unidad <n>` | Seleccionar unidad (ej: `unidad 3`) | Alias |
| `retos` | Ver retos de la unidad actual | Alias |
| `tareas` | Abrir laboratorios curriculares guiados y verificables | Alias |
| `evaluar` | Ejecutar validación y mostrar puntaje | Alias |
| `revelar-frase` | Revelar palabra al completar una unidad | Alias |
| `progreso` | Ver barra de progreso global | Alias |
| `ayuda` | Lista de comandos disponibles | Función |
| `~/bin/lab` | Lanza el menú interactivo desde cualquier ruta | Script |

## Flujo por unidad

```
Seleccionar → Instrucciones → Resolver → Validar → Revelar palabra
    │              │              │           │            │
    ▼              ▼              ▼           ▼            ▼
unidad 2       retos        (terminal)    evaluar    revelar-frase
```

1. **Seleccionar** → `unidad 2` cambia la unidad activa
2. **Instrucciones** → `retos` muestra pistas progresivas
3. **Resolver** → ejecuta comandos en la terminal
4. **Validar** → `evaluar` muestra ✓ PASS / ✗ FAIL por reto
5. **Frase** → `revelar-frase` revela la palabra oculta

## Tareas curriculares

Inicia una tarea:

```bash
tareas
```

Elige su número. El menú vuelve al shell. Ejecuta el comando mostrado y valida cada paso con:

```bash
verificar
```

`comprobar` no existe. Para pedir ayuda usa:

```bash
pista
```

Antes de la tarea Docker, comprueba Compose v2:

```bash
docker compose version --short
```

## Frase secreta

Cada unidad completada revela una palabra. Completa las 11 para descubrir la frase:

```
_ _ _ _ _ _ _ _ _ _ _
```

## Qué aprenderás

| Unidad | Tema | Retos |
|--------|------|:-----:|
| I | Fundamentos de Linux y WSL2 | 10 |
| II | Gestión de paquetes y APT | 10 |
| III | Scripting Bash | 10 |
| IV | Gestión de usuarios | 10 |
| V | Gestión de procesos y servicios | 10 |
| VI | Almacenamiento | 10 |
| VII | Hardening del sistema | 10 |
| VIII | Contenedores con Docker (complementaria) | 10 |
| IX | Servidor web con Nginx | 10 |
| X | Certificados TLS/SSL (complementaria) | 10 |
| XI | Respaldo y recuperación de archivos (complementaria) | 10 |

**Total interno: 110 retos · 11/11 unidades implementadas.** La cobertura frente al brochure oficial, incluidos los temas incompletos, se documenta en el [mapa curricular](docs/curriculo.md).

## Compatibilidad de arquitectura

La imagen se construye y ejecuta en Linux **x86_64** (`linux/amd64`). El laboratorio no fija una plataforma distinta en el `Dockerfile` ni en Compose.

> La Unidad VIII requiere un daemon Docker **rootful** del host. La configuración publicada monta `/var/run/docker.sock`; Docker rootless usa otra ruta y no es compatible sin adaptar `docker-compose.yml`.
>
> Antes de cualquier `docker compose` de esta guía, exporta el grupo del socket: `export DOCKER_GID="$(stat -c '%g' /var/run/docker.sock)"`. Esto permite que `estudiante` ejecute los laboratorios Docker sin convertirlo en root.

## Instalación por sistema operativo

<details>
<summary>macOS</summary>

```bash
brew install --cask docker
git clone https://github.com/statick88/lab-linux.git
cd lab-linux
export DOCKER_GID="$(stat -f '%g' /var/run/docker.sock)"
docker compose build && docker compose up -d
docker compose exec lab-linux bash
```
</details>

<details>
<summary>Ubuntu / Debian</summary>

```bash
sudo apt update && sudo apt install -y docker.io docker-compose-v2
sudo usermod -aG docker $USER
# Cerrar y abrir sesión para aplicar el grupo
git clone https://github.com/statick88/lab-linux.git
cd lab-linux
export DOCKER_GID="$(stat -c '%g' /var/run/docker.sock)"
docker compose build && docker compose up -d
docker compose exec lab-linux bash
```
</details>

<details>
<summary>Fedora</summary>

```bash
sudo dnf -y install dnf-plugins-core
sudo dnf config-manager --add-repo https://download.docker.com/linux/fedora/docker-ce.repo
sudo dnf install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin
sudo systemctl start docker && sudo usermod -aG docker $USER
# Cerrar y abrir sesión para aplicar el grupo
git clone https://github.com/statick88/lab-linux.git
cd lab-linux
export DOCKER_GID="$(stat -c '%g' /var/run/docker.sock)"
docker compose build && docker compose up -d
docker compose exec lab-linux bash
```
</details>

<details>
<summary>Arch Linux / Omarchy (x86_64)</summary>

> Omarchy está basado en Arch Linux, por lo que utiliza estas mismas instrucciones. Emplea una VM dedicada y desechable: el laboratorio se ejecuta con privilegios y expone el daemon Docker del host mediante `/var/run/docker.sock`.

```bash
sudo pacman -Syu --needed docker docker-compose git
sudo systemctl enable --now docker.service
sudo usermod -aG docker "$USER"
# Cierra y vuelve a abrir la sesión para aplicar el nuevo grupo.

docker version
docker compose version --short

git clone https://github.com/statick88/lab-linux.git
cd lab-linux
export DOCKER_GID="$(stat -c '%g' /var/run/docker.sock)"
docker compose build
docker compose up -d
docker compose exec lab-linux bash
```

La configuración predeterminada requiere Docker rootful gestionado por systemd. Después de iniciar el laboratorio, confirma el acceso al socket del host desde el contenedor:

```bash
docker compose exec lab-linux docker version
```

</details>

<details>
<summary>Windows (WSL2)</summary>

```bash
# PowerShell como Administrador:
wsl --install
# Reiniciar el equipo

# Dentro de WSL:
sudo apt update && sudo apt install -y docker.io docker-compose-v2
sudo usermod -aG docker $USER
# Cerrar y abrir sesión de WSL

git clone https://github.com/statick88/lab-linux.git
cd lab-linux
export DOCKER_GID="$(stat -c '%g' /var/run/docker.sock)"
docker compose build && docker compose up -d
docker compose exec lab-linux bash
```
</details>

## Solución de problemas

| Problema | Solución |
|----------|----------|
| Contenedor no inicia | `docker compose logs lab-linux` → `docker compose build --no-cache` |
| Comandos no funcionan | Verificar que estás dentro: `docker compose exec lab-linux bash` |
| Pruebas fallan | directorio debe ser `~/laboratorio`, nombres exactos |
| El acceso al daemon Docker falla | Verifica Docker y `/var/run/docker.sock` en la VM dedicada |
| `docker compose` falla en el host | Instala Compose v2 y ejecuta `docker compose version --short` |
| `docker compose` falla dentro de una imagen iniciada con `docker run` | Actualiza la imagen, recrea el contenedor `lab` y ejecuta `docker compose version --short` |

Con Compose, usa el servicio `lab-linux`; su contenedor es `mi-lab-linux`. Con `docker run`, el contenedor se llama `lab`.

## Arquitectura

```
lab-linux/
├── Dockerfile              # Ubuntu 24.04 + usuario estudiante
├── docker-compose.yml      # Volumen persistente lab-data
├── entrypoint.sh           # Sourcing, aliases y banner
├── shared/                 # Librería compartida
│   ├── common.sh           # Funciones base, FRASES_OCULTAS, carga todos los módulos
│   ├── menu.sh             # Menú principal y navegación
│   ├── interactive.sh      # Funciones interactivas (jugar, evaluar, retos)
│   ├── eval.sh             # Sistema de evaluación
│   ├── colors.sh           # Colores de terminal
│   ├── banner.sh           # Banners visuales
│   └── metrics.sh          # Métricas de progreso
├── units/                  # 11 unidades (I–XI)
│   ├── i/                  # Fundamentos Linux/WSL2
│   ├── ii/                 # Paquetes
│   ├── iii/                # Scripting
│   ├── iv/                 # Usuarios
│   ├── v/                  # Procesos y servicios
│   ├── vi/                 # Almacenamiento
│   ├── vii/                # Hardening
│   ├── viii/               # Docker (complementaria)
│   ├── ix/                 # Nginx
│   ├── x/                  # TLS/SSL (complementaria)
│   └── xi/                 # Respaldo de archivos (complementaria)
├── propuesta-pedagogica.md # Documento del curso
└── README.md               # Este archivo
```

### Cadena de sourcing

```
entrypoint.sh
  └→ common.sh → colors.sh, eval.sh, metrics.sh, menu.sh, banner.sh
  └→ interactive.sh
  └→ crea .bash_aliases + ~/bin/lab
  └→ banner_bienvenida
  └→ exec bash -i

Cada shell nueva:
  .bashrc → .bash_aliases → common.sh + interactive.sh → funciones disponibles
```

## Novedades v1.1.0

- **Comandos interactivos funcionan en cualquier shell**: `menu`, `jugar`, `retos`, `evaluar`, `revelar-frase` ahora usan funciones cargadas desde `shared/interactive.sh` vía `.bash_aliases`
- **Autocompletado Tab habilitado**: instalado `bash-completion` en la imagen base
- **Instrucciones paso a paso claras**: Unidad III (Scripting) muestra comandos en líneas separadas para evitar errores de copiado
- **Validadores robustos**: reto 5 (Permisos 755) ahora verifica el archivo `archivo` del estudiante, no un archivo temporal interno

## Contribuir

Ver [CONTRIBUTING.md](CONTRIBUTING.md) para la estrategia de ramas y flujo de trabajo.

## Autor

**Lic. Diego Medardo Saavedra García, Mg. Sc.**
🌐 https://statick88.github.io
✉️ dsaavedra88@gmail.com

---

*Curso "Fundamentos de Sistemas Operativos y Administración de Servidores en Red"*
