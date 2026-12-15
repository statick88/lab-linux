#!/bin/bash
# Laboratorio local: nunca inicia Nginx ni modifica la configuración del sistema.

CURRICULUM_LAB_TITLE='Unidad 10: Nginx y SSL — reverse proxy TLS local'

curriculum_lab_step_count() { echo 5; }

curriculum_lab_setup_fixture() {
    local lab_dir="$1"
    # Sólo reserva el directorio del alumno; ningún artefacto aprobado se crea aquí.
    mkdir -p "$lab_dir"
}

curriculum_lab_step_title() {
    case "$1" in
        1) echo 'Preparar el espacio aislado de Nginx' ;;
        2) echo 'Configurar el reverse proxy local' ;;
        3) echo 'Crear un certificado TLS autofirmado' ;;
        4) echo 'Aplicar cabeceras de seguridad' ;;
        5) echo 'Registrar la comprobación segura de sintaxis' ;;
    esac
}

curriculum_lab_step_instruction() {
    local step="$1" lab_dir="$2"
    case "$step" in
        1)
            cat <<EOF
Trabaja sólo en este directorio. No uses sudo, no cambies /etc/nginx y no inicies servicios.

  mkdir -p "$lab_dir/conf" "$lab_dir/certs" "$lab_dir/evidencias" "$lab_dir/logs"
EOF
            ;;
        2)
            cat <<EOF
Crea $lab_dir/conf/nginx.conf con un bloque events, un bloque http y un servidor TLS en 8443.
El location / debe usar proxy_pass http://127.0.0.1:8080 y reenviar Host,
X-Real-IP, X-Forwarded-For y X-Forwarded-Proto. Declara también:

  ssl_certificate certs/lab.crt;
  ssl_certificate_key certs/lab.key;
  include conf/security-headers.conf;
EOF
            ;;
        3)
            cat <<EOF
Genera una pareja RSA autofirmada local para localhost; no la instales ni la publiques:

  openssl req -x509 -newkey rsa:2048 -nodes -days 7 -subj '/CN=localhost' \\
    -keyout "$lab_dir/certs/lab.key" -out "$lab_dir/certs/lab.crt"
EOF
            ;;
        4)
            cat <<EOF
Crea $lab_dir/conf/security-headers.conf. Como se incluye desde el bloque server,
añade allí estas cabeceras con always:

  Strict-Transport-Security "max-age=31536000; includeSubDomains"
  X-Frame-Options "DENY"
  X-Content-Type-Options "nosniff"
  Content-Security-Policy "default-src 'self'"
EOF
            ;;
        5)
            cat <<EOF
Comprueba únicamente la sintaxis local: no arranques Nginx. Desde el directorio del lab ejecuta:

  nginx -t -p "$lab_dir" -c conf/nginx.conf 2>&1 | tee "$lab_dir/evidencias/nginx-syntax.txt"

La evidencia debe incluir "syntax is ok" y "test is successful".
EOF
            ;;
    esac
}

curriculum_lab_step_hint() {
    case "$1" in
        1) echo 'Pista: conf, certs, evidencias y logs son cuatro directorios hermanos dentro del lab.' ;;
        2) echo 'Pista: proxy_pass debe apuntar literalmente a http://127.0.0.1:8080; no se necesita backend activo para nginx -t.' ;;
        3) echo 'Pista: usa -nodes para que la clave local no pida contraseña y /CN=localhost para el sujeto.' ;;
        4) echo 'Pista: cada add_header debe terminar en always; y estar dentro del bloque server TLS.' ;;
        5) echo 'Pista: nginx -t valida archivos; no uses nginx sin -t ni systemctl.' ;;
    esac
}

_nginx_tls_config() {
    printf '%s/conf/nginx.conf' "$1"
}

_nginx_tls_syntax_check() {
    local lab_dir="$1" nginx_bin="${NGINX_BIN:-nginx}"
    "$nginx_bin" -t -p "$lab_dir" -c conf/nginx.conf >/dev/null 2>&1
}

curriculum_lab_validate_step() {
    local step="$1" lab_dir="$2" config headers cert key evidence subject
    config=$(_nginx_tls_config "$lab_dir")
    headers="$lab_dir/conf/security-headers.conf"
    cert="$lab_dir/certs/lab.crt"
    key="$lab_dir/certs/lab.key"
    evidence="$lab_dir/evidencias/nginx-syntax.txt"

    case "$step" in
        1)
            [ -d "$lab_dir/conf" ] && [ -d "$lab_dir/certs" ] && \
                [ -d "$lab_dir/evidencias" ] && [ -d "$lab_dir/logs" ]
            ;;
        2)
            [ -f "$config" ] && \
                grep -Eq '^[[:space:]]*events[[:space:]]*\{' "$config" && \
                grep -Eq '^[[:space:]]*http[[:space:]]*\{' "$config" && \
                grep -Eq '^[[:space:]]*listen[[:space:]]+8443[[:space:]]+ssl;' "$config" && \
                grep -Fq 'proxy_pass http://127.0.0.1:8080;' "$config" && \
                grep -Fq 'proxy_set_header Host $host;' "$config" && \
                grep -Fq 'proxy_set_header X-Real-IP $remote_addr;' "$config" && \
                grep -Fq 'proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;' "$config" && \
                grep -Fq 'proxy_set_header X-Forwarded-Proto $scheme;' "$config" && \
                grep -Fq 'ssl_certificate certs/lab.crt;' "$config" && \
                grep -Fq 'ssl_certificate_key certs/lab.key;' "$config" && \
                grep -Fq 'include conf/security-headers.conf;' "$config"
            ;;
        3)
            [ -s "$cert" ] && [ -s "$key" ] && \
                openssl x509 -in "$cert" -noout -checkend 0 >/dev/null 2>&1 && \
                subject=$(openssl x509 -in "$cert" -noout -subject 2>/dev/null) && \
                [[ "$subject" == *'CN = localhost'* || "$subject" == *'CN=localhost'* ]] && \
                [ "$(openssl x509 -noout -modulus -in "$cert" 2>/dev/null | openssl md5)" = "$(openssl rsa -noout -modulus -in "$key" 2>/dev/null | openssl md5)" ]
            ;;
        4)
            [ -f "$headers" ] && \
                grep -Fq 'add_header Strict-Transport-Security "max-age=31536000; includeSubDomains" always;' "$headers" && \
                grep -Fq 'add_header X-Frame-Options "DENY" always;' "$headers" && \
                grep -Fq 'add_header X-Content-Type-Options "nosniff" always;' "$headers" && \
                grep -Fq "add_header Content-Security-Policy \"default-src 'self'\" always;" "$headers"
            ;;
        5)
            [ -f "$evidence" ] && \
                grep -Fq 'syntax is ok' "$evidence" && \
                grep -Fq 'test is successful' "$evidence" && \
                _nginx_tls_syntax_check "$lab_dir"
            ;;
        *) return 1 ;;
    esac
}
