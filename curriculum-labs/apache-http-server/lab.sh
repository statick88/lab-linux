#!/bin/bash
# Laboratorio Apache aislado: no modifica /etc, no inicia servicios ni hace peticiones HTTP.

CURRICULUM_LAB_TITLE='Unidad 9: Apache HTTP Server — VirtualHost y hardening local'

curriculum_lab_step_count() { echo 5; }

curriculum_lab_setup_fixture() {
    # Sólo se reserva el directorio del aprendiz; los artefactos válidos los crea él.
    mkdir -p "$1"
}

curriculum_lab_step_title() {
    case "$1" in
        1) echo 'Preparar el espacio aislado de Apache' ;;
        2) echo 'Publicar una página local' ;;
        3) echo 'Configurar el VirtualHost y sus logs' ;;
        4) echo 'Añadir cabeceras de hardening' ;;
        5) echo 'Comprobar la sintaxis sin iniciar Apache' ;;
    esac
}

curriculum_lab_step_instruction() {
    local step="$1" lab_dir="$2"
    case "$step" in
        1)
            cat <<EOF
Trabaja sólo en este directorio. No uses sudo, systemctl, service ni curl: el laboratorio no inicia un servidor ni hace HTTP externo.

  mkdir -p "$lab_dir/conf" "$lab_dir/site/public" "$lab_dir/logs" "$lab_dir/evidencias"
EOF
            ;;
        2)
            cat <<EOF
Crea el contenido que servirá el VirtualHost local:

  printf '%s\\n' '<h1>Apache local seguro</h1>' > "$lab_dir/site/public/index.html"
EOF
            ;;
        3)
            cat <<EOF
Crea "$lab_dir/conf/apache.conf" con esta configuración. Es autónoma y usa sólo rutas del laboratorio:

  cat > "$lab_dir/conf/apache.conf" <<'APACHE'
ServerRoot "$lab_dir"
PidFile "$lab_dir/apache.pid"
Listen 127.0.0.1:8080
LoadModule mpm_event_module /usr/lib/apache2/modules/mod_mpm_event.so
LoadModule authz_core_module /usr/lib/apache2/modules/mod_authz_core.so
LoadModule authz_host_module /usr/lib/apache2/modules/mod_authz_host.so
LoadModule log_config_module /usr/lib/apache2/modules/mod_log_config.so
LoadModule headers_module /usr/lib/apache2/modules/mod_headers.so
ServerName apache-lab.local
<VirtualHost 127.0.0.1:8080>
    ServerName apache-lab.local
    DocumentRoot "$lab_dir/site/public"
    <Directory "$lab_dir/site/public">
        Require all granted
    </Directory>
    ErrorLog "$lab_dir/logs/error.log"
    CustomLog "$lab_dir/logs/access.log" combined
</VirtualHost>
APACHE
EOF
            ;;
        4)
            cat <<EOF
Edita el VirtualHost y añade estas tres líneas antes de </VirtualHost>. No cambies las rutas ni inicies Apache:

    Header always set X-Content-Type-Options "nosniff"
    Header always set X-Frame-Options "DENY"
    Header always set Referrer-Policy "no-referrer"
EOF
            ;;
        5)
            cat <<EOF
Comprueba únicamente la sintaxis de tu archivo local; -t no inicia ni reinicia Apache. Guarda la salida como evidencia:

  apache2ctl -t -f "$lab_dir/conf/apache.conf" 2>&1 | tee "$lab_dir/evidencias/apache-configtest.txt"

La validación vuelve a ejecutar esa comprobación segura y exige que la evidencia contenga Syntax OK.
EOF
            ;;
    esac
}

curriculum_lab_step_hint() {
    case "$1" in
        1) echo 'Pista: crea exactamente conf, site/public, logs y evidencias dentro del directorio mostrado.' ;;
        2) echo 'Pista: el archivo se llama site/public/index.html y contiene sólo el h1 indicado.' ;;
        3) echo 'Pista: conserva Listen en 127.0.0.1:8080: no expone ningún puerto fuera del contenedor.' ;;
        4) echo 'Pista: las cabeceras van dentro de <VirtualHost>, una por línea, y requieren el módulo headers ya cargado.' ;;
        5) echo 'Pista: apache2ctl -t -f analiza el archivo; no uses start, restart, systemctl ni service.' ;;
    esac
}

_apache_lab_config() {
    local lab_dir="$1" hardened="$2"
    cat <<EOF
ServerRoot "$lab_dir"
PidFile "$lab_dir/apache.pid"
Listen 127.0.0.1:8080
LoadModule mpm_event_module /usr/lib/apache2/modules/mod_mpm_event.so
LoadModule authz_core_module /usr/lib/apache2/modules/mod_authz_core.so
LoadModule authz_host_module /usr/lib/apache2/modules/mod_authz_host.so
LoadModule log_config_module /usr/lib/apache2/modules/mod_log_config.so
LoadModule headers_module /usr/lib/apache2/modules/mod_headers.so
ServerName apache-lab.local
<VirtualHost 127.0.0.1:8080>
    ServerName apache-lab.local
    DocumentRoot "$lab_dir/site/public"
    <Directory "$lab_dir/site/public">
        Require all granted
    </Directory>
    ErrorLog "$lab_dir/logs/error.log"
    CustomLog "$lab_dir/logs/access.log" combined
EOF
    if [ "$hardened" = yes ]; then
        cat <<'EOF'
    Header always set X-Content-Type-Options "nosniff"
    Header always set X-Frame-Options "DENY"
    Header always set Referrer-Policy "no-referrer"
EOF
    fi
    echo '</VirtualHost>'
}

_apache_lab_config_matches() {
    local lab_dir="$1" hardened="$2" file="$1/conf/apache.conf" expected actual
    [ -f "$file" ] || return 1
    expected=$(_apache_lab_config "$lab_dir" "$hardened")
    actual=$(cat "$file")
    [ "$actual" = "$expected" ]
}

curriculum_lab_validate_step() {
    local step="$1" lab_dir="$2" file output
    case "$step" in
        1)
            [ -d "$lab_dir/conf" ] && [ -d "$lab_dir/site/public" ] && \
                [ -d "$lab_dir/logs" ] && [ -d "$lab_dir/evidencias" ]
            ;;
        2)
            file="$lab_dir/site/public/index.html"
            [ -f "$file" ] && [ "$(cat "$file")" = '<h1>Apache local seguro</h1>' ]
            ;;
        3) _apache_lab_config_matches "$lab_dir" no ;;
        4) _apache_lab_config_matches "$lab_dir" yes ;;
        5)
            file="$lab_dir/evidencias/apache-configtest.txt"
            _apache_lab_config_matches "$lab_dir" yes && [ -f "$file" ] && \
                grep -Fxq 'Syntax OK' "$file" && \
                output=$(apache2ctl -t -f "$lab_dir/conf/apache.conf" 2>&1) && \
                printf '%s\n' "$output" | grep -Fxq 'Syntax OK'
            ;;
        *) return 1 ;;
    esac
}
