-- Narmaya Plum & NixOS environment overrides

hl.env("XCURSOR_THEME", "Narmaya-Cursor")
hl.env("XCURSOR_SIZE", "36")
hl.env("HYPRCURSOR_SIZE", "36")
hl.env("MOZ_ENABLE_WAYLAND", "1")
hl.env("BROWSER", "helium")

hl.config({
    xwayland = {
        force_zero_scaling = true,
    },
})
