#!/usr/bin/env bash
# Prueba focalizada del laboratorio curricular Nginx/TLS local.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TEST_HOME="$(mktemp -d)"
trap 'rm -rf "$TEST_HOME"' EXIT
export HOME="$TEST_HOME"
export CURRICULUM_LABS_DIR="$ROOT/curriculum-labs"

# El stub permite repetir nginx -t sin un daemon Nginx del host.
NGINX_STUB="$TEST_HOME/nginx-stub"
cat > "$NGINX_STUB" <<'EOF'
#!/usr/bin/env bash
if [ "${NGINX_STUB_MODE:-ok}" = fail ]; then
    echo 'nginx: configuration file conf/nginx.conf test failed'
    exit 1
fi
echo 'nginx: the configuration file conf/nginx.conf syntax is ok'
echo 'nginx: configuration file conf/nginx.conf test is successful'
EOF
chmod +x "$NGINX_STUB"
export NGINX_BIN="$NGINX_STUB"

# shellcheck source=../shared/curriculum.sh
source "$ROOT/shared/curriculum.sh"

lab_dir="$HOME/laboratorio/curriculum/nginx-tls"
curriculum_start nginx-tls >/dev/null
[ "$(curriculum_lab_current_step nginx-tls)" = 1 ]
pista | grep -Fq 'conf, certs, evidencias y logs'
! curriculum_lab_validate_current nginx-tls

# El árbol incompleto no aprueba el aislamiento local.
mkdir -p "$lab_dir/conf" "$lab_dir/certs" "$lab_dir/evidencias"
! curriculum_lab_validate_current nginx-tls
mkdir -p "$lab_dir/logs"
curriculum_lab_validate_current nginx-tls
verificar >/dev/null
[ "$(curriculum_lab_current_step nginx-tls)" = 2 ]

# Un proxy que omite cabeceras de reenvío se rechaza.
cat > "$lab_dir/conf/nginx.conf" <<'EOF'
events {}
http {
    server {
        listen 8443 ssl;
        ssl_certificate certs/lab.crt;
        ssl_certificate_key certs/lab.key;
        include conf/security-headers.conf;
        location / {
            proxy_pass http://127.0.0.1:8080;
        }
    }
}
EOF
! curriculum_lab_validate_current nginx-tls
cat > "$lab_dir/conf/nginx.conf" <<'EOF'
events {}
http {
    server {
        listen 8443 ssl;
        ssl_certificate certs/lab.crt;
        ssl_certificate_key certs/lab.key;
        include conf/security-headers.conf;
        location / {
            proxy_pass http://127.0.0.1:8080;
            proxy_set_header Host $host;
            proxy_set_header X-Real-IP $remote_addr;
            proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto $scheme;
        }
    }
}
EOF
curriculum_lab_validate_current nginx-tls
verificar >/dev/null
[ "$(curriculum_lab_current_step nginx-tls)" = 3 ]

# Un certificado para otro sujeto no sirve como evidencia TLS local.
openssl req -x509 -newkey rsa:2048 -nodes -days 1 -subj '/CN=example.invalid' \
    -keyout "$lab_dir/certs/lab.key" -out "$lab_dir/certs/lab.crt" >/dev/null 2>&1
! curriculum_lab_validate_current nginx-tls
openssl req -x509 -newkey rsa:2048 -nodes -days 1 -subj '/CN=localhost' \
    -keyout "$lab_dir/certs/lab.key" -out "$lab_dir/certs/lab.crt" >/dev/null 2>&1
curriculum_lab_validate_current nginx-tls
verificar >/dev/null
[ "$(curriculum_lab_current_step nginx-tls)" = 4 ]

# Las cabeceras incompletas no aprueban el hardening.
! curriculum_lab_validate_current nginx-tls
cat > "$lab_dir/conf/security-headers.conf" <<'EOF'
add_header Strict-Transport-Security "max-age=31536000; includeSubDomains" always;
add_header X-Frame-Options "DENY" always;
add_header X-Content-Type-Options "nosniff" always;
add_header Content-Security-Policy "default-src 'self'" always;
EOF
curriculum_lab_validate_current nginx-tls
verificar >/dev/null
[ "$(curriculum_lab_current_step nginx-tls)" = 5 ]

# La evidencia forjada no sirve: se repite nginx -t sobre la configuración actual sin arrancar servicios.
printf '%s\n' \
    'nginx: the configuration file conf/nginx.conf syntax is ok' \
    'nginx: configuration file conf/nginx.conf test is successful' \
    > "$lab_dir/evidencias/nginx-syntax.txt"
(export NGINX_STUB_MODE=fail; ! curriculum_lab_validate_current nginx-tls)
(export NGINX_STUB_MODE=ok; curriculum_lab_validate_current nginx-tls)
verificar >/dev/null
[ "$(curriculum_lab_current_step nginx-tls)" = 6 ]

echo 'curriculum_nginx_test.sh: PASS'
