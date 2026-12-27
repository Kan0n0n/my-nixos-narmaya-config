-- Narmaya Plum + BrutalDots general overrides (JP keyboard + plum-pink brutalist frame)

hl.config({
    general = {
        col = {
            active_border   = { colors = { "rgba(e88fc4ff)", "rgba(b68cf5ff)" }, angle = 45 },
            inactive_border = "rgba(4e3c5faa)",
        },
    },

    decoration = {
        shadow = {
            enabled        = true,
            sharp          = true,
            range          = 6,
            render_power   = 1,
            offset         = { 5, 5 },
            color          = "rgba(09060dff)",
            color_inactive = "rgba(09060d66)",
        },
    },

    input = {
        kb_layout = "jp",
        numlock_by_default = false,
        touchpad = {
            tap_to_click = true,
        },
    },
})

hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })
