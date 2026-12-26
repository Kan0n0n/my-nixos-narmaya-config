#!/usr/bin/env bash
set -euo pipefail

# One-shot hover-triggered butterfly slash animator for Waybar's custom/power.
readonly BAR_HEIGHT=30
readonly BTN_X_MIN=6
readonly BTN_X_MAX=48
readonly DEFAULT_MONITOR_HEIGHT=720
readonly HOVER_POLL_SECS=0.12
readonly IDLE_POLL_SECS=0.14
readonly SLASH_FRAME_SECS=0.18
readonly SLASH_END_SECS=0.20

get_logical_height() {
    local raw_height scale
    raw_height="$(hyprctl monitors | awk '/^[[:space:]]+[0-9]+x[0-9]+@/{split($1,a,"x"); split(a[2],b,"@"); print b[1]; exit}')"
    scale="$(hyprctl monitors | awk '/^[[:space:]]+scale:/{print $2; exit}')"

    if [[ -n "${raw_height:-}" && -n "${scale:-}" ]]; then
        awk -v h="$raw_height" -v s="$scale" 'BEGIN{printf "%d", h / s}'
    else
        echo "$DEFAULT_MONITOR_HEIGHT"
    fi
}

emit_state() {
    printf '{"text":" ","class":"%s","tooltip":"Power Menu (Lock / Suspend / Logout / Reboot / Shutdown)"}\n' "$1"
}

is_hovered() {
    local btn_y_min="$1" mon_h="$2"
    local pos cx cy
    pos="$(hyprctl cursorpos 2>/dev/null)" || return 1
    IFS=', ' read -r cx cy <<< "$pos"
    [[ "${cx:-}" =~ ^-?[0-9]+$ && "${cy:-}" =~ ^-?[0-9]+$ ]] || return 1
    (( cx >= BTN_X_MIN && cx <= BTN_X_MAX && cy >= btn_y_min && cy <= mon_h + 2 ))
}

play_slash_animation() {
    emit_state "slash1"
    sleep "$SLASH_FRAME_SECS"
    emit_state "slash2"
    sleep "$SLASH_FRAME_SECS"
    emit_state "slash3"
    sleep "$SLASH_END_SECS"
    emit_state "idle"
}

main() {
    local mon_h btn_y_min played=0
    mon_h="$(get_logical_height)"
    btn_y_min=$(( mon_h - BAR_HEIGHT - 4 ))

    emit_state "idle"
    while true; do
        if is_hovered "$btn_y_min" "$mon_h"; then
            if (( played == 0 )); then
                played=1
                play_slash_animation
            fi
            sleep "$HOVER_POLL_SECS"
        else
            played=0
            sleep "$IDLE_POLL_SECS"
        fi
    done
}

main "$@"
