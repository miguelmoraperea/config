vim.diagnostic.config({
    virtual_text = true,
    signs = {
        text = {
            [vim.diagnostic.severity.ERROR] = "",
            [vim.diagnostic.severity.WARN] = "",
            [vim.diagnostic.severity.INFO] = "",
            [vim.diagnostic.severity.HINT] = "",
        },
    },
})

local on_attach = function(_, bufnr)
    local function buf_set_keymap(...)
        vim.api.nvim_buf_set_keymap(bufnr, ...)
    end

    vim.bo[bufnr].omnifunc = "v:lua.vim.lsp.omnifunc"

    local opts = { noremap = true, silent = true }

    buf_set_keymap("n", "gD", "<Cmd>lua vim.lsp.buf.declaration()<CR>", opts)
    buf_set_keymap("n", "gd", "<Cmd>lua vim.lsp.buf.definition()<CR>", opts)
    buf_set_keymap("n", "K", "<Cmd>lua require('pretty_hover').hover()<CR>", opts)
    buf_set_keymap("n", "gi", "<Cmd>lua vim.lsp.buf.implementation()<CR>", opts)
    buf_set_keymap("n", "<C-k>", "<Cmd>lua vim.lsp.buf.signature_help()<CR>", opts)
    buf_set_keymap("n", "<space>wa", "<Cmd>lua vim.lsp.buf.add_workspace_folder()<CR>", opts)
    buf_set_keymap("n", "<space>wr", "<Cmd>lua vim.lsp.buf.remove_workspace_folder()<CR>", opts)
    buf_set_keymap("n", "<space>wl", "<Cmd>lua print(vim.inspect(vim.lsp.buf.list_workspace_folders()))<CR>", opts)
    buf_set_keymap("n", "<space>D", "<Cmd>lua vim.lsp.buf.type_definition()<CR>", opts)
    buf_set_keymap("n", "<space>rn", "<Cmd>lua vim.lsp.buf.rename()<CR>", opts)
    buf_set_keymap("n", "<space>ca", "<Cmd>lua vim.lsp.buf.code_action()<CR>", opts)
    buf_set_keymap("n", "gr", "<Cmd>lua vim.lsp.buf.references()<CR>", opts)
    buf_set_keymap("n", "<space>e", '<Cmd>lua vim.diagnostic.open_float({scope="line"})<CR>', opts)
    buf_set_keymap("n", "[d", "<Cmd>lua vim.diagnostic.jump({ count = -1 })<CR>", opts)
    buf_set_keymap("n", "]d", "<Cmd>lua vim.diagnostic.jump({ count = 1 })<CR>", opts)
    buf_set_keymap("n", "<space>q", "<Cmd>lua vim.diagnostic.setloclist()<CR>", opts)
    buf_set_keymap("n", "<space>f", "<Cmd>lua require('mmp.format').format_file()<CR>", opts)
end

local capabilities = require("cmp_nvim_lsp").default_capabilities(vim.lsp.protocol.make_client_capabilities())
capabilities.textDocument.completion.completionItem.snippetSupport = true

local function configure(name, config)
    local default_on_attach = vim.lsp.config[name].on_attach
    local configured_on_attach = config.on_attach
    config.on_attach = function(client, bufnr)
        if default_on_attach then
            default_on_attach(client, bufnr)
        end
        on_attach(client, bufnr)
        if configured_on_attach then
            configured_on_attach(client, bufnr)
        end
    end
    config.capabilities = capabilities
    vim.lsp.config(name, config)
end

configure("lua_ls", {
    settings = {
        Lua = {
            runtime = {
                version = "LuaJIT",
            },
            diagnostics = {
                globals = { "vim" },
            },
            workspace = {
                library = vim.api.nvim_get_runtime_file("", true),
                checkThirdParty = false,
            },
            telemetry = {
                enable = false,
            },
        },
    },
})

local python_root_markers = {
    { "uv.lock", "pyproject.toml" },
    "setup.py",
    "setup.cfg",
    "requirements.txt",
    ".git",
}

local function get_python_path(workspace)
    local venv_python = workspace .. "/.venv/bin/python"
    if vim.fn.executable(venv_python) == 1 then
        return venv_python
    end

    local python3 = vim.fn.exepath("python3")
    return python3 ~= "" and python3 or "python3"
