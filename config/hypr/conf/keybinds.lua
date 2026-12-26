-- Keybindings

local mainMod = "SUPER"
local makoIcon = "/home/philine/.config/mako/narmaya-icon.png"

local apps = {
    terminal = "uwsm app -- kitty",
    fileManager = "uwsm app -- dolphin",
    appLauncher = "rofi -show drun -show-icons",
    runLauncher = "rofi -show run",
    audioMixer = "uwsm app -- pavucontrol",
}

local function notify_cmd(title, body, urgency)
    local flag = urgency and ("-u " .. urgency .. " ") or ""
    return string.format("notify-send %s-i %q %q %s", flag, makoIcon, title, body)
end

-- --- Apps & Launchers ---
hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd(apps.terminal))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(apps.fileManager))
hl.bind(mainMod .. " + Space", hl.dsp.exec_cmd(apps.appLauncher))
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd(apps.runLauncher))
hl.bind(mainMod .. " + A", hl.dsp.exec_cmd(apps.audioMixer))

-- --- Window Management ---
hl.bind(mainMod .. " + Q", hl.dsp.window.close())
hl.bind(mainMod .. " + T", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + D", hl.dsp.layout("togglesplit"))
hl.bind(mainMod .. " + M", hl.dsp.exec_cmd("uwsm stop"))

-- --- Focus & Swap (Vim H/J/K/L + Arrow keys) ---
local directions = {
    { key = "H", dir = "left" },
    { key = "J", dir = "down" },
    { key = "K", dir = "up" },
    { key = "L", dir = "right" },
    { key = "left", dir = "left" },
    { key = "down", dir = "down" },
    { key = "up", dir = "up" },
    { key = "right", dir = "right" },
}

for _, entry in ipairs(directions) do
    hl.bind(mainMod .. " + " .. entry.key, hl.dsp.focus({ direction = entry.dir }))
    hl.bind(mainMod .. " + SHIFT + " .. entry.key, hl.dsp.window.swap({ direction = entry.dir }))
end

-- --- Workspaces (1-10) ---
for i = 1, 10 do
    local key = i % 10 -- 10 maps to key 0
    hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Scratchpad (special workspace)
hl.bind(mainMod .. " + S", hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- Scroll through workspaces with mouse wheel
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

-- Drag / resize floating or tiled windows with mouse
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- --- Clipboard History (cliphist + rofi) ---
hl.bind(mainMod .. " + V", hl.dsp.exec_cmd(
    "sh -c 'cliphist list | rofi -dmenu -p Clipboard | cliphist decode | wl-copy'"
))

-- --- Screenshots (grim + slurp + satty + wl-copy + notify-send) ---
local shotSetup = [[mkdir -p "$HOME/Pictures/Screenshots" && f="$HOME/Pictures/Screenshots/$(date +%Y-%m-%d_%H-%M-%S).png"]]
local shotRegion = "sh -c '" .. shotSetup .. [[ && g=$(slurp) && [ -n "$g" ] && grim -g "$g" - | tee "$f" | wl-copy && ]]
    .. notify_cmd("Screenshot saved & copied", '"$f"') .. "'"
local shotSatty = "sh -c '" .. shotSetup
    .. [[ && g=$(slurp) && [ -n "$g" ] && grim -g "$g" - | satty --filename - --output-filename "$f" --copy-command wl-copy']]
local shotFull = "sh -c '" .. shotSetup .. [[ && grim - | tee "$f" | wl-copy && ]]
    .. notify_cmd("Fullscreen screenshot saved & copied", '"$f"') .. "'"

hl.bind("Print", hl.dsp.exec_cmd(shotRegion))
hl.bind(mainMod .. " + SHIFT + P", hl.dsp.exec_cmd(shotRegion))
hl.bind("SHIFT + Print", hl.dsp.exec_cmd(shotSatty))
hl.bind(mainMod .. " + ALT + P", hl.dsp.exec_cmd(shotSatty))
hl.bind(mainMod .. " + Print", hl.dsp.exec_cmd(shotFull))

-- --- Color Picker (hyprpicker) ---
hl.bind(mainMod .. " + SHIFT + C", hl.dsp.exec_cmd(
    [[sh -c 'c=$(hyprpicker -a) && [ -n "$c" ] && ]] .. notify_cmd("Color copied", '"$c"') .. "'"
))

-- --- Lock Screen (hyprlock with NixOS PAM safety guard) ---
hl.bind(mainMod .. " + Escape", hl.dsp.exec_cmd(
    [[sh -c 'if [ -f /etc/pam.d/hyprlock ]; then exec hyprlock; else ]]
        .. notify_cmd(
            "hyprlock blocked",
            [["Add security.pam.services.hyprlock = {}; to configuration.nix first!"]],
            "critical"
        )
        .. "; fi'"
))

-- --- Laptop Hardware Keys (Audio, Brightness, Media) ---
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), { locked = true, repeating = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true, repeating = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"), { locked = true, repeating = true })

hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })
