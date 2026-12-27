# Narmaya Blossom / Plum — NixOS + Hyprland + Quickshell (BrutalDots)

Neo-brutalist Hyprland desktop built on **Quickshell (BrutalDots)** with a **Narmaya Blossom (Light)** and **Narmaya Plum (Dark)** palette, hard 2px borders, offset shadows, and adaptive wallpapers.

## What's Included
- **Quickshell (`config/quickshell/brutal/`, `config/brutaldots/`)** — Unified pink-to-white top bar with centered MPRIS + Cava visualizer, Lighthouse-style wallpaper picker (adaptive Light/Dark Narmaya), vertical Narmaya power menu, Narmaya launcher banner, notifications with Narmaya icon, dashboard, desktop widgets (`Tasks`, `Pomodoro`, `Clock`, `Calendar`, `Weather`, `MPRIS`), lock screen, idle daemon, OSD, and polkit agent.
- **Hyprland (`config/hypr/`)** — Modular Lua config (`hyprland.lua` + `hyprland/` + `custom/` overrides for `jp` keyboard, `numlock_by_default = false`, `Narmaya-Cursor`, and `monitors.lua`).
- **Kitty, Starship & Fastfetch (`config/kitty/`, `config/starship.toml`, `config/fastfetch/`)** — Harmonized Narmaya Light/Dark terminal palettes (live-switched on `SUPER + SHIFT + T`), pill prompt, and chibi Narmaya fetch.
- **Neovim (`config/nvim/`)**, **Cava (`config/cava/`)**, **GTK 3 / 4 & Qt / Dolphin**
- **SDDM (`local-share/sddm-themes/narmaya-plum/`)** & **GRUB2 (`local-share/grub-themes/narmaya-wave-blur/`)**
- **Helium Browser (`local-share/helium-themes/narmaya-plum/`)** & **Antigravity IDE (`antigravity-plugin/narmaya-plum/`)**
- **Wallpapers (`wallpapers/`)** — 4K `narmaya-light-blossom.png` (Light) & `narmaya-night-plum.jpg` (Dark)
- **NixOS Config (`nixos/`)** — `configuration.nix`, `flake.nix`, `flake.lock` (includes `quickshell` & `hyprsunset`)

> **Note:** `hardware-configuration.nix` is intentionally excluded. Always keep the target machine's own `/etc/nixos/hardware-configuration.nix`.

---

## Setting Up on a Fresh NixOS (No DE) — e.g. Acer Nitro 5

### 1. Clone the repository
If `git` is not installed yet on your minimal NixOS install, open a temporary shell with it:
```bash
nix-shell -p git
git clone https://github.com/Kan0n0n/my-nixos-narmaya-config.git ~/narmaya-nixos-dotfiles
cd ~/narmaya-nixos-dotfiles
```

### 2. Copy NixOS config & boot/login themes
**Do NOT overwrite your Acer Nitro 5's `/etc/nixos/hardware-configuration.nix`!**
```bash
sudo mkdir -p /etc/nixos/sddm-themes /etc/nixos/grub-themes
sudo cp -r local-share/sddm-themes/narmaya-plum /etc/nixos/sddm-themes/
sudo cp -r local-share/grub-themes/narmaya-wave-blur /etc/nixos/grub-themes/
sudo cp nixos/configuration.nix nixos/flake.nix nixos/flake.lock /etc/nixos/
```

### 3. Adjust `/etc/nixos/configuration.nix` for your Acer Nitro 5
Before rebuilding, edit `/etc/nixos/configuration.nix`:
- `networking.hostName` (e.g. `"acer-nitro-5"`)
- `users.users."philine"` (keep or change username if different)
- `services.xserver.xkb.layout` (currently `"jp"`; change to `"us"` if your Nitro 5 has a US keyboard)
- `boot.loader.grub.gfxmodeEfi` (e.g. `"1920x1080"` for a 1080p Nitro 5 panel)
- `system.stateVersion` (keep the version NixOS originally installed on that machine)
- **If your Acer Nitro 5 has an NVIDIA GPU**, add NVIDIA Wayland/PRIME support to `/etc/nixos/configuration.nix`:
  ```nix
  hardware.graphics.enable = true;
  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.nvidia = {
    modesetting.enable = true;
    open = false; # set true for RTX 20xx+ if preferred
    nvidiaSettings = true;
  };
  ```

### 4. Rebuild NixOS with flakes
```bash
sudo nixos-rebuild switch --flake /etc/nixos#philine-on-nixos
```
*(If you changed `networking.hostName`, update `nixosConfigurations.<hostname>` in `/etc/nixos/flake.nix` to match, or pass `#philine-on-nixos`.)*

### 5. Install user dotfiles, Quickshell, themes & wallpapers
```bash
chmod +x ./install.sh
./install.sh
```

### 6. Adjust monitor scale & keyboard for Acer Nitro 5
- Edit `~/.config/hypr/monitors.lua` for your Nitro 5 display (e.g. `mode = "1920x1080@144"` or `"preferred"`, `scale = 1`).
- Edit `~/.config/hypr/custom/general.lua` if you use `kb_layout = "us"` instead of `"jp"`.
- Reboot and select **Hyprland (UWSM)** in SDDM!

---

## Keybinds
- `SUPER + Space` — Launcher (with Narmaya banner)
- `SUPER + D` — Dashboard (Overview, Settings, Keybinds, Monitors)
- `SUPER + W` — Desktop Widgets (Tasks, Pomodoro, Clock, Calendar, Weather, MPRIS)
- `SUPER + SHIFT + W` — Lighthouse Wallpaper Picker
- `SUPER + SHIFT + T` — Toggle Light (Narmaya Blossom) / Dark (Narmaya Plum)
- `SUPER + V` — Clipboard History
- `SUPER + Escape` — Vertical Narmaya Power Menu
- `SUPER + ALT + L` — Lock Screen
