#!/usr/bin/env bash
# Prueba focalizada del laboratorio Docker real con un daemon Docker simulado.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TEST_HOME="$(mktemp -d)"
trap 'rm -rf "$TEST_HOME"' EXIT
export HOME="$TEST_HOME"
export CURRICULUM_LABS_DIR="$ROOT/curriculum-labs"

# El stub permite probar las consultas seguras al daemon sin requerir Docker real.
DOCKER_STUB="$TEST_HOME/docker-stub"
cat > "$DOCKER_STUB" <<'EOF'
#!/usr/bin/env bash
case "$1" in
    info) exit 0 ;;
    image) echo 'docker-containerization' ;;
    container)
        case "${3:-}" in
            curriculum-web)
                if [ "${DOCKER_STUB_MODE:-safe}" = unsafe ]; then
                    echo 'true docker-containerization true 0.0.0.0 8080'
                else
                    echo 'true docker-containerization true 127.0.0.1 8080'
                fi
                ;;
            web-id)
                case "${DOCKER_STUB_MODE:-safe}" in
                    compose-public) echo 'true docker-containerization curriculum-docker 0.0.0.0 8080' ;;
                    compose-unlabelled) echo 'true  curriculum-docker 127.0.0.1 8080' ;;
                    *) echo 'true docker-containerization curriculum-docker 127.0.0.1 8080' ;;
                esac
                ;;
            cache-id)
                if [ "${DOCKER_STUB_MODE:-safe}" = compose-unlabelled ]; then
                    echo 'true  curriculum-docker'
                else
                    echo 'true docker-containerization curriculum-docker'
                fi
                ;;
            *) exit 1 ;;
        esac
        ;;
    compose)
        if [[ " $* " == *' --status running --services '* ]]; then
            printf '%s\n' web cache
        elif [[ " $* " == *' -q web '* ]]; then
            echo web-id
        elif [[ " $* " == *' -q cache '* ]]; then
            echo cache-id
        else
            exit 1
        fi
        ;;
    *) exit 1 ;;
esac
EOF
chmod +x "$DOCKER_STUB"
export DOCKER_BIN="$DOCKER_STUB"

# shellcheck source=../shared/curriculum.sh
source "$ROOT/shared/curriculum.sh"

lab_dir="$HOME/laboratorio/curriculum/docker-containerization"
curriculum_start docker-containerization >/dev/null
[ "$(curriculum_lab_current_step docker-containerization)" = 1 ]
pista | grep -Fq 'imagen/site debajo'
! curriculum_lab_validate_current docker-containerization

# Un contexto incompleto no puede iniciar el laboratorio.
mkdir -p "$lab_dir/imagen"
! curriculum_lab_validate_current docker-containerization
mkdir -p "$lab_dir/imagen/site"
curriculum_lab_validate_current docker-containerization
verificar >/dev/null
[ "$(curriculum_lab_current_step docker-containerization)" = 2 ]

# El contenido de la imagen debe ser exacto.
printf '%s\n' '<h1>contenido inseguro</h1>' > "$lab_dir/imagen/site/index.html"
! curriculum_lab_validate_current docker-containerization
printf '%s\n' '<h1>Docker curriculum lab</h1>' > "$lab_dir/imagen/site/index.html"
verificar >/dev/null
[ "$(curriculum_lab_current_step docker-containerization)" = 3 ]

# La imagen debe usar una base fijada y llevar la etiqueta del laboratorio.
printf '%s\n' 'FROM nginx:latest' > "$lab_dir/imagen/Dockerfile"
! curriculum_lab_validate_current docker-containerization
printf '%s\n' \
  'FROM nginx:1.27-alpine' \
  'LABEL com.curriculum.lab="docker-containerization"' \
  'COPY site/index.html /usr/share/nginx/html/index.html' > "$lab_dir/imagen/Dockerfile"
verificar >/dev/null
[ "$(curriculum_lab_current_step docker-containerization)" = 4 ]

# El paso real exige daemon y rechaza evidencia de un puerto público.
(export DOCKER_BIN=false; ! curriculum_lab_validate_current docker-containerization)
(export DOCKER_STUB_MODE=unsafe; ! curriculum_lab_validate_current docker-containerization)
curriculum_lab_validate_current docker-containerization
verificar >/dev/null
[ "$(curriculum_lab_current_step docker-containerization)" = 5 ]

# Compose exige el manifiesto aislado y ambos servicios activos del proyecto concreto.
printf '%s\n' \
  'services:' \
  '  web:' \
  '    build: ./imagen' \
  '    ports:' \
  '      - "8080:80"' > "$lab_dir/compose.yaml"
! curriculum_lab_validate_current docker-containerization
printf '%s\n' \
  'services:' \
  '  web:' \
  '    build: ./imagen' \
  '    ports:' \
  '      - "127.0.0.1:8080:80"' \
  '    labels:' \
  '      com.curriculum.lab: docker-containerization' \
  '  cache:' \
  '    image: redis:7-alpine' \
  '    labels:' \
  '      com.curriculum.lab: docker-containerization' > "$lab_dir/compose.yaml"
# El estado del daemon, no sólo el manifiesto, debe estar etiquetado y aislado en localhost.
(export DOCKER_STUB_MODE=compose-public; ! curriculum_lab_validate_current docker-containerization)
(export DOCKER_STUB_MODE=compose-unlabelled; ! curriculum_lab_validate_current docker-containerization)
curriculum_lab_validate_current docker-containerization
verificar >/dev/null
[ "$(curriculum_lab_current_step docker-containerization)" = 6 ]
[ "$(cat "$lab_dir/.step")" = 6 ]

echo 'curriculum_docker_test.sh: PASS'
