local M = {}

local function trim(s)
    return s and s:gsub("%s+", " "):gsub("^%s*", ""):gsub("%s*$", "") or ""
end

local function extract_param_names(params, matcher, ignored)
    local names = {}
    if not params or not params:match("%S") then
        return names
    end
    for param in params:gmatch("([^,]+)") do
        local pname = matcher(param)
        if pname and not (ignored and ignored[pname]) then
            table.insert(names, pname)
        end
    end
    return names
end

-- C/kernel-doc style: /** ... @param: ... Return: ... */
local function generate_c_doc(line)
    local stripped = line
        :gsub("^%s*static%s+", "")
        :gsub("^%s*inline%s+", "")
        :gsub("^%s*extern%s+", "")

    local ret, name, params = stripped:match("^%s*([%w_]+%s*%**)%s*([%w_]+)%s*%((.*)%)%s*{?%s*$")
    if not name then
        return nil, "No C function signature found on current line"
    end

    local doc = { "/**", " * " .. name .. "() - " }

    if not (params and params:match("^%s*void%s*$")) then
        local param_names = extract_param_names(params, function(param)
            return param:match("([%w_]+)%s*$")
                or param:match("%*%s*([%w_]+)")
                or param:match("([%w_]+)%s*%[")
        end)
        for _, pname in ipairs(param_names) do
            table.insert(doc, " * @" .. pname .. ": ")
        end
    end

    table.insert(doc, " *")

    ret = trim(ret)
    if ret ~= "void" and ret ~= "" then
        table.insert(doc, " * Return: ")
    end

    table.insert(doc, " */")
    return doc, nil
end

-- Go style: // FunctionName does something.
local function generate_go_doc(line)
    local name, params, ret = line:match("^%s*func%s+%([^)]+%)%s+([%w_]+)%s*%((.-)%)%s*(.-)%s*{?%s*$")
    if not name then
        name, params, ret = line:match("^%s*func%s+([%w_]+)%s*%((.-)%)%s*(.-)%s*{?%s*$")
    end
    if not name then
        return nil, "No Go function signature found on current line"
    end

    local doc = { "// " .. name .. " " }
    local param_names = extract_param_names(params, function(param)
        return param:match("^%s*([%w_]+)")
    end)

    if #param_names > 0 then
        table.insert(doc, "//")
        table.insert(doc, "// Parameters:")
        for _, pname in ipairs(param_names) do
            table.insert(doc, "//   - " .. pname .. ": ")
        end
    end

    ret = trim(ret)
    if ret ~= "" and ret ~= "error" then
        table.insert(doc, "//")
        table.insert(doc, "// Returns: ")
    end

    return doc, nil
end

-- Rust style: /// Description
local function generate_rust_doc(line)
    local name, params, ret = line:match("^%s*pub%s+fn%s+([%w_]+)%s*%((.-)%)%s*%->%s*(.-)%s*{?%s*$")
    if not name then
        name, params, ret = line:match("^%s*fn%s+([%w_]+)%s*%((.-)%)%s*%->%s*(.-)%s*{?%s*$")
    end
    if not name then
        name, params = line:match("^%s*pub%s+fn%s+([%w_]+)%s*%((.-)%)%s*{?%s*$")
    end
    if not name then
        name, params = line:match("^%s*fn%s+([%w_]+)%s*%((.-)%)%s*{?%s*$")
    end
    if not name then
        return nil, "No Rust function signature found on current line"
    end

    local doc = { "/// " }
    local param_names = extract_param_names(params, function(param)
        return param:match("^%s*([%w_]+)%s*:")
    end, { self = true, ["&self"] = true, ["&mut"] = true })

    if #param_names > 0 then
        table.insert(doc, "///")
        table.insert(doc, "/// # Arguments")
        table.insert(doc, "///")
        for _, pname in ipairs(param_names) do
            table.insert(doc, "/// * `" .. pname .. "` - ")
        end
    end

    if trim(ret) ~= "" then
        table.insert(doc, "///")
        table.insert(doc, "/// # Returns")
        table.insert(doc, "///")
        table.insert(doc, "/// ")
    end

    return doc, nil
end

-- Python style: """docstring"""
local function generate_python_doc(line)
    local name, params = line:match("^%s*def%s+([%w_]+)%s*%((.-)%)%s*:?%s*$")
    if not name then
        name, params = line:match("^%s*async%s+def%s+([%w_]+)%s*%((.-)%)%s*:?%s*$")
    end
    if not name then
        return nil, "No Python function signature found on current line"
    end

    local indent = line:match("^(%s*)") or ""
    local doc = { indent .. '    """' }
    local param_names = extract_param_names(params, function(param)
        return param:match("^%s*([%w_]+)")
    end, { self = true, cls = true })

    if #param_names > 0 then
        table.insert(doc, indent .. "")
        table.insert(doc, indent .. "    Args:")
        for _, pname in ipairs(param_names) do
            table.insert(doc, indent .. "        " .. pname .. ": ")
        end
    end

    table.insert(doc, indent .. "")
    table.insert(doc, indent .. "    Returns:")
    table.insert(doc, indent .. "        ")
    table.insert(doc, indent .. '    """')

    return doc, nil
end

local generators = {
    c = generate_c_doc,
    cpp = generate_c_doc,
    h = generate_c_doc,
    go = generate_go_doc,
    rust = generate_rust_doc,
    python = generate_python_doc,
}

function M.generate_doc()
    local bufnr = vim.api.nvim_get_current_buf()
    local row = vim.api.nvim_win_get_cursor(0)[1]
    local line = vim.api.nvim_buf_get_lines(bufnr, row - 1, row, false)[1]
    local ft = vim.bo[bufnr].filetype

    local generator = generators[ft]
    if not generator then
        vim.notify("No doc generator for filetype: " .. ft, vim.log.levels.WARN)
        return
    end

    local doc, err = generator(line)
    if err then
        vim.notify(err, vim.log.levels.ERROR)
        return
    end

    vim.api.nvim_buf_set_lines(bufnr, row - 1, row - 1, false, doc)

    local cursor_row = row
    local cursor_col = #doc[1]
    for i, docline in ipairs(doc) do
        if docline:match("%s$") or docline:match(":%s*$") or docline:match("%-%s*$") then
            cursor_row = row + i - 1
            cursor_col = #docline
            break
        end
    end

    vim.api.nvim_win_set_cursor(0, { cursor_row, cursor_col })
    vim.cmd("startinsert!")
end

vim.keymap.set("n", "<leader>dg", M.generate_doc)
