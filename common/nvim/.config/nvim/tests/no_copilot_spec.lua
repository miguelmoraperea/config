-- Run with: nvim --headless "+luafile tests/no_copilot_spec.lua"

local function check(condition, message)
    if not condition then
        error(message, 2)
    end
end

local function run()
    local specs = dofile("lua/plugins/core.lua")
    for _, spec in ipairs(specs) do
        check(spec[1] ~= "github/copilot.vim", "github/copilot.vim is still configured")
    end

    local init = table.concat(vim.fn.readfile("lua/mmp/init.lua"), "\n")
    check(not init:find("copilot", 1, true), "lua/mmp/init.lua still contains Copilot configuration")
    check(vim.fn.exists(":Copilot") == 0, ":Copilot command is still registered")

    local mapping = vim.fn.maparg("<C-f>", "i", false, true)
    check(
        type(mapping) ~= "table" or tostring(mapping.rhs):find("copilot#Accept", 1, true) == nil,
        "insert-mode <C-f> still invokes Copilot"
    )
end

local ok, err = xpcall(run, debug.traceback)
if not ok then
    io.stderr:write("no_copilot_spec failure:\n" .. tostring(err) .. "\n")
    vim.cmd("cquit 1")
end

print("Copilot removal: ok")
vim.cmd("qa")
