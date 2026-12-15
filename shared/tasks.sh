#!/bin/bash
# Tareas curriculares mostradas desde el menú principal.

TAREAS_TITULOS=(
    'Unidad 2: Instalación y Configuración de Ubuntu Server'
    'Unidad 4: Docker y Containerización'
    'Unidad 9: Apache HTTP Server'
    'Unidad 10: Nginx y SSL'
)

get_total_tareas() {
    echo "${#TAREAS_TITULOS[@]}"
}

get_tarea_curriculum_id() {
    case "$1" in
        1) echo 'ubuntu-server' ;;
        2) echo 'docker-containerization' ;;
        3) echo 'apache-http-server' ;;
        4) echo 'nginx-tls' ;;
        *) return 1 ;;
    esac
}

get_tarea_titulo() {
    local tarea_num="$1"
    local indice=$((tarea_num - 1))
    [ "$indice" -ge 0 ] && [ "$indice" -lt "${#TAREAS_TITULOS[@]}" ] || return 1
    echo "${TAREAS_TITULOS[$indice]}"
}

mostrar_tarea() {
    local tarea_num="$1"

    case "$tarea_num" in
        1)
            cat <<'EOF'
📘 Unidad 2: Instalación y Configuración de Ubuntu Server

🎯 Objetivo
Instalar Ubuntu Server LTS en máquina virtual, configurar el sistema y aplicar hardening básico de seguridad.

📚 Contenido Teórico (5 archivos)
  2.1: Requisitos y preparación — hardware mínimo, BIOS/UEFI, descarga ISO.
  2.2: Instalación paso a paso de Ubuntu Server LTS — particiones y configuración.
  2.3: Configuración inicial — red, hostname, usuarios, SSH.
  2.4: Actualización y seguridad — apt update/upgrade, UFW, fail2ban.
  2.5: Primeros pasos en terminal — navegación, comandos esenciales.

⏱️ Tiempo Estimado: 5 horas teóricas + 2 horas práctica (Lab 1 + Lab 2B)
📊 Nivel: Principiante

⚖️ Rúbrica de Evaluación
  25% Instalación: Ubuntu Server LTS instalado correctamente en VM.
  25% Configuración: Red, hostname y usuarios configurados.
  25% Seguridad: Firewall UFW habilitado, sistema actualizado.
  25% Lab 2B: Hardening básico completado con evidencias.

"Una instalación bien hecha es la base de un servidor seguro y estable."
EOF
            ;;
        2)
            cat <<'EOF'
📘 Unidad 4: Docker y Containerización

🎯 Objetivo
Dominar Docker para crear, ejecutar y orquestar contenedores en entornos de desarrollo y producción.

📚 Contenido Teórico (3 archivos + recursos)
  4.1: Docker fundamentals — imágenes, contenedores, arquitectura, Docker Hub.
  4.2: Docker Compose — multi-container, volúmenes, redes, servicios.
  4.3: DevContainers — desarrollo integrado con contenedores.

⏱️ Tiempo Estimado: 3 horas teóricas + 2 horas práctica (Lab 4B)
📊 Nivel: Intermedio

⚖️ Rúbrica de Evaluación
  30% Contenedores: Crear, ejecutar y gestionar contenedores con Docker.
  30% Docker Compose: Levantar multi-container services con volumes y networks.
  20% Imágenes: Entender diferencias imagen vs contenedor, pull, build.
  20% Lab 4B: Servicio funcional con Docker Compose y evidencias.

"Con Docker se acabó el 'en mi máquina funciona'. Portabilidad real."
EOF
            ;;
        3)
            cat <<'EOF'
📘 Unidad 9: Apache HTTP Server

🎯 Objetivo
Instalar, configurar y asegurar Apache HTTP Server para entornos de producción con VirtualHosts y hardening.

