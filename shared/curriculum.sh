#!/bin/bash
# Motor genérico para laboratorios curriculares guiados y simulados.

CURRICULUM_HOME="${HOME}/laboratorio/curriculum"
CURRICULUM_LABS_DIR="${CURRICULUM_LABS_DIR:-/opt/curriculum-labs}"

_curriculum_source_lab() {
    local lab_id="$1" lab_file
    lab_file="${CURRICULUM_LABS_DIR}/${lab_id}/lab.sh"

    if [ ! -f "$lab_file" ]; then
        lab_file="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/curriculum-labs/${lab_id}/lab.sh"
    fi

    [ -f "$lab_file" ] || {
        echo "Laboratorio curricular no encontrado: ${lab_id}" >&2
        return 1
    }
    # shellcheck source=/dev/null
    source "$lab_file"
}

curriculum_lab_state_file() {
    printf '%s/%s/.step\n' "$CURRICULUM_HOME" "$1"
}

curriculum_lab_current_step() {
    local state_file step total
    state_file=$(curriculum_lab_state_file "$1")
    total=$(curriculum_lab_step_count)
    step=1
    [ -f "$state_file" ] && read -r step < "$state_file"
    case "$step" in
        ''|*[!0-9]*) step=1 ;;
    esac
    [ "$step" -ge 1 ] && [ "$step" -le $((total + 1)) ] || step=1
    printf '%s\n' "$step"
}

curriculum_lab_setup() {
    local lab_id="$1"
    _curriculum_source_lab "$lab_id" || return 1
    curriculum_lab_setup_fixture "$CURRICULUM_HOME/$lab_id"
}

curriculum_lab_show() {
    local lab_id="$1" step total
    _curriculum_source_lab "$lab_id" || return 1
    curriculum_lab_setup_fixture "$CURRICULUM_HOME/$lab_id" || return 1
    step=$(curriculum_lab_current_step "$lab_id")
    total=$(curriculum_lab_step_count)

    echo ""
    echo "📘 ${CURRICULUM_LAB_TITLE}"
    if [ "$step" -gt "$total" ]; then
        echo "✅ Laboratorio completado. Tus evidencias permanecen en: $CURRICULUM_HOME/$lab_id"
        return 0
    fi

    echo "Paso ${step}/${total}: $(curriculum_lab_step_title "$step")"
    echo ""
    curriculum_lab_step_instruction "$step" "$CURRICULUM_HOME/$lab_id"
    echo ""
    echo "Ejecuta el comando indicado en tu terminal. Después usa: verificar"
    echo "Si necesitas orientación, usa: pista"
}

curriculum_lab_validate_current() {
    local lab_id="$1" step total
    _curriculum_source_lab "$lab_id" || return 1
    curriculum_lab_setup_fixture "$CURRICULUM_HOME/$lab_id" || return 1
    step=$(curriculum_lab_current_step "$lab_id")
    total=$(curriculum_lab_step_count)
    [ "$step" -le "$total" ] || return 0
    curriculum_lab_validate_step "$step" "$CURRICULUM_HOME/$lab_id"
}

curriculum_lab_verify() {
    local lab_id="$1" step total state_file
    _curriculum_source_lab "$lab_id" || return 1
    curriculum_lab_setup_fixture "$CURRICULUM_HOME/$lab_id" || return 1
    step=$(curriculum_lab_current_step "$lab_id")
    total=$(curriculum_lab_step_count)

    if [ "$step" -gt "$total" ]; then
        echo "✅ El laboratorio ya está completado."
        return 0
    fi

    if ! curriculum_lab_validate_step "$step" "$CURRICULUM_HOME/$lab_id"; then
        echo "✘ Aún no supera el paso ${step}. Usa pista y revisa el artefacto simulado."
        return 1
    fi

    state_file=$(curriculum_lab_state_file "$lab_id")
    printf '%s\n' "$((step + 1))" > "$state_file"
    echo "✔ Paso ${step} validado."
    curriculum_lab_show "$lab_id"
}

curriculum_lab_hint() {
    local lab_id="$1" step total
    _curriculum_source_lab "$lab_id" || return 1
    curriculum_lab_setup_fixture "$CURRICULUM_HOME/$lab_id" || return 1
    step=$(curriculum_lab_current_step "$lab_id")
    total=$(curriculum_lab_step_count)
    [ "$step" -le "$total" ] || { echo "El laboratorio ya está completado."; return 0; }
    curriculum_lab_step_hint "$step" "$CURRICULUM_HOME/$lab_id"
}

curriculum_start() {
    local lab_id="$1" legacy_alias="$CURRICULUM_HOME/.legacy-pista-alias"
    mkdir -p "$CURRICULUM_HOME/$lab_id" || return 1
    alias pista > "$legacy_alias" 2>/dev/null || :
    # El laboratorio usa su propia pista mientras está activo; el menú normal restaura el alias previo.
    unalias pista 2>/dev/null || true
    printf '%s\n' "$lab_id" > "$CURRICULUM_HOME/.active-lab"
    curriculum_lab_show "$lab_id"
}

curriculum_restore_legacy_pista() {
    local legacy_alias="$CURRICULUM_HOME/.legacy-pista-alias"
    [ -f "$legacy_alias" ] && source "$legacy_alias"
}

_curriculum_active_lab() {
    local active="$CURRICULUM_HOME/.active-lab"
    [ -f "$active" ] && read -r CURRICULUM_ACTIVE_LAB < "$active"
    [ -n "${CURRICULUM_ACTIVE_LAB:-}" ] || {
        echo "No hay un laboratorio curricular activo. Inicia uno desde tareas." >&2
        return 1
    }
}

verificar() {
    _curriculum_active_lab || return 1
    curriculum_lab_verify "$CURRICULUM_ACTIVE_LAB"
}

pista() {
    _curriculum_active_lab || return 1
    curriculum_lab_hint "$CURRICULUM_ACTIVE_LAB"
}
