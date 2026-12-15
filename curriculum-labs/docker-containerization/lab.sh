#!/bin/bash
# Laboratorio Docker real: valida sólo recursos identificados por este laboratorio.
# Nunca crea ni elimina recursos automáticamente.

CURRICULUM_LAB_TITLE='Unidad 4: Docker y Containerización — imágenes, contenedores y Compose'

curriculum_lab_step_count() { echo 5; }

curriculum_lab_setup_fixture() {
    mkdir -p "$1"
}

curriculum_lab_step_title() {
    case "$1" in
        1) echo 'Preparar un contexto de imagen aislado' ;;
        2) echo 'Crear el contenido que viajará en la imagen' ;;
        3) echo 'Definir una imagen web etiquetada' ;;
        4) echo 'Construir y ejecutar un contenedor real y aislado' ;;
        5) echo 'Orquestar servicios reales con Docker Compose' ;;
    esac
}

curriculum_lab_step_instruction() {
    local step="$1" lab_dir="$2"
    case "$step" in
        1)
            cat <<EOF
Trabaja únicamente dentro de tu espacio de laboratorio. Crea un contexto para la imagen:

  mkdir -p "$lab_dir/imagen/site"
EOF
            ;;
        2)
            cat <<EOF
Crea el contenido estático que copiará la imagen:

  printf '%s\\n' '<h1>Docker curriculum lab</h1>' > "$lab_dir/imagen/site/index.html"
EOF
            ;;
        3)
            cat <<EOF
Crea "$lab_dir/imagen/Dockerfile". Usa nginx:1.27-alpine, etiqueta la imagen con
com.curriculum.lab=docker-containerization y copia site/index.html al directorio HTML de nginx:

  printf '%s\\n' 'FROM nginx:1.27-alpine' 'LABEL com.curriculum.lab="docker-containerization"' 'COPY site/index.html /usr/share/nginx/html/index.html' > "$lab_dir/imagen/Dockerfile"
EOF
            ;;
        4)
            cat <<EOF
Este paso requiere acceso al daemon Docker mediante el socket montado. Confírmalo con:

  docker info

Después construye y ejecuta de verdad el contenedor. La validación inspeccionará la imagen y el
contenedor en ejecución; no basta registrar comandos. El recurso queda etiquetado, efímero y
publicado sólo en localhost:

  docker build --label com.curriculum.lab=docker-containerization -t curriculum-web:1.0 "$lab_dir/imagen"
  docker run --rm --name curriculum-web --label com.curriculum.lab=docker-containerization -d -p 127.0.0.1:8080:80 curriculum-web:1.0

Tras validar, puedes detener únicamente este recurso con: docker stop curriculum-web
Nunca uses docker system prune, docker container prune ni limpieza global.
EOF
            ;;
        5)
            cat <<EOF
Crea "$lab_dir/compose.yaml" para web y cache. web debe construirse desde ./imagen, publicar sólo
127.0.0.1:8080:80 y llevar la etiqueta del laboratorio. cache debe usar redis:7-alpine y la misma etiqueta:

  printf '%s\\n' 'services:' '  web:' '    build: ./imagen' '    ports:' '      - "127.0.0.1:8080:80"' '    labels:' '      com.curriculum.lab: docker-containerization' '  cache:' '    image: redis:7-alpine' '    labels:' '      com.curriculum.lab: docker-containerization' > "$lab_dir/compose.yaml"

El puerto 8080 lo usó el contenedor del paso anterior. Tras haberlo validado, detén únicamente
ese contenedor para liberar el puerto y luego inicia el proyecto real y aislado; deja los servicios
en marcha para verificar:

  docker stop curriculum-web
  docker compose -p curriculum-docker -f "$lab_dir/compose.yaml" up -d --build

Tras validar, desmonta sólo este proyecto con:

  docker compose -p curriculum-docker -f "$lab_dir/compose.yaml" down
EOF
            ;;
    esac
}

