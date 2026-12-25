#!/usr/bin/env bash
set -euo pipefail

# Toggle off cleanly if the power menu (or rofi) is already open
if pkill -x rofi 2>/dev/null; then
    exit 0
fi

# Vertical osu!-inspired pill stack next to Narmaya standee
options="L O C K                     󰌾
L O G O U T                 󰍃
S U S P E N D               󰤄
H I B E R N A T E           󰒲
S H U T D O W N             󰐥
R E B O O T                 󰜉"

choice="$(printf '%s\n' "$options" | rofi -no-config -dmenu -i \
    -theme /home/philine/.config/rofi/power-menu.rasi \
    -p "" || true)"

case "$choice" in
    *"L O C K"*)
        if [[ -f /etc/pam.d/hyprlock ]]; then
            exec hyprlock
        else
            notify-send -u critical -i /home/philine/.config/mako/narmaya-icon.png "hyprlock blocked" "Add security.pam.services.hyprlock = {}; to configuration.nix first!"
        fi
        ;;
    *"L O G O U T"*)
        uwsm stop
        ;;
    *"S U S P E N D"*)
        systemctl suspend
        ;;
    *"H I B E R N A T E"*)
        systemctl hibernate
        ;;
    *"S H U T D O W N"*)
        systemctl poweroff
        ;;
    *"R E B O O T"*)
        systemctl reboot
        ;;
esac