📚 Contenido Teórico (5 archivos)
  9.1: Introducción a Apache — arquitectura, MPM (prefork/worker/event).
  9.2: Configuración, logs y módulos — apache2.conf, error.log, módulos esenciales.
  9.3: VirtualHosts y sitios — ServerName, DocumentRoot, habilitar sitios.
  9.4: Seguridad básica — autenticación, directorios protegidos, hardening headers.
  9.5: Lab práctico — sitio funcional con VirtualHost y evidencias.

⏱️ Tiempo Estimado: 4 horas teóricas + 2 horas práctica (Lab 7)
📊 Nivel: Intermedio

⚖️ Rúbrica de Evaluación
  30% Instalación: Apache instalado y servicio habilitado correctamente.
  30% VirtualHost: Sitio configurado con ServerName y DocumentRoot funcional.
  20% Logs: Revisión de access.log y error.log con interpretación correcta.
  20% Lab 7: VirtualHost funcional con evidencias de sitio publicado.

"Apache sigue siendo el rey de los servidores web. Dominarlo es esencial."
EOF
            ;;
        4)
            cat <<'EOF'
📘 Unidad 10: Nginx y SSL

🎯 Objetivo
Configurar Nginx como servidor web y reverse proxy con SSL/TLS para producción segura.

📚 Contenido Teórico (5 archivos)
  10.1: Introducción a Nginx — arquitectura asíncrona, event loop, vs Apache.
  10.2: Reverse Proxy — proxy_pass, load balancing, headers.
  10.3: SSL con Certbot — HTTPS, Let's Encrypt, certificados self-signed.
  10.4: Hardening y security headers — HSTS, CSP, X-Frame-Options, X-Content-Type.
  10.5: Lab práctico — Reverse proxy + TLS con evidencias.

⏱️ Tiempo Estimado: 4 horas teóricas + 2.5 horas práctica (Lab 8)
📊 Nivel: Intermedio

⚖️ Rúbrica de Evaluación
  25% Reverse Proxy: proxy_pass configurado correctamente hacia servicio backend.
  25% SSL/TLS: HTTPS funcional con certificado válido (Certbot o self-signed).
  25% Security Headers: HSTS, X-Frame-Options, CSP configurados.
  25% Lab 8: Reverse proxy + TLS funcional con evidencias y headers verificados.

"Nginx + SSL es el estándar de la web moderna. Dominarlo es indispensable."
EOF
            ;;
        *)
            return 1
            ;;
    esac
}

mostrar_menu_tareas() {
    local total tarea_num titulo
    total=$(get_total_tareas)

    while true; do
        clear
        echo -e "${CYAN_B}╔══════════════════════════════════════════════════╗"
        echo "║              📘 TAREAS CURRICULARES              ║"
        echo -e "╚══════════════════════════════════════════════════╝${RESET}"
        echo ""

        for ((tarea_num=1; tarea_num<=total; tarea_num++)); do
            titulo=$(get_tarea_titulo "$tarea_num")
            printf '  [%d] 📘 %s\n' "$tarea_num" "$titulo"
        done

        echo ""
        echo "  [0] 🏠 Volver"
        echo ""
        echo -n "  Selecciona una tarea (1-${total}, 0=volver): "
        read -r tarea_num

        case "$tarea_num" in
            0|"") return 0 ;;
            [1-9]|[1-9][0-9])
                if [ "$tarea_num" -ge 1 ] && [ "$tarea_num" -le "$total" ]; then
                    clear
                    curriculum_start "$(get_tarea_curriculum_id "$tarea_num")"
                    CURRICULUM_LAB_LAUNCHED=1
                    echo ""
                    echo "  Laboratorio activo: ejecuta los comandos mostrados y después usa verificar."
                    echo "  Usa pista si necesitas orientación; tareas abre otro laboratorio."
                    return 0
                else
                    error "Opción inválida"
                fi
                ;;
            *) error "Opción inválida" ;;
        esac
    done
}
