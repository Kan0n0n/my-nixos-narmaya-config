-- Window and layer rules

-- Ignore maximize requests from apps
hl.window_rule({
    name           = "suppress-maximize-events",
    match          = { class = ".*" },
    suppress_event = "maximize",
})

-- Fix empty XWayland dragging windows
hl.window_rule({
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },
    no_focus = true,
})

-- Keep Kitty at full Hyprland opacity so its own 0.90 transparency isn't double-dimmed
hl.window_rule({
    name    = "kitty-opacity",
    match   = { class = "^kitty$" },
    opacity = "1.0 override 0.95 override",
})

-- Float & center utility / mixer / network / annotation dialogs
hl.window_rule({
    name   = "float-pavucontrol",
    match  = { class = "^(org\\.pulseaudio\\.pavucontrol|pavucontrol)$" },
    float  = true,
    center = true,
    size   = "800 520",
})

hl.window_rule({
    name   = "float-nm-editor",
    match  = { class = "^nm-connection-editor$" },
    float  = true,
    center = true,
    size   = "700 480",
})

hl.window_rule({
    name   = "float-satty",
    match  = { class = "^com\\.gabm\\.satty$" },
    float  = true,
    center = true,
})

hl.window_rule({
    name   = "float-file-dialogs",
    match  = { title = "^(Open File|Save File|File Operation Progress|Confirm to replace files).*$" },
    float  = true,
    center = true,
})

-- Frosted glass blur behind Waybar (ignore_alpha keeps the transparent glow margin unblurred)
hl.layer_rule({
    name         = "waybar-glass-blur",
    match        = { namespace = "^waybar$" },
    blur         = true,
    blur_popups  = true,
    ignore_alpha = 0.2,
})

-- Dark veil + frosted glass blur behind Rofi (power menu & app launcher)
hl.layer_rule({
    name       = "rofi-dark-veil",
    match      = { namespace = "^rofi$" },
    blur       = true,
    dim_around = true,
})

-- Mako notifications: smooth slide in/out from right + frosted glass blur
hl.layer_rule({
    name         = "mako-slide-glass",
    match        = { namespace = "^notifications$" },
    animation    = "slide right",
    blur         = true,
    ignore_alpha = 0.2,
})