curriculum_lab_step_hint() {
    case "$1" in
        1) echo 'Pista: crea imagen/site debajo del directorio indicado, sin usar /tmp ni /etc.' ;;
        2) echo 'Pista: index.html debe contener exactamente el encabezado mostrado.' ;;
        3) echo 'Pista: son tres líneas: FROM, LABEL y COPY; el destino de COPY es /usr/share/nginx/html/index.html.' ;;
        4) echo 'Pista: docker info debe funcionar; conserva el contenedor curriculum-web ejecutándose hasta verificar.' ;;
        5) echo 'Pista: usa services: con web y cache, labels: en cada servicio y -p curriculum-docker para aislar Compose.' ;;
    esac
}

_docker_lab_daemon_available() {
    "${DOCKER_BIN:-docker}" info >/dev/null 2>&1
}

curriculum_lab_validate_step() {
    local step="$1" lab_dir="$2" file docker_bin="${DOCKER_BIN:-docker}" services web_id cache_id
    case "$step" in
        1)
            [ -d "$lab_dir/imagen/site" ]
            ;;
        2)
            file="$lab_dir/imagen/site/index.html"
            [ -f "$file" ] && [ "$(cat "$file")" = '<h1>Docker curriculum lab</h1>' ]
            ;;
        3)
            file="$lab_dir/imagen/Dockerfile"
            [ -f "$file" ] && [ "$(cat "$file")" = $'FROM nginx:1.27-alpine\nLABEL com.curriculum.lab="docker-containerization"\nCOPY site/index.html /usr/share/nginx/html/index.html' ]
            ;;
        4)
            _docker_lab_daemon_available || return 1
            [ "$("$docker_bin" image inspect curriculum-web:1.0 --format '{{ index .Config.Labels "com.curriculum.lab" }}' 2>/dev/null)" = 'docker-containerization' ] || return 1
            [ "$("$docker_bin" container inspect curriculum-web --format '{{ .State.Running }} {{ index .Config.Labels "com.curriculum.lab" }} {{ .HostConfig.AutoRemove }} {{ (index (index .HostConfig.PortBindings "80/tcp") 0).HostIp }} {{ (index (index .HostConfig.PortBindings "80/tcp") 0).HostPort }}' 2>/dev/null)" = 'true docker-containerization true 127.0.0.1 8080' ]
            ;;
        5)
            file="$lab_dir/compose.yaml"
            [ -f "$file" ] && [ "$(cat "$file")" = $'services:\n  web:\n    build: ./imagen\n    ports:\n      - "127.0.0.1:8080:80"\n    labels:\n      com.curriculum.lab: docker-containerization\n  cache:\n    image: redis:7-alpine\n    labels:\n      com.curriculum.lab: docker-containerization' ] || return 1
            _docker_lab_daemon_available || return 1
            services=$("$docker_bin" compose -p curriculum-docker -f "$file" ps --status running --services 2>/dev/null | sort) || return 1
            [ "$services" = $'cache\nweb' ] || return 1
            web_id=$("$docker_bin" compose -p curriculum-docker -f "$file" ps -q web 2>/dev/null) || return 1
            cache_id=$("$docker_bin" compose -p curriculum-docker -f "$file" ps -q cache 2>/dev/null) || return 1
            [ -n "$web_id" ] && [ -n "$cache_id" ] || return 1
            [ "$("$docker_bin" container inspect "$web_id" --format '{{ .State.Running }} {{ index .Config.Labels "com.curriculum.lab" }} {{ index .Config.Labels "com.docker.compose.project" }} {{ (index (index .HostConfig.PortBindings "80/tcp") 0).HostIp }} {{ (index (index .HostConfig.PortBindings "80/tcp") 0).HostPort }}' 2>/dev/null)" = 'true docker-containerization curriculum-docker 127.0.0.1 8080' ] || return 1
            [ "$("$docker_bin" container inspect "$cache_id" --format '{{ .State.Running }} {{ index .Config.Labels "com.curriculum.lab" }} {{ index .Config.Labels "com.docker.compose.project" }}' 2>/dev/null)" = 'true docker-containerization curriculum-docker' ]
            ;;
        *) return 1 ;;
    esac
}
