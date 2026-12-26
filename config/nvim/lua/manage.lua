local M = {}

local PLUG_DIR = vim.fn.stdpath("data") .. "/plugins"

local function clone_plugin(spec, repo, name, path)
    vim.fn.mkdir(PLUG_DIR, "p")

    local cmd = { "git", "clone", "--depth=1" }
    if spec.branch then
        table.insert(cmd, "-b")
        table.insert(cmd, spec.branch)
    end
    table.insert(cmd, "https://github.com/" .. repo)
    table.insert(cmd, path)

    vim.notify("Installing " .. name .. "...", vim.log.levels.INFO)
    local output = vim.fn.system(cmd)
    if vim.v.shell_error ~= 0 then
        vim.notify(
            string.format("Failed to install %s:\n%s", name, output),
            vim.log.levels.ERROR
        )
        return false
    end
    return true
end

local function register_runtime_path(path)
    vim.opt.rtp:prepend(path)
    vim.opt.rtp:append(path .. "/after")

    local lua_path = path .. "/lua"
    if vim.uv.fs_stat(lua_path) then
        package.path = package.path .. ";" .. lua_path .. "/?.lua;" .. lua_path .. "/?/init.lua"
    end
end

local function ensure(spec)
    local repo = type(spec) == "string" and spec or spec[1]
    local name = repo and repo:match(".+/(.+)$")
    if not name then
        vim.notify("Invalid plugin spec: " .. tostring(repo), vim.log.levels.WARN)
        return
    end

    local path = PLUG_DIR .. "/" .. name
    if not vim.uv.fs_stat(path) and not clone_plugin(spec, repo, name, path) then
        return
    end

    register_runtime_path(path)
end

function M.setup()
    for _, spec in ipairs(require("plugin-list")) do
        ensure(spec)
    end
end

return M
