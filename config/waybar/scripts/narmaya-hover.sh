#!/usr/bin/env bash
set -euo pipefail

# One-shot hover-triggered butterfly slash animator for Waybar's custom/power.
# Plays a single graceful slash (slash1 -> slash2 -> slash3 -> idle) each time
# the cursor enters Narmaya, then resets once the cursor leaves.

BAR_H=30
BTN_X_MIN=6
BTN_X_MAX=48

get_logical_height() {
    local h scale
    h=$(hyprctl monitors | awk '/^[[:space:]]+[0-9]+x[0-9]+@/{split($1,a,"x"); split(a[2],b,"@"); print b[1]; exit}')
    scale=$(hyprctl monitors | awk '/^[[:space:]]+scale:/{print $2; exit}')
    if [[ -n "${h:-}" && -n "${scale:-}" ]]; then
        awk -v h="$h" -v s="$scale" 'BEGIN{printf "%d", h / s}'
    else
        echo 720
    fi
}

MON_H="$(get_logical_height)"
BTN_Y_MIN=$(( MON_H - BAR_H - 4 ))

emit() {
    printf '{"text":" ","class":"%s","tooltip":"Power Menu (Lock / Suspend / Logout / Reboot / Shutdown)"}\n' "$1"
}

is_hovered() {
    local pos cx cy
    pos="$(hyprctl cursorpos 2>/dev/null)" || return 1
    IFS=', ' read -r cx cy <<< "$pos"
    [[ -n "${cx:-}" && -n "${cy:-}" ]] || return 1
    (( cx >= BTN_X_MIN && cx <= BTN_X_MAX && cy >= BTN_Y_MIN && cy <= MON_H + 2 ))
}

emit "idle"
played=0

while true; do
    if is_hovered; then
        if (( played == 0 )); then
            played=1
            emit "slash1"
            sleep 0.18
            emit "slash2"
            sleep 0.18
            emit "slash3"
            sleep 0.20
            emit "idle"
        fi
        sleep 0.12
    else
        played=0
        sleep 0.14
    fi
done
