if vim.g.loaded_csv_nvim then
    return
end
vim.g.loaded_csv_nvim = true

local function command(name, desc, nargs, action)
    vim.api.nvim_create_user_command(name, function(opts)
        local csv = require("csv")
        local lines, title = action(csv, opts.args)
        if not lines then
            vim.notify(name .. ": " .. title, vim.log.levels.ERROR)
            return
        end
        csv.show(lines, title)
    end, { nargs = nargs, desc = desc })
end

command("CSVColumns", "List column names from the header", 0, function(csv)
    return csv.columns()
end)
command("CSVAlign", "Align columns for display", 0, function(csv)
    return csv.align()
end)
command("CSVSelect", "Select columns in order (e.g. 3,1,5)", 1, function(csv, args)
    return csv.select(args)
end)

local function sort_command(name, numeric, reverse)
    local desc = "Sort " .. (numeric and "numerically" or "alphabetically")
        .. (reverse and " descending" or " ascending")
    command(name, desc, 1, function(csv, args)
        return csv.sort(args, numeric, reverse)
    end)
end

sort_command("CSVSortNum", true, false)
sort_command("CSVSortNumRev", true, true)
sort_command("CSVSortAlpha", false, false)
sort_command("CSVSortAlphaRev", false, true)
