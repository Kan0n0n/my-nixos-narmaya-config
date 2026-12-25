#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "Installing Narmaya Plum user dotfiles..."

mkdir -p "$HOME/.config" "$HOME/.local/share" "$HOME/.icons" \
         "$HOME/Pictures/Wallpapers" "$HOME/.gemini/config/plugins"

# Copy ~/.config
cp -r "$REPO_DIR/config/"* "$HOME/.config/"
chmod +x "$HOME/.config/waybar/scripts/"*.sh 2>/dev/null || true

# Copy ~/.local/share themes, color scheme & cursor
cp -r "$REPO_DIR/local-share/"* "$HOME/.local/share/"
ln -sfn "$HOME/.local/share/icons/Narmaya-Cursor" "$HOME/.icons/Narmaya-Cursor"

# Copy wallpapers
cp -r "$REPO_DIR/wallpapers/"* "$HOME/Pictures/Wallpapers/"

# Copy Antigravity UI theme plugin
cp -r "$REPO_DIR/antigravity-plugin/narmaya-plum" "$HOME/.gemini/config/plugins/"

# Apply dconf dark theme, icons & cursor if dconf is available
if command -v dconf >/dev/null 2>&1; then
    dconf write /org/gnome/desktop/interface/color-scheme "'prefer-dark'"
    dconf write /org/gnome/desktop/interface/icon-theme "'Papirus-Dark'"
    dconf write /org/gnome/desktop/interface/cursor-theme "'Narmaya-Cursor'"
    dconf write /org/gnome/desktop/interface/cursor-size "36"
fi

echo "Done! Next steps:"
echo "  1. Check ~/.config/hypr/conf/monitors.lua for your main laptop resolution/scale."
echo "  2. Reload Hyprland (hyprctl reload) or log out and back in."
echo "  3. Helium theme: chrome://extensions -> Developer mode -> Load unpacked -> ~/.local/share/helium-themes/narmaya-plum"
echo "  4. Antigravity theme: Settings -> Appearance -> Preset -> Narmaya Plum"
