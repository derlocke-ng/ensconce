#!/bin/bash
# lib/progress.sh - Progress tracking with auto-resume after reboot

init_progress() {
    mkdir -p "$STATE_DIR"
    [[ -f "$PROGRESS_FILE" ]] || touch "$PROGRESS_FILE"
}

mark_step_done() {
    # a dry run changed nothing, so nothing is done
    [[ "${DRY_RUN:-false}" == "true" ]] && return 0
    init_progress
    if ! grep -qx "$1" "$PROGRESS_FILE" 2>/dev/null; then
        echo "$1" >> "$PROGRESS_FILE"
    fi
    _forget_line "$1" "$STATE_DIR/failed"
}

_forget_line() { # line file
    [[ -f "$2" ]] || return 0
    { grep -vx "$1" "$2" || true; } > "$2.new" && mv -f "$2.new" "$2"
    [[ -s "$2" ]] || rm -f "$2"
}

# A step that failed is not done: the next run tries it again, and until then
# --status and the app say that it failed. (--skip leaves a broken one out.)
mark_step_failed() {
    [[ "${DRY_RUN:-false}" == "true" ]] && return 0
    init_progress
    _forget_line "$1" "$PROGRESS_FILE"
    grep -qx "$1" "$STATE_DIR/failed" 2>/dev/null || echo "$1" >> "$STATE_DIR/failed"
}

is_step_failed() {
    [[ -f "$STATE_DIR/failed" ]] && grep -qx "$1" "$STATE_DIR/failed" 2>/dev/null
}

is_step_done() {
    [[ -f "$PROGRESS_FILE" ]] && grep -qx "$1" "$PROGRESS_FILE" 2>/dev/null
}

mark_pending_reboot() {
    # a dry run started nothing that a reboot would finish
    [[ "${DRY_RUN:-false}" == "true" ]] && return 0
    init_progress
    echo "$1" > "$PENDING_REBOOT_FILE"
    log_info "Progress saved. Run script again after reboot to continue from: $1"
}

check_pending_reboot() {
    if [[ -f "$PENDING_REBOOT_FILE" ]]; then
        local next_step
        next_step=$(cat "$PENDING_REBOOT_FILE")
        # the note is for the run that goes on after the reboot: not for a dry
        # run, nor for one of a few steps (--only, the app's Restore)
        [[ "${DRY_RUN:-false}" == "true" || -n "${ONLY_STEPS[*]:-}" ]] && return 1
        rm -f "$PENDING_REBOOT_FILE"
        log_info "Resuming setup from: $next_step"
        return 0
    fi
    return 1
}

reset_progress() {
    rm -f "$PROGRESS_FILE" "$PENDING_REBOOT_FILE" "$STATE_DIR/failed"
    log_success "Progress reset. Will start fresh on next run."
}

show_progress_status() {
    log_section "Setup Progress Status"
    init_progress

    local step
    for step in "${ALL_STEPS[@]}"; do
        if is_step_done "$step"; then
            echo -e "  ${GREEN}✓${NC} $step"
        elif is_step_failed "$step"; then
            echo -e "  ${RED:-}✗${NC} $step (failed)"
        else
            echo -e "  ${YELLOW}○${NC} $step"
        fi
    done

    echo ""

    if [[ -f "$PENDING_REBOOT_FILE" ]]; then
        log_warn "Pending reboot! Next step: $(cat "$PENDING_REBOOT_FILE")"
    fi

    local completed
    # grep -c prints 0 and fails when nothing is done yet; "|| echo 0" made that "0\n0"
    completed=$(grep -c . "$PROGRESS_FILE" 2>/dev/null) || completed=0
    local total=${#ALL_STEPS[@]}

    if [[ "$completed" -eq "$total" ]]; then
        log_success "All steps completed!"
    else
        log_info "Progress: $completed/$total steps completed"
    fi
}

get_next_step() {
    local step
    for step in "${ALL_STEPS[@]}"; do
        if ! is_step_done "$step"; then
            echo "$step"
            return 0
        fi
    done
    echo "done"
}
