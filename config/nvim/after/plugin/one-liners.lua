local narmaya = {
    normal = {
        a = { fg = "#1b1423", bg = "#e88fc4", gui = "bold" },
        b = { fg = "#f3e6f7", bg = "#2f233b" },
        c = { fg = "#d4bce0", bg = "#17111e" },
    },
    insert = {
        a = { fg = "#1b1423", bg = "#f7b2db", gui = "bold" },
    },
    visual = {
        a = { fg = "#1b1423", bg = "#b68cf5", gui = "bold" },
    },
    replace = {
        a = { fg = "#1b1423", bg = "#ff6e9c", gui = "bold" },
    },
    command = {
        a = { fg = "#1b1423", bg = "#f0b98c", gui = "bold" },
    },
    inactive = {
        a = { fg = "#6b567d", bg = "#17111e" },
        b = { fg = "#6b567d", bg = "#17111e" },
        c = { fg = "#6b567d", bg = "#17111e" },
    },
}

require("lualine").setup({ options = { theme = narmaya } })
require("nvim-highlight-colors").setup({})
