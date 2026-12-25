-- Monitor configuration
-- Run `hyprctl monitors` to inspect connected displays.

-- Laptop built-in HiDPI display
hl.monitor({
    output   = "eDP-1",
    mode     = "2160x1440@60",
    position = "0x0",
    scale    = 2,
})

-- Automatic fallback for any external monitor plugged in later
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = "auto",
})
