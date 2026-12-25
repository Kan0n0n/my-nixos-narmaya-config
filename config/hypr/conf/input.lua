-- Input, keyboard, touchpad, and gestures

hl.config({
    input = {
        kb_layout    = "jp",
        kb_variant   = "",
        kb_model     = "",
        kb_options   = "",
        kb_rules     = "",

        repeat_rate  = 35,
        repeat_delay = 250,

        follow_mouse = 1,
        sensitivity  = 0,

        touchpad = {
            natural_scroll       = true,
            tap_to_click         = true,
            disable_while_typing = true,
        },
    },
})

-- 3-finger horizontal touchpad swipe to switch workspaces
hl.gesture({
    fingers   = 3,
    direction = "horizontal",
    action    = "workspace",
})
