local M = {}
local api = vim.api

-- Keep the original field spelling for selection and display. A doubled quote
-- toggles the state twice, so it doesn't end a quoted field.
local function split(line, delimiter)
    local fields, start, quoted = {}, 1, false
    for pos, char in line:gmatch('()(["' .. delimiter .. '])') do
        if char == '"' then
            quoted = not quoted
        elseif not quoted then
            fields[#fields + 1] = line:sub(start, pos - 1)
            start = pos + 1
        end
    end
    fields[#fields + 1] = line:sub(start)
    return fields
end

local function header()
    local first = vim.fn.getline(1)
    for _, delimiter in ipairs({ "\t", ";", "," }) do
        local fields = split(first, delimiter)
        if #fields > 1 or delimiter == "," then
            return fields, delimiter
        end
    end
end

local function buffer_lines()
    return api.nvim_buf_get_lines(0, 0, -1, false)
end

local function column_number(arg, count)
    local n = arg:match("^%d+$") and tonumber(arg)
    if n and n >= 1 and n <= count then
        return n
    end
end

function M.columns()
    local fields = header()
    if #fields == 1 and fields[1] == "" then
        return nil, "No header line found"
    end
    return fields, "Columns"
end

function M.select(args)
    local fields, delimiter = header()
    local columns = {}
    for _, arg in ipairs(vim.split(args, ",", { plain = true })) do
        local n = column_number(vim.trim(arg), #fields)
        if not n then
            return nil, "Expected comma-separated column numbers from 1 to " .. #fields
        end
        columns[#columns + 1] = n
    end

    local lines = buffer_lines()
    for i, line in ipairs(lines) do
        local row, selected = split(line, delimiter), {}
        for j, col in ipairs(columns) do
            selected[j] = row[col] or ""
        end
        lines[i] = table.concat(selected, delimiter)
    end
    return lines, "Select(" .. args .. ")"
end

function M.sort(arg, numeric, reverse)
    local fields, delimiter = header()
    local col = column_number(arg, #fields)
    if not col then
        return nil, "Expected a column number from 1 to " .. #fields
    end

    local lines, keys, order = buffer_lines(), {}, {}
    for i = 2, #lines do
        local key = split(lines[i], delimiter)[col] or ""
        if key:sub(1, 1) == '"' and key:sub(-1) == '"' then
            key = key:sub(2, -2):gsub('""', '"')
        end
        keys[i] = numeric and (tonumber(key) or 0) or key
        order[#order + 1] = i
    end
    table.sort(order, function(a, b)
        if keys[a] == keys[b] then
            return a < b
        elseif reverse then
            return keys[a] > keys[b]
        end
        return keys[a] < keys[b]
    end)

    local result = { lines[1] }
    for _, i in ipairs(order) do
        result[#result + 1] = lines[i]
    end
    return result, ("Sort(%d)"):format(col)
end

function M.align()
    local _, delimiter = header()
    local rows, widths = {}, {}
    for i, line in ipairs(buffer_lines()) do
        rows[i] = split(line, delimiter)
        for j, field in ipairs(rows[i]) do
            widths[j] = math.max(widths[j] or 0, vim.fn.strdisplaywidth(field))
        end
    end
    for i, row in ipairs(rows) do
        for j = 1, #row - 1 do
            row[j] = row[j] .. string.rep(" ", widths[j] - vim.fn.strdisplaywidth(row[j]))
        end
        rows[i] = table.concat(row, "  ")
    end
    return rows, "Align"
end

function M.show(lines, title)
    vim.cmd("new")
    local buf = api.nvim_get_current_buf()
    vim.bo[buf].buftype = "nofile"
    vim.bo[buf].bufhidden = "wipe"
    vim.bo[buf].swapfile = false
    api.nvim_buf_set_name(buf, ("[CSV: %s] #%d"):format(title, buf))
    api.nvim_buf_set_lines(buf, 0, -1, false, lines)
    vim.bo[buf].modified = false
    vim.bo[buf].filetype = "csv"
end

return M
