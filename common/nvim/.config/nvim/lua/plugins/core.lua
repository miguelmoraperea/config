return {
    {
        "EdenEast/nightfox.nvim",
        config = function()
            vim.cmd("colorscheme nightfox")
        end,
    },

    {
        "folke/zen-mode.nvim",
        opts = {
            -- your configuration comes here
            -- or leave it empty to use the default settings
            -- refer to the configuration section below
        },
    },
    {
        "nvim-telescope/telescope.nvim",
        lazy = false,
        dependencies = {
            "nvim-lua/plenary.nvim",
            "nvim-telescope/telescope-fzf-native.nvim",
            "nvim-telescope/telescope-fzy-native.nvim",
            "nvim-telescope/telescope-ui-select.nvim",
            "nvim-telescope/telescope-project.nvim",
        },
        config = function()
            require("mmp.telescope")
        end,
    },

    {
        "nvim-tree/nvim-tree.lua",
        keys = {
            { "<Leader>m", "<Cmd>NvimTreeToggle<CR>" },
            { "<Leader>n", "<Cmd>NvimTreeFindFile<CR>" },
        },
        config = function()
            -- disable netrw at the very start of your init.lua (strongly advised)
            vim.g.loaded = 1
            vim.g.loaded_netrwPlugin = 1

            -- empty setup using defaults
            require("nvim-tree").setup({
                update_cwd = true,

                update_focused_file = {
                    enable = true,
                    update_cwd = false,
                    ignore_list = {},
                },
                git = {
                    enable = true,
                },
                view = {
                    adaptive_size = false,
                    width = 45,
                    side = "left",
                    relativenumber = true,
                },
                renderer = {
                    icons = {
                        show = {
                            file = false,
                            folder = false,
                            git = false,
                        },
                        glyphs = {
                            folder = {
                                arrow_closed = "-",
                            },
                        },
                    },
                    indent_markers = {
                        enable = true,
                    },
                    highlight_git = true,
                    highlight_opened_files = "all",
                    group_empty = true,
                },
                actions = {
                    change_dir = {
                        enable = true,
                        global = true,
                        restrict_above_cwd = false,
                    },
                },
                filters = {
                    dotfiles = false,
                    custom = { "__pycache__", "releases" }, -- "build$"
                    git_ignored = false,
                },
                log = {
                    enable = true,
                    truncate = true,
                    types = {
                        diagnostics = true,
                        git = true,
                        profile = true,
                        watcher = true,
                    },
                },
            })
        end,
    },

    {
        "nvim-treesitter/nvim-treesitter",
        branch = "main",
        build = ":TSUpdate",
        lazy = false,
        config = function()
            -- norg is intentionally absent: its parsers are built by the tree-sitter-norg specs below
            require("nvim-treesitter").install({
                "c",
                "cpp",
                "lua",
                "python",
                "rust",
                "json",
                "yaml",
                "toml",
                "thrift",
                "fish",
                "java",
                "kotlin",
                "go",
                "markdown",
                "markdown_inline",
            })
            vim.api.nvim_create_autocmd("FileType", {
                group = vim.api.nvim_create_augroup("mmp-treesitter-start", {}),
                callback = function(ev)
                    pcall(vim.treesitter.start, ev.buf)
                end,
            })
        end,
    },

    {
        "williamboman/mason.nvim",
        build = ":MasonUpdate",
        config = function()
            require("mmp.mason").setup()
        end,
    },

    {
        "neovim/nvim-lspconfig",
    },

    {
        "hrsh7th/nvim-cmp",
        dependencies = {
            {
                "L3MON4D3/LuaSnip",
                build = "make install_jsregexp",
            },
            "hrsh7th/cmp-nvim-lsp",
            "hrsh7th/cmp-buffer",
            "hrsh7th/cmp-path",
            "hrsh7th/cmp-cmdline",
        },
        config = function()
            require("mmp.nvim-cmp")
        end,
    },

    {
        "AckslD/messages.nvim",
        config = function()
            require("messages").setup()
        end,
    },

    {
        "ThePrimeagen/harpoon",
        config = function()
            require("harpoon").setup({
                global_settings = {
                    save_on_toggle = true,
                    enter_on_sendcmd = true,
                    tmux_autoclose_windows = true,
                },
                menu = {
                    height = 20,
                    width = 120,
                },
            })

            vim.api.nvim_set_keymap(
                "n",
                "<Leader><Backspace>",
                '<Cmd>lua require("harpoon.ui").toggle_quick_menu()<CR>',
                { noremap = true }
            )
            vim.api.nvim_set_keymap(
                "n",
                "<Leader>mk",
                '<Cmd>lua require("harpoon.mark").add_file()<CR>',
                { noremap = true }
            )
            vim.api.nvim_set_keymap(
                "n",
                "<Leader>0",
                '<Cmd>lua require("harpoon.ui").nav_file(0)<CR>',
                { noremap = true }
            )
            vim.api.nvim_set_keymap(
                "n",
                "<Leader>1",
                '<Cmd>lua require("harpoon.ui").nav_file(1)<CR>',
                { noremap = true }
            )
            vim.api.nvim_set_keymap(
                "n",
                "<Leader>2",
                '<Cmd>lua require("harpoon.ui").nav_file(2)<CR>',
                { noremap = true }
            )
            vim.api.nvim_set_keymap(
                "n",
                "<Leader>3",
                '<Cmd>lua require("harpoon.ui").nav_file(3)<CR>',
                { noremap = true }
            )
            vim.api.nvim_set_keymap(
                "n",
                "<Leader>4",
                '<Cmd>lua require("harpoon.ui").nav_file(4)<CR>',
                { noremap = true }
            )
            vim.api.nvim_set_keymap(
                "n",
                "<Leader>5",
                '<Cmd>lua require("harpoon.ui").nav_file(5)<CR>',
                { noremap = true }
            )
            vim.api.nvim_set_keymap(
                "n",
                "<Leader>6",
                '<Cmd>lua require("harpoon.ui").nav_file(6)<CR>',
                { noremap = true }
            )
            vim.api.nvim_set_keymap(
                "n",
                "<Leader>7",
                '<Cmd>lua require("harpoon.ui").nav_file(7)<CR>',
                { noremap = true }
            )
            vim.api.nvim_set_keymap(
                "n",
                "<Leader>8",
                '<Cmd>lua require("harpoon.ui").nav_file(8)<CR>',
                { noremap = true }
            )
            vim.api.nvim_set_keymap(
                "n",
                "<Leader>9",
                '<Cmd>lua require("harpoon.ui").nav_file(9)<CR>',
                { noremap = true }
            )
            vim.api.nvim_set_keymap(
                "n",
                "<Leader>10",
                '<Cmd>lua require("harpoon.ui").nav_file(10)<CR>',
                { noremap = true }
            )

            -- Terminals
            vim.api.nvim_set_keymap(
                "n",
                "<Leader>t1",
                '<Cmd>lua require("harpoon.tmux").gotoTerminal(1)<CR>',
                { noremap = true }
            )
            vim.api.nvim_set_keymap(
                "n",
                "<Leader>t2",
                '<Cmd>lua require("harpoon.tmux").gotoTerminal(2)<CR>',
                { noremap = true }
            )
            vim.api.nvim_set_keymap(
                "n",
                "<Leader>t3",
                '<Cmd>lua require("harpoon.tmux").gotoTerminal(3)<CR>',
                { noremap = true }
            )
            vim.api.nvim_set_keymap(
                "n",
                "<Leader>t4",
                '<Cmd>lua require("harpoon.tmux").gotoTerminal(4)<CR>',
                { noremap = true }
            )
            vim.api.nvim_set_keymap(
                "n",
                "<Leader>t5",
                '<Cmd>lua require("harpoon.tmux").gotoTerminal(5)<CR>',
                { noremap = true }
            )

            -- Commands
            vim.api.nvim_set_keymap(
                "n",
                "<Leader><Backspace>c",
                '<Cmd>lua require("harpoon.cmd-ui").toggle_quick_menu()<CR>',
                { noremap = true }
            )
            vim.api.nvim_set_keymap(
                "n",
                "<Leader>c1",
                '<Cmd>lua require("harpoon.tmux").sendCommand(1, 1)<CR>',
                { noremap = true }
            )
            vim.api.nvim_set_keymap(
                "n",
                "<Leader>c2",
                '<Cmd>lua require("harpoon.tmux").sendCommand(2, 2)<CR>',
                { noremap = true }
            )
            vim.api.nvim_set_keymap(
                "n",
                "<Leader>c3",
                '<Cmd>lua require("harpoon.tmux").sendCommand(3, 3)<CR>',
                { noremap = true }
            )
            vim.api.nvim_set_keymap(
                "n",
                "<Leader>c4",
                '<Cmd>lua require("harpoon.tmux").sendCommand(4, 4)<CR>',
                { noremap = true }
            )
            vim.api.nvim_set_keymap(
                "n",
                "<Leader>c5",
                '<Cmd>lua require("harpoon.tmux").sendCommand(5, 5)<CR>',
                { noremap = true }
            )
        end,
    },

    -- {
    --     "jose-elias-alvarez/null-ls.nvim",
    --     config = function()
    --         require("mmp.null-ls")
    --     end,
    -- },

    {
        "jay-babu/mason-null-ls.nvim",
        lazy = false,
        dependencies = {
            "williamboman/mason.nvim",
            "nvimtools/none-ls.nvim",
        },
        config = function()
            require("mmp.mason").setup()
            require("mason-null-ls").setup({
                ensure_installed = {
                    "blue",
                    "jq",
                    -- "mypy",
                    -- "pycodestyle",
                    -- "pyright",
                    "spell",
                    "stylua",
                    -- "usort",
                    "kotlin-language-server",
                    -- "vulture",
                    -- C++ tools
                    "clangd",
                    "clang-format",
                },
                automatic_installation = false,
                handlers = {},
            })
            require("mmp.null-ls")
        end,
    },

    -- Compile the norg parsers directly. lazy.nvim would otherwise build them through
    -- luarocks, which fails to find its tree-sitter build backend and retries on every launch.
    {
        "nvim-neorg/tree-sitter-norg",
        build = "mkdir -p parser"
            .. " && cc -O2 -fPIC -Isrc -c src/parser.c -o parser/parser.o"
            .. " && c++ -O2 -fPIC -std=c++14 -shared -Isrc parser/parser.o src/scanner.cc -o parser/norg.so",
    },
    {
        "nvim-neorg/tree-sitter-norg-meta",
        build = "mkdir -p parser && cc -O2 -fPIC -shared -Isrc src/parser.c -o parser/norg_meta.so",
    },

    -- {
    --     "nvim-neorg/neorg",
    --     ft = "norg",
    --     opts = {
    --       load = {
    --                 ["core.defaults"] = {},
    --                 ["core.dirman"] = {
    --                     config = {
    --                         workspaces = {
    --                             notes = "~/Desktop/git/notes",
    --                         },
    --                         default_workspace = "home",
    --                     },
    --                 },
    --                 ["core.concealer"] = {},
    --             },
    --       },
    -- },

    {
        "vhyrro/luarocks.nvim",
        priority = 1000, -- We'd like this plugin to load first out of the rest
        config = true, -- This automatically runs `require("luarocks-nvim").setup()`
    },

    {
        "nvim-neorg/neorg",
        ft = "norg",
        cmd = "Neorg",
        priority = 30, -- treesitter is on default priority of 50, neorg should load after it.
        dependencies = { "luarocks.nvim" },
        config = function()
            require("neorg").setup({
                load = {
                    ["core.defaults"] = {},
                    ["core.dirman"] = {
                        config = {
                            workspaces = {
                                notes = "~/Desktop/git/notes",
                            },
                            default_workspace = "notes",
                        },
                    },
                    ["core.concealer"] = {},
                },
            })
        end,
    },

    {
        "numToStr/Comment.nvim",
        config = function()
            require("Comment").setup({
                toggler = {
                    line = "<Leader>c<Space>",
                    block = "<Leader>b<Space>",
                },
                opleader = {
                    line = "<Leader>c<Space>",
                    block = "<Leader>b<Space>",
                },
            })
        end,
    },

    {
        "catgoose/nvim-colorizer.lua",
        config = function()
            require("colorizer").setup()
            -- require 'colorizer'.setup(nil, { RRGGBBAA = true; })
        end,
    },

    {
        -- "viniarck/telescope-tmuxdir.nvim",
        "miguelmoraperea/telescope-tmuxdir.nvim",
        -- dir = "~/Desktop/git/telescope-tmuxdir.nvim",
        keys = {
            { "<Leader>fx", "<Cmd>Telescope tmuxdir sessions<CR>" },
            { "<Leader>fi", "<Cmd>Telescope tmuxdir dirs<CR>" },
        },
    },

    { "junegunn/gv.vim",            dependencies = { "tpope/vim-fugitive" } },

    {
        "dlyongemallo/diffview.nvim",
        dependencies = { "nvim-tree/nvim-web-devicons", "echasnovski/mini.icons" },
        config = function()
            vim.keymap.set("n", "<Leader>dn", "]czz", { noremap = false })
            vim.keymap.set("n", "<Leader>dp", "[czz", { noremap = false })

            local panel = require("diffview.ui.panel").Panel
            local get_config = panel.get_config
            panel.get_config = function(self)
                local validate = vim.validate
                vim.validate = function(name, ...)
                    if type(name) ~= "table" then
                        return validate(name, ...)
                    end
                    for key, spec in vim.spairs(name) do
                        validate(key, spec[1], spec[2], spec[3])
                    end
                end
                local ok, config = pcall(get_config, self)
                vim.validate = validate
                if not ok then
                    error(config, 0)
                end
                return config
            end

            require("diffview").setup({
                file_panel = {
                    win_config = {
                        position = "left",
                        -- height = 20,
                        width = 50,
                    },
                },
                view = {
                    default = {
                        layout = "diff2_horizontal",
                        winbar_info = false,
                    },
                    merge_tool = {
                        layout = "diff3_horizontal",
                        disable_diagnostics = true,
                        winbar_info = true,
                    },
                    file_history = {
                        layout = "diff2_horizontal",
                        winbar_info = false,
                    },
                },
                hooks = {
                    diff_buf_read = function(bufnr)
                        -- Disable automatic fold opening in diffview buffers
                        vim.api.nvim_set_option_value("foldopen", "", {})
                        for _, winid in ipairs(vim.fn.win_findbuf(bufnr)) do
                            vim.api.nvim_set_option_value("foldenable", true, { win = winid })
                        end
                    end,
                    view_closed = function()
                        local pr_review = require("mmp.pr_review")
                        if pr_review.is_active() then
                            pr_review.end_review()
                        else
                            require("mmp.pr_gitsigns").on_diffview_close()
                        end
                    end,
                },
            })
        end,
    },

    {
        "MunifTanjim/nui.nvim",
    },

    {
        "folke/snacks.nvim",
        lazy = false,
        priority = 1000,
        opts = {},
    },

    {
        "coder/claudecode.nvim",
        dependencies = { "folke/snacks.nvim" },
        lazy = false,
        opts = {
            panel = {
                width = 80,
                position = "right",
            },
        },
        keys = {
            { "<leader>a",  nil,                              desc = "AI/Claude Code" },
            { "<leader>ac", "<cmd>ClaudeCode<cr>",            desc = "Toggle Claude" },
            { "<leader>af", "<cmd>ClaudeCodeFocus<cr>",       desc = "Focus Claude" },
            { "<leader>ar", "<cmd>ClaudeCode --resume<cr>",   desc = "Resume Claude" },
            { "<leader>aC", "<cmd>ClaudeCode --continue<cr>", desc = "Continue Claude" },
            { "<leader>am", "<cmd>ClaudeCodeSelectModel<cr>", desc = "Select Claude model" },
            { "<leader>ab", "<cmd>ClaudeCodeAdd %<cr>",       desc = "Add current buffer" },
            { "<leader>as", "<cmd>ClaudeCodeSend<cr>",        mode = "v",                  desc = "Send to Claude" },
            {
                "<leader>as",
                "<cmd>ClaudeCodeTreeAdd<cr>",
                desc = "Add file",
                ft = { "NvimTree", "neo-tree", "oil", "minifiles", "netrw" },
            },
            -- Diff management
            { "<leader>aa", "<cmd>ClaudeCodeDiffAccept<cr>", desc = "Accept diff" },
            { "<leader>ad", "<cmd>ClaudeCodeDiffDeny<cr>",   desc = "Deny diff" },
        },
    },

    {
        "lewis6991/gitsigns.nvim",
        config = function()
            require("mmp.gitsigns").setup()
            require("gitsigns").setup({
                -- signs                        = {
                --     add          = { text = '┃' },
                --     change       = { text = '┃' },
                --     delete       = { text = '_' },
                --     topdelete    = { text = '‾' },
                --     changedelete = { text = '~' },
                --     untracked    = { text = '┆' },
                -- },
                signs_staged = {
                    add = { text = "┃" },
                    change = { text = "┃" },
                    delete = { text = "_" },
                    topdelete = { text = "‾" },
                    changedelete = { text = "~" },
                    untracked = { text = "┆" },
                },
                signs_staged_enable = true,
                signcolumn = true, -- Toggle with `:Gitsigns toggle_signs`
                numhl = false, -- Toggle with `:Gitsigns toggle_numhl`
                linehl = false, -- Toggle with `:Gitsigns toggle_linehl`
                word_diff = false, -- Toggle with `:Gitsigns toggle_word_diff`
                watch_gitdir = {
                    follow_files = true,
                },
                auto_attach = true,
                attach_to_untracked = false,
                current_line_blame = false, -- Toggle with `:Gitsigns toggle_current_line_blame`
                current_line_blame_opts = {
                    virt_text = true,
                    virt_text_pos = "eol", -- 'eol' | 'overlay' | 'right_align'
                    delay = 1000,
                    ignore_whitespace = false,
                    virt_text_priority = 100,
                    use_focus = true,
                },
                current_line_blame_formatter = "<author>, <author_time:%R> - <summary>",
                sign_priority = 6,
                update_debounce = 100,
                status_formatter = nil, -- Use default
                max_file_length = 40000, -- Disable if file is longer than this (in lines)
                preview_config = {
                    -- Options passed to nvim_open_win
                    border = "single",
                    style = "minimal",
                    relative = "cursor",
                    row = 0,
                    col = 1,
                },
                on_attach = function(bufnr)
                    local gitsigns = require("gitsigns")

                    local function map(mode, l, r, opts)
                        opts = opts or {}
                        opts.buf = bufnr
                        vim.keymap.set(mode, l, r, opts)
                    end

                    -- Navigation
                    map("n", "{c", function()
                        if vim.wo.diff then
                            vim.cmd.normal({ "{c", bang = true })
                        else
                            gitsigns.nav_hunk("next")
                        end
                    end)

                    map("n", "(c", function()
                        if vim.wo.diff then
                            vim.cmd.normal({ "(c", bang = true })
                        else
                            gitsigns.nav_hunk("prev")
                        end
                    end)

                    -- Actions
                    map("n", "<leader>hs", gitsigns.stage_hunk)
                    map("n", "<leader>hr", gitsigns.reset_hunk)

                    map("v", "<leader>hs", function()
                        gitsigns.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
                    end)

                    map("v", "<leader>hr", function()
                        gitsigns.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
                    end)

                    map("n", "<leader>hS", gitsigns.stage_buffer)
                    map("n", "<leader>hR", gitsigns.reset_buffer)
                    map("n", "<leader>hp", gitsigns.preview_hunk)
                    map("n", "<leader>hi", gitsigns.preview_hunk_inline)

                    map("n", "<leader>hb", function()
                        gitsigns.blame_line({ full = true })
                    end)

                    map("n", "<leader>hd", gitsigns.diffthis)

                    map("n", "<leader>hD", function()
                        gitsigns.diffthis("~")
                    end)

                    map("n", "<leader>hQ", function()
                        gitsigns.setqflist("all")
                    end)
                    map("n", "<leader>hq", gitsigns.setqflist)

                    -- Toggles
                    map("n", "<leader>tb", gitsigns.toggle_current_line_blame)
                    map("n", "<leader>tw", gitsigns.toggle_word_diff)
                    map("n", "<leader>gh", "<cmd>GitsignsToggleAll<CR>")

                    -- Text object
                    map({ "o", "x" }, "ih", gitsigns.select_hunk)
                end,
            })

            local show_all_changes = false
            vim.api.nvim_create_user_command("GitsignsToggleAll", function()
                show_all_changes = not show_all_changes
                local gs = require("gitsigns")
                gs.toggle_linehl(show_all_changes)
                gs.toggle_deleted(show_all_changes)
                require("mmp.aerial_git").set_enabled(show_all_changes)
            end, { desc = "Toggle linehl + deleted together" })
        end,
    },
}
