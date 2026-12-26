-- Run from the repository root: nvim --headless -u NONE -l tests/commands.lua
vim.opt.runtimepath:prepend(vim.fn.getcwd())
vim.cmd("runtime plugin/csv.lua")
local api = vim.api
local source = api.nvim_get_current_buf()

local function lines()
    return api.nvim_buf_get_lines(0, 0, -1, false)
end

local function check(command, input, expected)
    api.nvim_buf_set_lines(source, 0, -1, false, input)
    vim.cmd(command)
    local result = api.nvim_get_current_buf()
    assert(result ~= source, command)
    assert(vim.bo.buftype == "nofile" and vim.bo.bufhidden == "wipe")
    assert(not vim.bo.swapfile and not vim.bo.modified and vim.bo.filetype == "csv")
    assert(vim.deep_equal(lines(), expected), command .. ": " .. vim.inspect(lines()))
    vim.cmd("close")
    assert(not api.nvim_buf_is_valid(result))
    assert(api.nvim_get_current_buf() == source and vim.deep_equal(lines(), input))
end

local h, a, b, c = "name,value", "Amy,10", "Bob,2", "Cal,2"
local input = { h, b, a, c }
check("CSVSortNum 2", input, { h, b, c, a })
check("CSVSortNumRev 2", input, { h, a, b, c })
check("CSVSortAlpha 1", input, { h, a, b, c })
check("CSVSortAlphaRev 1", input, { h, c, b, a })
check("CSVColumns", { "a;;c;" }, { "a", "", "c", "" })
check("CSVSelect 3,1,3", { "a\tb\tc", "1\t2" }, { "c\ta\tc", "\t1\t" })
check("CSVSelect 2,1", { '"a;b",c', '"a,""b""",1' }, { 'c,"a;b"', '1,"a,""b"""' })
check("CSVAlign", { "a;b", "界;2" }, { "a   b", "界  2" })

local notify = vim.notify
for _, cmd in ipairs({ "CSVSelect 1,,2", "CSVSortNum 0", "CSVSortAlpha 3" }) do
    local failed = false
    vim.notify = function(_, level) failed = level == vim.log.levels.ERROR end
    vim.cmd(cmd)
    assert(failed and api.nvim_get_current_buf() == source, cmd)
end
vim.notify = notify

vim.cmd("CSVColumns")
vim.cmd("CSVColumns")
assert(#api.nvim_list_wins() == 3)
print("CSV command tests passed")
