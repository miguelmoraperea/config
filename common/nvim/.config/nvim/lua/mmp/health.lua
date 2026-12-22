local M = {}

local function matches_any(message, patterns)
    for _, pattern in ipairs(patterns) do
        if message:match(pattern) then
            return true
        end
    end
    return false
end

local function demote_captured_warnings(module_name, patterns)
    local warn = vim.health.warn
    vim.health.warn = function(message, ...)
        if matches_any(message, patterns) then
            return vim.health.info(message, ...)
        end
        return warn(message, ...)
    end

    local ok, result = pcall(require, module_name)
    vim.health.warn = warn
    if not ok then
        error(result, 0)
    end
    return result
end

local function filter_check(module_name, should_demote)
    local health_module = require(module_name)
    local check = health_module.check

    health_module.check = function(...)
        local section
        local start = vim.health.start
        local warn = vim.health.warn
        local health_error = vim.health.error

        vim.health.start = function(message, ...)
            section = message
            return start(message, ...)
        end
        vim.health.warn = function(message, ...)
            if should_demote(section, message) then
                return vim.health.info(message, ...)
            end
            return warn(message, ...)
        end
        vim.health.error = function(message, ...)
            if should_demote(section, message) then
                return vim.health.info(message, ...)
            end
            return health_error(message, ...)
        end

        local args = { ... }
        local ok, result = xpcall(function()
            return check(unpack(args))
        end, debug.traceback)

        vim.health.start = start
        vim.health.warn = warn
        vim.health.error = health_error

        if not ok then
            error(result, 0)
        end
        return result
    end
end

function M.check()
    vim.health.start("Configured health policy")
    vim.health.ok("Enabled integrations are checked")
end

function M.setup()
    demote_captured_warnings("mason.health", {
        "^Composer: not available$",
        "^PHP: not available$",
        "^julia: not available$",
    })

    filter_check("diffview.health", function(_, message)
        return message:match("^Configured `jj_cmd` is not executable")
            or message:match("^Configured `hg_cmd` is not executable")
            or message:match("^Configured `p4_cmd` is not executable")
    end)

    filter_check("snacks.health", function(section)
        return section ~= "Snacks" and section ~= "Snacks.terminal"
    end)
end

return M
