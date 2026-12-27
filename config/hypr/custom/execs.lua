-- NixOS & Narmaya startup overrides

hl.on("hyprland.start", function()
    -- NixOS stores user cursors in ~/.icons or ~/.local/share/icons rather than /usr/share/icons
    hl.exec_cmd("hyprctl setcursor Narmaya-Cursor 36")
end)
