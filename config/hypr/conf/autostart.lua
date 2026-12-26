local WALLPAPER_PATH = "/home/philine/Pictures/Wallpapers/narmaya-tokyonight-animated.mp4"
local HYPRBARS_PLUGIN = "/run/current-system/sw/lib/libhyprbars.so"

hl.on("hyprland.start", function()
    hl.exec_cmd("hyprctl plugin load " .. HYPRBARS_PLUGIN)
    hl.exec_cmd("uwsm app -- waybar")
    hl.exec_cmd(
        "uwsm app -- mpvpaper -p -a FULL -o 'no-audio loop hwdec=auto panscan=1.0' ALL "
            .. WALLPAPER_PATH
    )

    -- Clipboard history watchers (text & images -> cliphist)
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")

    -- NetworkManager tray applet for Waybar
    hl.exec_cmd("uwsm app -- nm-applet --indicator")

    -- Idle daemon (safety-guarded until `security.pam.services.hyprlock = {};` is enabled)
    hl.exec_cmd("sh -c 'test -f /etc/pam.d/hyprlock && exec uwsm app -- hypridle'")

    -- Startup terminal on Workspace 1
    hl.exec_cmd("uwsm app -- kitty", { workspace = "1" })
end)
