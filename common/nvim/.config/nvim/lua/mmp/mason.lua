local M = {}
local configured = false

local function use_executable(name, path)
    if vim.fn.executable(path) == 0 then
        return
    end

    local spawn = require("mason-core.spawn")
    spawn[name] = function(args)
        return spawn[path](args)
    end
end

function M.setup()
    if configured then
        return
    end
    configured = true

    if vim.fn.has("mac") == 1 then
        use_executable("npm", "/opt/homebrew/bin/npm")
        use_executable("python3", "/opt/homebrew/bin/python3")
    end

    require("mason").setup()
end

return M
