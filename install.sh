#!/usr/bin/env bash
set -euo pipefail

readonly REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly DEFAULT_HOME="/home/philine"

install_directories() {
    mkdir -p \
        "$HOME/.config" \
        "$HOME/.local/share" \
        "$HOME/.icons" \
        "$HOME/Pictures/Wallpapers" \
        "$HOME/.gemini/config/plugins"
}

rewrite_hardcoded_home() {
    if [[ "$HOME" == "$DEFAULT_HOME" ]]; then
        return 0
    fi

    local files=(
        "$HOME/.config/rofi/config.rasi"
        "$HOME/.config/rofi/narmaya.rasi"
        "$HOME/.config/rofi/power-menu.rasi"
        "$HOME/.config/waybar/style.css"
        "$HOME/.config/hypr/hyprlock.conf"
        "$HOME/.config/hypr/hyprpaper.conf"
        "$HOME/.config/hypr/conf/autostart.lua"
        "$HOME/.config/hypr/conf/keybinds.lua"
    )

    local file
    for file in "${files[@]}"; do
        if [[ -f "$file" ]]; then
            sed -i "s|$DEFAULT_HOME|$HOME|g" "$file"
        fi
    done
}

install_user_files() {
    cp -r "$REPO_DIR/config/"* "$HOME/.config/"
    chmod +x "$HOME/.config/waybar/scripts/"*.sh 2>/dev/null || true

    cp -r "$REPO_DIR/local-share/"* "$HOME/.local/share/"
    ln -sfn "$HOME/.local/share/icons/Narmaya-Cursor" "$HOME/.icons/Narmaya-Cursor"

    cp -r "$REPO_DIR/wallpapers/"* "$HOME/Pictures/Wallpapers/"
    cp -r "$REPO_DIR/antigravity-plugin/narmaya-plum" "$HOME/.gemini/config/plugins/"

    rewrite_hardcoded_home
}

apply_dconf_theme() {
    if ! command -v dconf >/dev/null 2>&1; then
        return 0
    fi

    dconf write /org/gnome/desktop/interface/color-scheme "'prefer-dark'"
    dconf write /org/gnome/desktop/interface/icon-theme "'Papirus-Dark'"
    dconf write /org/gnome/desktop/interface/cursor-theme "'Narmaya-Cursor'"
    dconf write /org/gnome/desktop/interface/cursor-size "36"
}

main() {
    echo "Installing Narmaya Plum user dotfiles..."
    install_directories
    install_user_files
    apply_dconf_theme

    echo "Done! Next steps:"
    echo "  1. Check ~/.config/hypr/conf/monitors.lua for your main laptop resolution/scale."
    echo "  2. Reload Hyprland (hyprctl reload) or log out and back in."
    echo "  3. Helium theme: chrome://extensions -> Developer mode -> Load unpacked -> ~/.local/share/helium-themes/narmaya-plum"
    echo "  4. Antigravity theme: Settings -> Appearance -> Preset -> Narmaya Plum"
}

main "$@"
