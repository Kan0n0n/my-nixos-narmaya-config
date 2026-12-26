-- KEYBINDS
vim.g.mapleader = " "

local map = vim.keymap.set

map("n", "<leader>cd", vim.cmd.Ex)

-- Move selected lines vertically
map("v", "J", ":m '>+1<CR>gv=gv")
map("v", "K", ":m '<-2<CR>gv=gv")

-- Keep cursor centered during navigation
map("n", "J", "mzJ`z")
map("n", "<C-d>", "<C-d>zz")
map("n", "<C-u>", "<C-u>zz")
map("n", "n", "nzzzv")
map("n", "N", "Nzzzv")

-- Paste/delete without overwriting yank register
map("x", "<leader>p", [["_dP]])
map({ "n", "v" }, "<leader>d", [["_d]])

-- Treat Ctrl-C identically to Escape in insert mode
map("i", "<C-c>", "<Esc>")

-- Disable Ex mode
map("n", "Q", "<nop>")

-- Quickfix & location list navigation
map("n", "<C-j>", "<cmd>cnext<CR>zz")
map("n", "<C-k>", "<cmd>cprev<CR>zz")
map("n", "<leader>k", "<cmd>lnext<CR>zz")
map("n", "<leader>j", "<cmd>lprev<CR>zz")
map("n", "<leader>cl", ":cclose<CR>", { silent = true })
map("n", "<leader>co", ":copen<CR>", { silent = true })
map("n", "<leader>cn", ":cnext<CR>zz")
map("n", "<leader>cp", ":cprev<CR>zz")

-- Compile and run helper
local function prompt_command(prompt, default)
    local cmd = vim.fn.input({ prompt = prompt, default = default, cancelreturn = vim.NIL })
    if cmd == vim.NIL or cmd == "" then
        return nil
    end
    return cmd
end

local function compile_and_run()
    vim.cmd.write()

    local exe = vim.fn.expand("%:.:r")
    local src = vim.fn.expand("%:.")
    local default_compile = vim.g.last_compile_cmd
        or string.format("gcc -Wall -o %s %s", vim.fn.shellescape(exe), vim.fn.shellescape(src))

    local compile_cmd = prompt_command("Compile: ", default_compile)
    if not compile_cmd then
        return
    end
    vim.g.last_compile_cmd = compile_cmd

    local output = vim.fn.systemlist(compile_cmd)
    if vim.v.shell_error ~= 0 then
        vim.fn.setqflist({}, " ", { title = compile_cmd, lines = output, efm = vim.o.errorformat })
        vim.cmd.copen()
        return
    end

    local default_run = vim.g.last_run_cmd or ("./" .. vim.fn.shellescape(exe))
    local run_cmd = prompt_command("Run: ", default_run)
    if not run_cmd then
        return
    end
    vim.g.last_run_cmd = run_cmd

    vim.cmd("botright 15split | terminal " .. run_cmd)
    vim.cmd.startinsert()
end

map("n", "<leader>cc", compile_and_run, { desc = "Compile and run (qflist on error)" })

-- Replace all instances of word under cursor on line
map("n", "<leader>s", [[:s/\<<C-r><C-w>\>//gI<Left><Left><Left>]])

-- Make current file executable
map("n", "<leader>x", function()
    local file = vim.fn.expand("%:p")
    vim.fn.system({ "chmod", "+x", file })
    if vim.v.shell_error ~= 0 then
        vim.notify("chmod +x failed for " .. file, vim.log.levels.ERROR)
    end
end, { silent = true, desc = "Make current file executable" })

-- Yank via OSC52 (works over SSH)
map("n", "<leader>y", "<Plug>OSCYankOperator")
map("v", "<leader>y", "<Plug>OSCYankVisual")

-- Config reload, undotree, LSP health, and make
map("n", "<leader>rl", "<cmd>source ~/.config/nvim/init.lua<CR>")
map("n", "<leader>u", vim.cmd.UndotreeToggle)
map("n", "<leader>li", ":checkhealth vim.lsp<CR>", { desc = "LSP Info" })
map("n", "<leader>mm", "<cmd>make<CR>")
map("n", "<leader><leader>", function()
    vim.cmd("so")
end)