end

configure("ruff", {
    root_markers = {
        { "uv.lock", "pyproject.toml", "ruff.toml", ".ruff.toml" },
        ".git",
    },
    init_options = {
        settings = {
            lint = {
                select = { "E", "F", "W", "I" },
            },
        },
    },
})

configure("pyright", {
    root_markers = python_root_markers,
    workspace_required = true,
    on_attach = function(client, bufnr)
        vim.api.nvim_buf_create_user_command(bufnr, "LspPyrightOrganizeImports", function()
            client:request("workspace/executeCommand", {
                command = "pyright.organizeimports",
                arguments = { vim.uri_from_bufnr(bufnr) },
            }, nil, bufnr)
        end, { desc = "Organize Imports", force = true })
    end,
    before_init = function(_, config)
        local root_dir = config.root_dir
        if not root_dir then
            return
        end

        local extra_paths = {}
        local src_path = root_dir .. "/src"
        if vim.fn.isdirectory(src_path) == 1 then
            table.insert(extra_paths, src_path)
        end

        config.settings.python = vim.tbl_deep_extend("force", config.settings.python or {}, {
            pythonPath = get_python_path(root_dir),
            analysis = {
                extraPaths = extra_paths,
            },
        })
    end,
    settings = {
        pyright = {
            disableOrganizeImports = true,
        },
        python = {
            analysis = {
                autoSearchPaths = true,
                useLibraryCodeForTypes = true,
                diagnosticMode = "workspace",
                typeCheckingMode = "basic",
            },
        },
    },
})

configure("gopls", {})

configure("jsonls", {
    settings = {
        json = {
            validate = { enable = true },
        },
    },
})

configure("clangd", {
    cmd = {
        "clangd",
        "--background-index",
        "--clang-tidy",
        "--header-insertion=iwyu",
        "--completion-style=detailed",
        "--function-arg-placeholders=1",
        "--fallback-style=llvm",
        "--pch-storage=memory",
        "--all-scopes-completion",
        "--log=verbose",
        "--pretty",
        "--enable-config",
    },
    init_options = {
        usePlaceholders = true,
        completeUnimported = true,
        clangdFileStatus = true,
        fallbackFlags = { "-std=c++20" },
    },
    root_markers = {
        { "compile_commands.json", ".clangd" },
        { "CMakeLists.txt", "Makefile" },
        ".git",
    },
    settings = {
        clangd = {
            compilationDatabasePath = "build",
            index = {
                threads = 0,
            },
        },
    },
})

configure("pylsp", {
    cmd = function(dispatchers, config)
        local root_dir = config.root_dir or vim.fn.getcwd()
        local venv_path = root_dir .. "/.venv"
        local venv_pylsp = venv_path .. "/bin/pylsp"
        local command = vim.fn.executable(venv_pylsp) == 1 and { venv_pylsp } or { "pylsp" }
        local env = config.cmd_env and vim.deepcopy(config.cmd_env) or nil

        if command[1] == venv_pylsp then
            env = vim.tbl_extend("force", env or {}, {
                VIRTUAL_ENV = venv_path,
                PATH = venv_path .. "/bin:" .. (vim.env.PATH or ""),
            })
        end

        return vim.lsp.rpc.start(command, dispatchers, {
            cwd = config.cmd_cwd,
            detached = config.detached,
            env = env,
        })
    end,
    root_markers = python_root_markers,
    settings = {
        pylsp = {
            plugins = {
                pycodestyle = { enabled = false },
                mccabe = { enabled = false },
                pyflakes = { enabled = false },
                flake8 = { enabled = false },
                autopep8 = { enabled = false },
                yapf = { enabled = false },
                jedi_completion = { enabled = false },
                jedi_hover = { enabled = false },
                jedi_references = { enabled = false },
                jedi_signature_help = { enabled = false },
                jedi_symbols = { enabled = false },
                pylsp_mypy = {
                    enabled = true,
                    live_mode = false,
                    strict = false,
                    config_sub_paths = { "mypy.ini" },
                },
            },
        },
    },
})

vim.lsp.enable({ "lua_ls", "ruff", "pyright", "gopls", "jsonls", "clangd", "pylsp" })
