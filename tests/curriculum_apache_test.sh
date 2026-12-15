#!/usr/bin/env bash
# Prueba focalizada del laboratorio curricular Apache aislado.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TEST_HOME="$(mktemp -d)"
trap 'rm -rf "$TEST_HOME"' EXIT
export HOME="$TEST_HOME"
export CURRICULUM_LABS_DIR="$ROOT/curriculum-labs"
# shellcheck source=../shared/curriculum.sh
source "$ROOT/shared/curriculum.sh"

lab_dir="$HOME/laboratorio/curriculum/apache-http-server"
curriculum_start apache-http-server >/dev/null
[ "$(curriculum_lab_current_step apache-http-server)" = 1 ]
pista | grep -Fq 'conf, site/public, logs y evidencias'
! curriculum_lab_validate_current apache-http-server

# Un árbol incompleto no aprueba el aislamiento inicial.
mkdir -p "$lab_dir/conf" "$lab_dir/site/public" "$lab_dir/logs"
! curriculum_lab_validate_current apache-http-server
mkdir -p "$lab_dir/evidencias"
verificar >/dev/null
[ "$(curriculum_lab_current_step apache-http-server)" = 2 ]

# Sólo la página esperada puede avanzar.
printf '%s\n' '<h1>contenido inseguro</h1>' > "$lab_dir/site/public/index.html"
! curriculum_lab_validate_current apache-http-server
printf '%s\n' '<h1>Apache local seguro</h1>' > "$lab_dir/site/public/index.html"
verificar >/dev/null
[ "$(curriculum_lab_current_step apache-http-server)" = 3 ]

# El VirtualHost debe conservar logs, loopback y el DocumentRoot local.
_apache_lab_config "$lab_dir" no > "$lab_dir/conf/apache.conf"
curriculum_lab_validate_current apache-http-server
verificar >/dev/null
[ "$(curriculum_lab_current_step apache-http-server)" = 4 ]

# Un VirtualHost sin las tres cabeceras no se acepta.
! curriculum_lab_validate_current apache-http-server
_apache_lab_config "$lab_dir" yes > "$lab_dir/conf/apache.conf"
verificar >/dev/null
[ "$(curriculum_lab_current_step apache-http-server)" = 5 ]

# La evidencia falsificada o ausente no sustituye al configtest local.
! curriculum_lab_validate_current apache-http-server
printf '%s\n' 'Syntax OK' > "$lab_dir/evidencias/apache-configtest.txt"
mkdir -p "$lab_dir/bin"
cat > "$lab_dir/bin/apache2ctl" <<'EOF'
#!/bin/sh
[ "$1" = '-t' ] && [ "$2" = '-f' ] && [ -f "$3" ] || exit 1
printf '%s\n' 'Syntax OK'
EOF
chmod +x "$lab_dir/bin/apache2ctl"
PATH="$lab_dir/bin:$PATH" curriculum_lab_validate_current apache-http-server
PATH="$lab_dir/bin:$PATH" verificar >/dev/null
[ "$(curriculum_lab_current_step apache-http-server)" = 6 ]

echo 'curriculum_apache_test.sh: PASS'
