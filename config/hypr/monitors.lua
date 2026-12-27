-- Monitor configuration (preserved from Narmaya NixOS setup)

hl.monitor({
    output   = "eDP-1",
    mode     = "2160x1440@60",
    position = "0x0",
    scale    = 1.5,
})

hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = "auto",
})
