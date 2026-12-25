require("tokyonight").setup({
    style = "storm",
    transparent = true,
    on_colors = function(colors)
        colors.bg = "#1b1423"
        colors.bg_dark = "#17111e"
        colors.bg_float = "#231a2e"
        colors.bg_highlight = "#2f233b"
        colors.bg_popup = "#231a2e"
        colors.bg_sidebar = "#17111e"
        colors.bg_statusline = "#17111e"
        colors.bg_visual = "#3d2c4f"
        colors.border = "#4e3c5f"
        colors.border_highlight = "#e88fc4"
        colors.fg = "#f3e6f7"
        colors.fg_dark = "#d4bce0"
        colors.fg_float = "#f3e6f7"
        colors.fg_gutter = "#6b567d"
        colors.fg_sidebar = "#d4bce0"
        colors.comment = "#8c74a1"
        colors.blue = "#b68cf5"
        colors.blue1 = "#f7b2db"
        colors.blue2 = "#e88fc4"
        colors.cyan = "#f7b2db"
        colors.green = "#d9a4eb"
        colors.green1 = "#e3bcf2"
        colors.magenta = "#e88fc4"
        colors.purple = "#b68cf5"
        colors.orange = "#f5a97f"
        colors.yellow = "#f0b98c"
        colors.red = "#ff6e9c"
        colors.red1 = "#e05285"
        colors.error = "#ff6e9c"
        colors.warning = "#f0b98c"
        colors.info = "#f7b2db"
        colors.hint = "#d9a4eb"
    end,
})

vim.cmd.colorscheme("tokyonight")
vim.cmd("hi Directory guibg=NONE")
vim.cmd("hi SignColumn guibg=NONE")
vim.api.nvim_set_hl(0, "Normal", { bg = "none" })
vim.api.nvim_set_hl(0, "NormalFloat", { bg = "none" })
vim.api.nvim_set_hl(0, "LineNr", { bg = "none" })
