#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../shared/tasks.sh"

output=$(mostrar_tarea 1)
grep -Fq 'Unidad 2: Instalación y Configuración de Ubuntu Server' <<<"$output"
grep -Fq 'Instalar Ubuntu Server LTS en máquina virtual' <<<"$output"
grep -Fq '2.5: Primeros pasos en terminal' <<<"$output"
grep -Fq '25% Lab 2B: Hardening básico completado con evidencias.' <<<"$output"
grep -Fq 'Una instalación bien hecha es la base de un servidor seguro y estable.' <<<"$output"

output=$(mostrar_tarea 2)
grep -Fq 'Unidad 4: Docker y Containerización' <<<"$output"
grep -Fq '4.2: Docker Compose — multi-container, volúmenes, redes, servicios.' <<<"$output"
grep -Fq '30% Docker Compose: Levantar multi-container services con volumes y networks.' <<<"$output"
grep -Fq "Con Docker se acabó el 'en mi máquina funciona'. Portabilidad real." <<<"$output"

[ "$(get_total_tareas)" -eq 4 ]
[ "$(get_tarea_titulo 1)" = 'Unidad 2: Instalación y Configuración de Ubuntu Server' ]
[ "$(get_tarea_titulo 2)" = 'Unidad 4: Docker y Containerización' ]

output=$(mostrar_tarea 3)
grep -Fq 'Unidad 9: Apache HTTP Server' <<<"$output"
grep -Fq '9.3: VirtualHosts y sitios — ServerName, DocumentRoot, habilitar sitios.' <<<"$output"
grep -Fq '30% VirtualHost: Sitio configurado con ServerName y DocumentRoot funcional.' <<<"$output"
grep -Fq 'Apache sigue siendo el rey de los servidores web. Dominarlo es esencial.' <<<"$output"

[ "$(get_total_tareas)" -eq 4 ]
[ "$(get_tarea_titulo 3)" = 'Unidad 9: Apache HTTP Server' ]

output=$(mostrar_tarea 4)
grep -Fq 'Unidad 10: Nginx y SSL' <<<"$output"
grep -Fq '10.2: Reverse Proxy — proxy_pass, load balancing, headers.' <<<"$output"
grep -Fq '25% Security Headers: HSTS, X-Frame-Options, CSP configurados.' <<<"$output"
grep -Fq 'Nginx + SSL es el estándar de la web moderna. Dominarlo es indispensable.' <<<"$output"

[ "$(get_total_tareas)" -eq 4 ]
[ "$(get_tarea_titulo 4)" = 'Unidad 10: Nginx y SSL' ]

[ "$(get_tarea_curriculum_id 1)" = 'ubuntu-server' ]
[ "$(get_tarea_curriculum_id 2)" = 'docker-containerization' ]
[ "$(get_tarea_curriculum_id 3)" = 'apache-http-server' ]
[ "$(get_tarea_curriculum_id 4)" = 'nginx-tls' ]
! get_tarea_curriculum_id 5

# Seleccionar una tarea debe devolver el control al shell para ejecutar el
# comando mostrado y después usar verificar; no puede quedar esperando Enter.
output=$(bash -c '
    source "$1"
    clear() { :; }
    curriculum_start() { printf "START:%s\\n" "$1"; }
    printf "1\\n" | mostrar_menu_tareas
' _ "$SCRIPT_DIR/../shared/tasks.sh")
grep -Fq 'START:ubuntu-server' <<<"$output"
grep -Fq 'Laboratorio activo: ejecuta los comandos mostrados y después usa verificar.' <<<"$output"
! grep -Fq 'Presiona Enter para volver a las tareas...' <<<"$output"

# El menú principal también debe devolver el control al shell al lanzar un lab.
output=$(bash -c '
    source "$1"
    source "$2"
    clear() { :; }
    mostrar_menu_principal() { :; }
    curriculum_restore_legacy_pista() { :; }
    curriculum_start() { printf "START:%s\\n" "$1"; }
    printf "t\\n1\\n" | menu_interactivo
' _ "$SCRIPT_DIR/../shared/tasks.sh" "$SCRIPT_DIR/../shared/interactive.sh")
grep -Fq 'START:ubuntu-server' <<<"$output"
! grep -Fq 'Presiona Enter para continuar...' <<<"$output"

echo 'tasks_menu_test: PASS'
