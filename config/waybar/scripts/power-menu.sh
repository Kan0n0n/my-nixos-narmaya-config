#!/usr/bin/env bash
set -euo pipefail

readonly THEME_PATH="$HOME/.config/rofi/power-menu.rasi"
readonly ICON_PATH="$HOME/.config/mako/narmaya-icon.png"

readonly OPT_LOCK="L O C K                     󰌾"
readonly OPT_LOGOUT="L O G O U T                 󰍃"
readonly OPT_SUSPEND="S U S P E N D               󰤄"
readonly OPT_HIBERNATE="H I B E R N A T E           󰒲"
readonly OPT_SHUTDOWN="S H U T D O W N             󰐥"
readonly OPT_REBOOT="R E B O O T                 󰜉"

lock_screen() {
    if [[ -f /etc/pam.d/hyprlock ]]; then
        exec hyprlock
    fi
    notify-send -u critical -i "$ICON_PATH" \
        "hyprlock blocked" \
        "Add security.pam.services.hyprlock = {}; to configuration.nix first!"
}

main() {
    # Toggle off cleanly if rofi is already open.
    if pkill -x rofi 2>/dev/null; then
        exit 0
    fi

    local choice
    choice="$(printf '%s\n' \
        "$OPT_LOCK" \
        "$OPT_LOGOUT" \
        "$OPT_SUSPEND" \
        "$OPT_HIBERNATE" \
        "$OPT_SHUTDOWN" \
        "$OPT_REBOOT" \
        | rofi -no-config -dmenu -i -theme "$THEME_PATH" -p "" || true)"

    case "$choice" in
        "$OPT_LOCK")      lock_screen ;;
        "$OPT_LOGOUT")    uwsm stop ;;
        "$OPT_SUSPEND")   systemctl suspend ;;
        "$OPT_HIBERNATE") systemctl hibernate ;;
        "$OPT_SHUTDOWN")  systemctl poweroff ;;
        "$OPT_REBOOT")    systemctl reboot ;;
    esac
}

main "$@"
