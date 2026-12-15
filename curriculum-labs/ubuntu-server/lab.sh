#!/bin/bash
# Laboratorio simulado: no instala paquetes, no modifica /etc ni inicia servicios.

CURRICULUM_LAB_TITLE='Unidad 2: Ubuntu Server LTS — instalación y hardening simulado'

curriculum_lab_step_count() { echo 5; }

curriculum_lab_setup_fixture() {
    local lab_dir="$1"
    # El fixture sólo reserva el espacio del laboratorio; no crea artefactos válidos.
    mkdir -p "$lab_dir"
}

curriculum_lab_step_title() {
    case "$1" in
        1) echo 'Preparar el árbol de la VM simulada' ;;
        2) echo 'Configurar el hostname' ;;
        3) echo 'Registrar la actualización del sistema' ;;
        4) echo 'Endurecer SSH' ;;
        5) echo 'Aplicar una política UFW simulada' ;;
    esac
}

curriculum_lab_step_instruction() {
    local step="$1" lab_dir="$2"
    case "$step" in
        1)
            cat <<EOF
La VM se representa sólo dentro de este directorio; no uses sudo ni modifiques /etc.

  mkdir -p "$lab_dir/simulacion/etc/ssh" "$lab_dir/evidencias"
EOF
            ;;
        2)
            cat <<EOF
Define un nombre de host claro para el servidor LTS simulado:

  printf '%s\\n' 'ubuntu-lts-lab' > "$lab_dir/simulacion/etc/hostname"
EOF
            ;;
        3)
            cat <<EOF
En una VM real actualizarías APT. Registra ese procedimiento como evidencia sin ejecutarlo:

  printf '%s\\n' 'apt update && apt upgrade -y' > "$lab_dir/evidencias/actualizacion.txt"
EOF
            ;;
        4)
            cat <<EOF
Crea una configuración SSH mínima que desactive el acceso directo de root y la autenticación por contraseña:

  printf '%s\\n' 'PermitRootLogin no' 'PasswordAuthentication no' > "$lab_dir/simulacion/etc/ssh/sshd_config"
EOF
            ;;
        5)
            cat <<EOF
Registra una política UFW restrictiva para la VM simulada, permitiendo sólo OpenSSH:

  printf '%s\\n' 'ufw default deny incoming' 'ufw allow OpenSSH' 'ufw --force enable' > "$lab_dir/evidencias/ufw.rules"
EOF
            ;;
    esac
}

curriculum_lab_step_hint() {
    case "$1" in
        1) echo 'Pista: crea exactamente simulacion/etc/ssh y evidencias bajo el directorio indicado.' ;;
        2) echo 'Pista: el archivo hostname debe contener únicamente ubuntu-lts-lab.' ;;
        3) echo 'Pista: documenta el comando; no ejecutes apt dentro de este ejercicio.' ;;
        4) echo 'Pista: usa dos líneas: PermitRootLogin no y PasswordAuthentication no.' ;;
        5) echo 'Pista: las tres reglas deben estar en el orden mostrado para dejar una evidencia auditable.' ;;
    esac
}

curriculum_lab_validate_step() {
    local step="$1" lab_dir="$2" file
    case "$step" in
        1)
            [ -d "$lab_dir/simulacion/etc/ssh" ] && [ -d "$lab_dir/evidencias" ]
            ;;
        2)
            [ -f "$lab_dir/simulacion/etc/hostname" ] && [ "$(cat "$lab_dir/simulacion/etc/hostname")" = 'ubuntu-lts-lab' ]
            ;;
        3)
            file="$lab_dir/evidencias/actualizacion.txt"
            [ -f "$file" ] && [ "$(cat "$file")" = 'apt update && apt upgrade -y' ]
            ;;
        4)
            file="$lab_dir/simulacion/etc/ssh/sshd_config"
            [ -f "$file" ] && [ "$(cat "$file")" = $'PermitRootLogin no\nPasswordAuthentication no' ]
            ;;
        5)
            file="$lab_dir/evidencias/ufw.rules"
            [ -f "$file" ] && [ "$(cat "$file")" = $'ufw default deny incoming\nufw allow OpenSSH\nufw --force enable' ]
            ;;
        *) return 1 ;;
    esac
}
