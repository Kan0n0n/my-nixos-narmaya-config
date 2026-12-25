# Narmaya Plum — NixOS + Hyprland Dotfiles

Complete pink–purple Narmaya-themed NixOS + Hyprland setup (deep plum-night `#1b1423`, sakura pink `#e88fc4`, glow pink `#f7b2db`, lavender `#b68cf5`).

## What's Included
- **Hyprland** (`config/hypr/`) — Lua config, pink→purple borders, `hyprbars` i3-style titlebars, live `mpvpaper` animated wallpaper, `hyprlock`
- **Waybar** (`config/waybar/`) — `26px` slim glowing bar, chibi Narmaya power button, osu!-style vertical power menu with Narmaya standee
- **Rofi** (`config/rofi/`) — app launcher banner + vertical power menu theme
- **Mako** (`config/mako/`) — notifications
- **Kitty & Alacritty** (`config/kitty/`, `config/alacritty/`) — harmonized ANSI palettes
- **Starship & Fastfetch** (`config/starship.toml`, `config/fastfetch/`)
- **Neovim** (`config/nvim/`) — `tokyonight` Narmaya Plum overrides + matching `lualine`
- **Cava** (`config/cava/themes/narmaya`) — pink→lavender gradient
- **GTK 3 / 4 & Qt / Dolphin** — dark plum overrides, `NarmayaPlum.colors`, `Papirus-Dark` icons, `Narmaya-Cursor`
- **SDDM** (`local-share/sddm-themes/narmaya-plum/`) — left-aligned clock + pill login theme
- **GRUB2** (`local-share/grub-themes/narmaya-wave-blur/`) — Wave-blur-right-dark Narmaya theme (`2160×1440`)
- **Helium Browser** (`local-share/helium-themes/narmaya-plum/`) — unpacked Chromium theme
- **Antigravity IDE** (`antigravity-plugin/narmaya-plum/`) — custom UI theme plugin
- **Wallpapers** (`wallpapers/`) — color-graded `narmaya-plum.jpg` & `narmaya-tokyonight-animated.mp4`
- **NixOS Config** (`nixos/`) — `configuration.nix`, `flake.nix`, `flake.lock`

> **Note:** `hardware-configuration.nix` is intentionally excluded. Always keep the target machine's own `/etc/nixos/hardware-configuration.nix`.

---

## 1. Push This Repo to GitHub (from current laptop)

Create an empty repository on GitHub (e.g. `narmaya-nixos-dotfiles`), then run:

```bash
cd ~/narmaya-nixos-dotfiles
git branch -M main
git remote add origin https://github.com/<YOUR_USER>/narmaya-nixos-dotfiles.git
git push -u origin main
```

---

## 2. Set Up on Your Main Laptop (NixOS)

### Step A: Clone the repo
```bash
git clone https://github.com/<YOUR_USER>/narmaya-nixos-dotfiles.git ~/narmaya-nixos-dotfiles
cd ~/narmaya-nixos-dotfiles
```

### Step B: Install NixOS config + SDDM & GRUB themes
**Do NOT overwrite your main laptop's `/etc/nixos/hardware-configuration.nix`!**

```bash
sudo mkdir -p /etc/nixos/sddm-themes /etc/nixos/grub-themes
sudo cp -r local-share/sddm-themes/narmaya-plum /etc/nixos/sddm-themes/
sudo cp -r local-share/grub-themes/narmaya-wave-blur /etc/nixos/grub-themes/
sudo cp nixos/configuration.nix nixos/flake.nix nixos/flake.lock /etc/nixos/
```

Before rebuilding, edit `/etc/nixos/configuration.nix` for your main laptop if needed:
- `networking.hostName`
- `users.users."philine"` (change username if different)
- `services.xserver.xkb.layout` (currently `"jp"`)
- `boot.loader.grub.gfxmodeEfi` (match your main laptop's screen resolution)
- `system.stateVersion` (keep the version NixOS originally installed on that machine)

Then rebuild:
```bash
sudo nixos-rebuild switch
```

### Step C: Install all user dotfiles, themes, cursor & wallpapers
```bash
chmod +x ./install.sh
./install.sh
```

### Step D: Post-install tweaks
- **Monitor setup:** update `~/.config/hypr/conf/monitors.lua` for your main laptop's resolution and scale.
- **Hardcoded paths:** if your username on the main laptop is NOT `philine`, replace `/home/philine` in `~/.config/waybar/style.css`, `~/.config/rofi/*.rasi`, `~/.config/hypr/hyprlock.conf`, and `~/.config/hypr/conf/autostart.lua`.
- **Helium theme:** open `chrome://extensions` → enable **Developer mode** → **Load unpacked** → select `~/.local/share/helium-themes/narmaya-plum`.
- **Antigravity theme:** open **Settings > Appearance > Preset** → select **Narmaya Plum**.
- **Reboot** to see GRUB, SDDM, Hyprland, `hyprbars`, Waybar, and the color-graded animated wallpaper all together!
