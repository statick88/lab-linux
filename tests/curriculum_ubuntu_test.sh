#!/usr/bin/env bash
# Prueba focalizada del laboratorio curricular Ubuntu Server simulado.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TEST_HOME="$(mktemp -d)"
trap 'rm -rf "$TEST_HOME"' EXIT
export HOME="$TEST_HOME"
export CURRICULUM_LABS_DIR="$ROOT/curriculum-labs"
# shellcheck source=../shared/curriculum.sh
source "$ROOT/shared/curriculum.sh"

alias pista='echo legacy-hint'
curriculum_start ubuntu-server >/dev/null
! alias pista >/dev/null 2>&1
curriculum_restore_legacy_pista
alias pista | grep -Fq 'legacy-hint'

lab_dir="$HOME/laboratorio/curriculum/ubuntu-server"
curriculum_start ubuntu-server >/dev/null
[ "$(curriculum_lab_current_step ubuntu-server)" = 1 ]
pista | grep -Fq 'crea exactamente simulacion/etc/ssh'
! curriculum_lab_validate_current ubuntu-server

# Un árbol incompleto no es suficiente para pasar el primer paso.
mkdir -p "$lab_dir/simulacion/etc/ssh"
! curriculum_lab_validate_current ubuntu-server
[ "$(curriculum_lab_current_step ubuntu-server)" = 1 ]

# El artefacto exacto del aprendiz valida y el estado avanza de manera persistente.
mkdir -p "$lab_dir/evidencias"
curriculum_lab_validate_current ubuntu-server
verificar >/dev/null
[ "$(curriculum_lab_current_step ubuntu-server)" = 2 ]

# Un hostname ausente o rechazado no genera estado aprobado.
! curriculum_lab_validate_current ubuntu-server
printf '%s\n' 'servidor-inseguro' > "$lab_dir/simulacion/etc/hostname"
! curriculum_lab_validate_current ubuntu-server
[ "$(curriculum_lab_current_step ubuntu-server)" = 2 ]
printf '%s\n' 'ubuntu-lts-lab' > "$lab_dir/simulacion/etc/hostname"
curriculum_lab_validate_current ubuntu-server
verificar >/dev/null
[ "$(curriculum_lab_current_step ubuntu-server)" = 3 ]

# La tarea 1 abre el runner en lugar de limitarse a imprimir su ficha curricular.
# shellcheck source=../shared/colors.sh
source "$ROOT/shared/colors.sh"
# shellcheck source=../shared/tasks.sh
source "$ROOT/shared/tasks.sh"
clear() { :; }
menu_output=$(printf '1\n\n0\n' | mostrar_menu_tareas)
grep -Fq 'Paso 3/5: Registrar la actualización del sistema' <<<"$menu_output"

echo 'curriculum_ubuntu_test.sh: PASS'
