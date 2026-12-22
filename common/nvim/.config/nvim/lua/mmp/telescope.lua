local actions = require("telescope.actions")
local action_state = require("telescope.actions.state")
local utils = require("telescope.utils")
local entry_display = require("telescope.pickers.entry_display")
local pickers = require("telescope.pickers")
local finders = require("telescope.finders")
local conf = require("telescope.config").values
local previewers = require("telescope.previewers")

require("telescope").setup({
    defaults = {
        vimgrep_arguments = {
            "rg",
            "--color=never",
            "--no-heading",
            "--with-filename",
            "--line-number",
            "--column",
            "--smart-case",
            "--hidden",
        },
        prompt_prefix = "> ",
        initial_mode = "insert",
        selection_strategy = "reset",
        sorting_strategy = "ascending",
        layout_strategy = "vertical",
        layout_config = {
            horizontal = {
                width = 0.75,
                prompt_position = "top",
                preview_cutoff = 120,
            },
            vertical = {
                width = 0.7,
                preview_cutoff = 0,
            },
        },
        file_sorter = require("telescope.sorters").get_fzy_sorter,
        file_ignore_patterns = {
            "%.git",
            "releases",
            "__pycache__",
            "venv",
            "^.null-ls*",
            "build",
            "bin/main/",
            "bin/test/",
            "main/conf",
            "main/assembly",
        },
        generic_sorter = require("telescope.sorters").get_generic_fuzzy_sorter,
        path_display = {},
        winblend = 0,
        border = {},
        borderchars = { "─", "│", "─", "│", "╭", "╮", "╯", "╰" },
        color_devicons = true,
        use_less = true,
        set_env = { ["COLORTERM"] = "truecolor" }, -- default = nil,
        file_previewer = require("telescope.previewers").vim_buffer_cat.new,
        grep_previewer = require("telescope.previewers").vim_buffer_vimgrep.new,
        qflist_previewer = require("telescope.previewers").vim_buffer_qflist.new,
        -- Developer configurations: Not meant for general override
        buffer_previewer_maker = require("telescope.previewers").buffer_previewer_maker,
    },
    extensions = {
        fzy_native = {
            override_generic_sorter = true,
            override_file_sorter = true,
        },
        project = {
            base_dirs = {
                "~/Desktop/git",
            },
            hidden_files = true,
            theme = "dropdown",
            order_by = "ascending",
            search_by = "title",
            sync_with_nvim_tree = false,
        },
        tmuxdir = {
         base_dirs = {
             "~/Desktop",
             "~/Desktop/git",
             "~/Desktop/git/config/common",
         },
         find_cmd = {"find", "-mindepth", "1", "-maxdepth", "1", "-type", "d"},
        -- selected=$(find ~/Desktop ~/Desktop/git ~/Desktop/p4 ~/Desktop/p4/ml/apps/services ~/Desktop/git/config/common -mindepth 1 -maxdepth 1 -type d | fzf)
       },
    },
})

require("telescope").load_extension("fzy_native")
require("telescope").load_extension("ui-select")
require("telescope").load_extension("project")
require('telescope').load_extension('fzy_native')
-- require('telescope').load_extension("ui-select")

local M = {}

M.search_dotfiles = function()
    require("telescope.builtin").find_files({
        prompt_title = "< VimRC >",
        cwd = "~/.config/nvim",
        hidden = true,
    })
end

M.git_branches = function()
    require("telescope.builtin").git_branches({
        attach_mappings = function(_, map)
            map("i", "<c-d>", actions.git_delete_branch)
            map("n", "<c-d>", actions.git_delete_branch)
            return true
        end,
    })
end

M.spellcheck = function()
    local pickers = require("telescope.pickers")
    local finders = require("telescope.finders")
    local make_entry = require("telescope.make_entry")

    local locations = vim.fn.getqflist()

    if vim.tbl_isempty(locations) then
        return
    end

    pickers
        .new({
            prompt_title = "SpellCheck",
            finder = finders.new_table({
                results = locations,
                entry_maker = make_entry.gen_from_quickfix(),
            }),
        })
        :find()
end

M.find_files_under = function()
    require("telescope.builtin").find_files({
        prompt_title = "< Find files under... >",
        cwd = vim.fn.expand("%:p:h"),
    })
end

M.mappings = function()
    -- TODO: When selected, open the file where the mapping is defined
    local pickers = require("telescope.pickers")
    local finders = require("telescope.finders")
    local sorters = require("telescope.sorters")
    local make_entry = require("telescope.make_entry")

    local map_output = vim.api.nvim_exec2("map", { output = true }).output

    local locations = {}
    for line in map_output:gmatch("([^\n]*)\n?") do
        table.insert(locations, line)
    end

    if vim.tbl_isempty(locations) then
        return
    end

    pickers
        .new({
            prompt_title = "Mappings",
            finder = finders.new_table({
                results = locations,
            }),
            sorter = sorters.get_generic_fuzzy_sorter(),
        })
        :find()
end

M.grep_word_under_cursor = function()
    opts = opts or {}

    local register = vim.fn.expand("<cword>")

    opts.path_display = { "absolute" }
    opts.word_match = "-w"
    opts.search = register

    require("telescope.builtin").grep_string(opts)
end

M.buffers = function()
    require("telescope.builtin").buffers({
        attach_mappings = function(_, map)
            map("i", "<c-d>", actions.delete_buffer)
            return true
        end,
    })
end

local function set_background(content)
    local os = vim.inspect(vim.fn.system("uname"))
    os = string.gsub(os, "\\n", "")
    os = string.gsub(os, '"', "")
    local cmd = ""
    if os == "Linux" then
        cmd = "feh --bg-fill " .. content
    else
        cmd = "changeBackground " .. content
    end
    vim.fn.system(cmd)
end

local function delete_background(prompt_bufnr, map)
    local function rm_background()
        local content = require("telescope.actions.state").get_selected_entry(prompt_bufnr)
        local file = content.cwd .. "/" .. content.value
        local cmd = "rm -f " .. file
        -- TODO: Add confirmation before deleting the file
        vim.fn.system(cmd)
    end

    map("i", "<C-d>", function()
        rm_background()
    end)
end

local function select_background(prompt_bufnr, map)
    local function set_the_background(close)
        local content = require("telescope.actions.state").get_selected_entry(prompt_bufnr)
        set_background(content.cwd .. "/" .. content.value)
        if close then
            require("telescope.actions").close(prompt_bufnr)
        end
    end

    map("i", "<C-p>", function()
        set_the_background()
    end)

    map("i", "<CR>", function()
        set_the_background(true)
    end)
end

local function image_selector(prompt, cwd)
    return function()
        require("telescope.builtin").find_files({
            prompt_title = prompt,
            cwd = cwd,
            previewer = false,
            attach_mappings = function(prompt_bufnr, map)
                select_background(prompt_bufnr, map)
                delete_background(prompt_bufnr, map)

                -- Please continue mapping (attaching additional key maps):
                -- Ctrl+n/p to move up and down the list.
                return true
            end,
        })
    end
end

M.background_selector = image_selector("< Background Selector > ", "~/Desktop/git/backgrounds")

local diff_commit = function(prompt_bufnr, mode)
    local selection = action_state.get_selected_entry()
    require("telescope.actions").close(prompt_bufnr)
    -- vim.cmd(string.format('call VimDiffView("%s")', selection.value))
    vim.cmd(string.format("DiffviewOpen %s", selection.value))
end

M.git_commits = function(opts)
    local output =
        utils.get_os_command_output({ "git", "log", "--pretty=format:%h/%s/%an", "--abbrev-commit", "--", "." })

    local results = {}
    local parse_line = function(line)
        local fields = vim.split(line, "/", true)
        local entry = {
            hash = fields[1],
            subject = fields[2],
            author = fields[3],
        }
        local index = 1
        if entry.hash ~= "*" then
            index = #results + 1
        end
        -- P(results)
        table.insert(results, index, entry)
    end

    for _, line in ipairs(output) do
        parse_line(line)
    end

    local displayer = entry_display.create({
        separator = " ",
        items = {
            { width = 10 },
            { width = 80 },
            { width = 20 },
        },
    })

    local make_display = function(entry)
        return displayer({
            { entry.hash },
            { entry.subject, "TelescopeResultsIdentifier" },
            { entry.author },
        })
    end

    local entry_maker = function(entry)
        entry.value = entry.hash
        entry.ordinal = entry.subject .. entry.author .. entry.hash
        entry.display = make_display
        return entry
    end

    opts.entry_maker = entry_maker

    pickers
        .new(opts, {
            prompt_title = "Custom Git Commits",
            finder = finders.new_table({
                results = results,
                entry_maker = function(entry)
                    entry.value = entry.hash
                    entry.ordinal = entry.subject .. entry.author .. entry.hash
                    entry.display = make_display
                    return entry
                end,
            }),
            previewer = previewers.git_commit_message.new(opts),
            sorter = conf.file_sorter(opts),
            attach_mappings = function(_, map)
                actions.select_default:replace(actions.git_checkout)
                map("i", "<c-d>", diff_commit)
                map("n", "<c-d>", diff_commit)
                return true
            end,
        })
        :find()
end

M.git_file_commits = function(opts)
    opts = opts or {}
    local current_file = vim.fn.expand('%')
    if current_file == '' then
        vim.notify('No file is currently open', vim.log.levels.ERROR)
        return
    end

    -- Get the git root directory
    local git_root = vim.fn.systemlist('git rev-parse --show-toplevel')[1]
    if not git_root then
        vim.notify('Not in a git repository', vim.log.levels.ERROR)
        return
    end

    local output = utils.get_os_command_output({
        "git",
        "log",
        "--pretty=format:%h/%s/%an/%ad",
        "--date=format:%Y-%m-%d %H:%M",
        "--abbrev-commit",
        "--",
        current_file
    })

    if vim.tbl_isempty(output) then
        vim.notify('No git history found for this file', vim.log.levels.WARN)
        return
    end

    local results = {}
    local parse_line = function(line)
        local fields = vim.split(line, "/", true)
        local entry = {
            hash = fields[1],
            subject = fields[2],
            author = fields[3],
            date = fields[4]
        }
        table.insert(results, entry)
    end

    for _, line in ipairs(output) do
        parse_line(line)
    end

    local displayer = entry_display.create({
        separator = " ",
        items = {
            { width = 10 },  -- hash
            { width = 50 },  -- subject
            { width = 20 },  -- author
            { width = 20 },  -- date
        },
    })

    local make_display = function(entry)
        return displayer({
            { entry.hash, "TelescopeResultsIdentifier" },
            { entry.subject },
            { entry.author, "TelescopeResultsComment" },
            { entry.date, "TelescopeResultsComment" },
        })
    end

    pickers.new(opts, {
        prompt_title = "Git File History: " .. current_file,
        finder = finders.new_table({
            results = results,
            entry_maker = function(entry)
                entry.value = entry.hash
                entry.ordinal = entry.subject .. entry.author .. entry.date .. entry.hash
                entry.display = make_display
                return entry
            end,
        }),
        previewer = previewers.git_commit_message.new(opts),
        sorter = conf.file_sorter(opts),
        attach_mappings = function(_, map)
            actions.select_default:replace(actions.git_checkout)
            map("i", "<c-d>", diff_commit)
            map("n", "<c-d>", diff_commit)
            return true
        end,
    }):find()
end

-- GitHub API helpers
local function get_github_token()
    local token = os.getenv("NVIM_GITHUB_TOKEN")
    if not token then
        vim.notify("Please set NVIM_GITHUB_TOKEN environment variable", vim.log.levels.ERROR)
        return nil
    end
    return token
end

local function github_api_request(endpoint)
    local token = get_github_token()
    if not token then
        return nil
    end

    local curl_cmd = string.format(
        'curl -s -H "Authorization: token %s" -H "Accept: application/vnd.github.v3+json" "https://api.github.com%s"',
        token, endpoint
    )
    local handle = io.popen(curl_cmd)
    local response = handle:read("*a")
    handle:close()

    return vim.fn.json_decode(response)
end

local function get_team_members()
    local response = github_api_request("/orgs/Shopify/teams/data-ingestion/members")
    if not response then
        return {}
    end

    local members = {}
    for _, member in ipairs(response) do
        table.insert(members, {
            login = member.login,
            name = member.name or member.login,
            avatar_url = member.avatar_url,
            html_url = member.html_url
        })
    end

    return members
end

local function get_current_repo()
    -- Get the current repository name from git remote
    local remote_url = vim.fn.system("git config --get remote.origin.url 2>/dev/null"):gsub("%s+", "")
    if remote_url == "" then
        return nil
    end

    -- Extract org and repo name from various URL formats (Shopify/ or shop/)
    local org, repo_name = remote_url:match("github%.com[:/]([^/]+)/([^/%.]+)")
    if not repo_name then
        return nil, nil
    end
    return repo_name, org
end

local function get_user_prs(username)
    local current_repo, org = get_current_repo()
    if not current_repo then
        vim.notify("Not in a git repository or no GitHub remote found", vim.log.levels.ERROR)
        return {}
    end

    -- Search for open PRs only (including drafts) in the current repository
    local repo_query = string.format("repo:%s/%s", org, current_repo)
    local all_prs_response = github_api_request(string.format("/search/issues?q=author:%s+is:pr+state:open+%s", username, repo_query))

    local prs = {}
    local seen_numbers = {}

    if all_prs_response and all_prs_response.items then
        for _, pr in ipairs(all_prs_response.items) do
            -- Avoid duplicates by checking if we've seen this PR number before
            if not seen_numbers[pr.number] then
                seen_numbers[pr.number] = true

                -- Determine state based on PR properties (all results are open, but may be draft)
                local state = pr.draft and "draft" or "open"

                table.insert(prs, {
                    number = pr.number,
                    title = pr.title,
                    state = state,
                    html_url = pr.html_url,
                    created_at = pr.created_at,
                    updated_at = pr.updated_at,
                    repo_name = current_repo,
                    labels = pr.labels or {}
                })
            end
        end
    end

    -- Sort by updated_at (most recent first)
    table.sort(prs, function(a, b) return a.updated_at > b.updated_at end)

    return prs
end

local function open_pr_with_diffview(pr_number)
    require("mmp.pr_review").start_review(pr_number)
end

M.team_members_picker = function()
    local members = get_team_members()

    if vim.tbl_isempty(members) then
        vim.notify("No team members found or API error", vim.log.levels.ERROR)
        return
    end

    local displayer = entry_display.create({
        separator = " ",
        items = {
            { width = 20 },  -- login
            { width = 30 },  -- name
        },
    })

    local make_display = function(entry)
        return displayer({
            { entry.login, "TelescopeResultsIdentifier" },
            { entry.name, "TelescopeResultsComment" },
        })
    end

    pickers.new({}, {
        prompt_title = "Team Members - Core Analytics Data Team",
        finder = finders.new_table({
            results = members,
            entry_maker = function(entry)
                entry.value = entry.login
                entry.ordinal = entry.login .. " " .. entry.name
                entry.display = make_display
                return entry
            end,
        }),
        sorter = conf.file_sorter({}),
        attach_mappings = function(_, map)
            actions.select_default:replace(function(prompt_bufnr)
                local selection = action_state.get_selected_entry()
                actions.close(prompt_bufnr)
                M.user_prs_picker(selection.value)
            end)
            return true
        end,
    }):find()
end

M.user_prs_picker = function(username)
    local prs = get_user_prs(username)
    local current_repo = get_current_repo()  -- org not needed here, just for display

    if vim.tbl_isempty(prs) then
        vim.notify("No PRs found for " .. username .. " in " .. (current_repo or "current repo"), vim.log.levels.WARN)
        return
    end

    local displayer = entry_display.create({
        separator = " ",
        items = {
            { width = 6 },   -- number
            { width = 8 },   -- state
            { width = 50 },  -- title
            { width = 20 },  -- repo
            { width = 12 },  -- updated
        },
    })

    local make_display = function(entry)
        local state_color = entry.state == "open" and "TelescopeResultsIdentifier" or "TelescopeResultsComment"
        local date = entry.updated_at:match("(%d%d%d%d%-%d%d%-%d%d)")

        return displayer({
            { "#" .. entry.number, "TelescopeResultsNumber" },
            { entry.state, state_color },
            { entry.title },
            { entry.repo_name, "TelescopeResultsComment" },
            { date, "TelescopeResultsComment" },
        })
    end

    pickers.new({}, {
        prompt_title = "PRs by " .. username .. " in " .. (current_repo or "current repo"),
        finder = finders.new_table({
            results = prs,
            entry_maker = function(entry)
                entry.value = entry.number
                entry.ordinal = entry.title .. " " .. entry.repo_name .. " " .. entry.number
                entry.display = make_display
                return entry
            end,
        }),
        sorter = conf.file_sorter({}),
        attach_mappings = function(_, map)
            actions.select_default:replace(function(prompt_bufnr)
                local selection = action_state.get_selected_entry()
                actions.close(prompt_bufnr)
                open_pr_with_diffview(selection.value)
            end)

            -- Add shortcut to open PR with diffview (similar to git_file_commits)
            map("i", "<c-d>", function(prompt_bufnr)
                local selection = action_state.get_selected_entry()
                actions.close(prompt_bufnr)
                open_pr_with_diffview(selection.value)
            end)

            map("n", "<c-d>", function(prompt_bufnr)
                local selection = action_state.get_selected_entry()
                actions.close(prompt_bufnr)
                open_pr_with_diffview(selection.value)
            end)

            -- Add shortcut to open PR in browser
            map("i", "<c-o>", function(prompt_bufnr)
                local selection = action_state.get_selected_entry()
                local pr_data = nil
                for _, pr in ipairs(prs) do
                    if pr.number == selection.value then
                        pr_data = pr
                        break
                    end
                end
                if pr_data then
                    local cmd = "silent ! open -a 'Google Chrome' -n --args " .. pr_data.html_url
                    vim.cmd(cmd)
                end
            end)

            return true
        end,
    }):find()
end

-- Create a command to start the team PR workflow
M.team_pr_workflow = function()
    M.team_members_picker()
end

-- Alternative: Manual username input for PR workflow
M.manual_user_pr_workflow = function()
    local Input = require("nui.input")
    local event = require("nui.utils.autocmd").event

    local input = Input({
        position = "50%",
        size = {
            width = 30,
        },
        border = {
            style = "single",
            text = {
                top = "GitHub Username",
                top_align = "center",
            },
        },
        win_options = {
            winhighlight = "Normal:Normal,FloatBorder:Normal",
        },
    }, {
        prompt = "> ",
        default_value = "",
        on_close = function()
            print("Input Closed!")
        end,
        on_submit = function(value)
            if value and value ~= "" then
                M.user_prs_picker(value)
            end
        end,
    })

    -- mount/open the component
    input:mount()

    -- unmount component when cursor leaves buffer
    input:on(event.BufLeave, function()
        input:unmount()
    end)
end

-- Function to get current branch name
local function get_current_branch(cwd)
    local command = { "git" }
    if cwd then
        vim.list_extend(command, { "-C", cwd })
    end
    vim.list_extend(command, { "rev-parse", "--abbrev-ref", "HEAD" })

    local result = vim.system(command, { text = true }):wait()
    local branch = vim.trim(result.stdout or "")
    if result.code ~= 0 or branch == "" then
        return nil
    end
    return branch
end

-- Function to find PR for current branch
local function get_pr_for_current_branch()
    local current_repo, org = get_current_repo()
    local current_branch = get_current_branch()

    if not current_repo then
        vim.notify("Not in a git repository or no GitHub remote found", vim.log.levels.ERROR)
        return nil
    end

    if not current_branch then
        vim.notify("Could not determine current branch", vim.log.levels.ERROR)
        return nil
    end

    if current_branch == "main" or current_branch == "master" then
        vim.notify("Currently on main/master branch - no PR expected", vim.log.levels.WARN)
        return nil
    end

    -- First, try to search for PRs with the current branch as head
    local repo_query = string.format("repo:%s/%s", org, current_repo)
    local branch_query = string.format("head:%s", current_branch)
    local search_query = string.format("is:pr+state:open+%s+%s", repo_query, branch_query)

    local response = github_api_request(string.format("/search/issues?q=%s", search_query))

    -- If we found a PR, return it
    if response and response.items and #response.items > 0 then
        local pr = response.items[1]
        return {
            number = pr.number,
            title = pr.title,
            html_url = pr.html_url,
            state = pr.draft and "draft" or "open",
            branch = current_branch,
            repo = current_repo
        }
    end

    -- If no PR found and branch looks like "pr-XXXX", try to get PR by number
    local pr_number = current_branch:match("^pr%-(%d+)$")
    if pr_number then
        local pr_response = github_api_request(string.format("/repos/%s/%s/pulls/%s", org, current_repo, pr_number))
        if pr_response and pr_response.number then
            return {
                number = pr_response.number,
                title = pr_response.title,
                html_url = pr_response.html_url,
                state = pr_response.draft and "draft" or "open",
                branch = current_branch,
                repo = current_repo
            }
        end
    end

    vim.notify("No open PR found for branch: " .. current_branch, vim.log.levels.WARN)
    return nil
end

-- Function to open PR in browser
M.open_current_branch_pr = function()
    local pr = get_pr_for_current_branch()

    if not pr then
        return
    end

    vim.notify(string.format("Opening PR #%d: %s", pr.number, pr.title), vim.log.levels.INFO)

    local cmd = "silent ! open -a 'Google Chrome' -n --args " .. pr.html_url
    vim.cmd(cmd)
end

local commit_field_separator = string.char(31)
local commit_format = "%h%x1f%s%x1f%an%x1f%ad"

local function find_git_root(cwd)
    local result = vim.system({ "git", "-C", cwd, "rev-parse", "--show-toplevel" }, { text = true }):wait()
    local git_root = vim.trim(result.stdout or "")
    if result.code ~= 0 or git_root == "" then
        return nil
    end
    return vim.fs.normalize(git_root)
end

local function find_history_scope(cwd, git_root)
    local directory = vim.fs.normalize(cwd)
    while directory == git_root or vim.startswith(directory, git_root .. "/") do
        if vim.fn.filereadable(directory .. "/zone.nix") == 1 then
            return directory, true
        end
        if directory == git_root then
            break
        end
        directory = vim.fs.dirname(directory)
    end
    return vim.fs.normalize(cwd), false
end

local function relative_to_root(path, git_root)
    if path == git_root then
        return "."
    end
    return path:sub(#git_root + 2)
end

local function parse_commit(line)
    local fields = vim.split(line, commit_field_separator, { plain = true })
    if #fields ~= 4 then
        return nil
    end
    return {
        hash = fields[1],
        subject = fields[2],
        author = fields[3],
        date = fields[4],
    }
end

M.pr_commits = function(opts)
    opts = opts or {}

    local cwd = vim.fn.getcwd()
    local git_root = find_git_root(cwd)
    if not git_root then
        vim.notify("Not in a git repository", vim.log.levels.ERROR)
        return
    end

    local current_branch = get_current_branch(git_root)
    if not current_branch then
        vim.notify("Could not determine current branch", vim.log.levels.ERROR)
        return
    end

    local pr_gitsigns = require("mmp.pr_gitsigns")
    local main_branch = pr_gitsigns.get_main_branch()
    local is_trunk = current_branch == "main" or current_branch == "master" or current_branch == main_branch
    local merge_base
    local prompt_title
    local command = {
        "git", "-C", git_root, "log",
        "--no-merges",
        "--pretty=tformat:" .. commit_format,
        "--date=format:%Y-%m-%d %H:%M",
        "--abbrev-commit",
    }

    if is_trunk then
        local scope, is_zone = find_history_scope(cwd, git_root)
        local relative_scope = relative_to_root(scope, git_root)
        table.insert(command, "--max-count=100")
        vim.list_extend(command, { "HEAD", "--", relative_scope })
        prompt_title = string.format(
            "Recent %s Commits (%s)",
            is_zone and "Zone" or "Directory",
            relative_scope
        )
    else
        merge_base = require("mmp.pr_gitsigns").get_merge_base()
        if not merge_base then
            vim.notify("Could not determine PR base or merge base", vim.log.levels.ERROR)
            return
        end
        table.insert(command, merge_base .. "..HEAD")
    end

    local displayer = entry_display.create({
        separator = " ",
        items = {
            { width = 10 },
            { width = 60 },
            { width = 20 },
            { width = 18 },
        },
    })

    local make_display = function(entry)
        return displayer({
            { entry.hash, "TelescopeResultsIdentifier" },
            { entry.subject },
            { entry.author, "TelescopeResultsComment" },
            { entry.date, "TelescopeResultsComment" },
        })
    end

    local make_entry = function(entry)
        entry.value = entry.hash
        entry.ordinal = entry.subject .. " " .. entry.author .. " " .. entry.hash
        entry.display = make_display
        return entry
    end

    local finder
    if is_trunk then
        finder = finders.new_oneshot_job(command, {
            entry_maker = function(line)
                local entry = parse_commit(line)
                return entry and make_entry(entry) or nil
            end,
        })
    else
        local output = utils.get_os_command_output(command)
        if vim.tbl_isempty(output) then
            vim.notify("No commits in this branch vs " .. merge_base:sub(1, 8), vim.log.levels.INFO)
            return
        end

        local results = {}
        for _, line in ipairs(output) do
            local entry = parse_commit(line)
            if entry then
                table.insert(results, entry)
            end
        end
        finder = finders.new_table({
            results = results,
            entry_maker = make_entry,
        })
        prompt_title = "PR Commits (vs " .. merge_base:sub(1, 8) .. ")"
    end

    local commit_previewer = previewers.new_buffer_previewer({
        title = "Commit",
        define_preview = function(self, entry)
            local lines = vim.fn.systemlist({
                "git", "-C", git_root, "show", "--color=never", entry.value,
            })
            vim.api.nvim_buf_set_lines(self.state.bufnr, 0, -1, false, lines)
            vim.bo[self.state.bufnr].filetype = "git"
        end,
    })

    pickers.new(opts, {
        prompt_title = prompt_title,
        finder = finder,
        previewer = commit_previewer,
        sorter = conf.file_sorter(opts),
        attach_mappings = function(_, map)
            actions.select_default:replace(function(prompt_bufnr)
                local selection = action_state.get_selected_entry()
                actions.close(prompt_bufnr)
                M.commit_changed_files(selection.value, opts)
            end)
            map("i", "<c-d>", function(prompt_bufnr)
                local selection = action_state.get_selected_entry()
                actions.close(prompt_bufnr)
                vim.cmd("DiffviewOpen " .. selection.value .. "^!")
            end)
            map("n", "<c-d>", function(prompt_bufnr)
                local selection = action_state.get_selected_entry()
                actions.close(prompt_bufnr)
                vim.cmd("DiffviewOpen " .. selection.value .. "^!")
            end)
            return true
        end,
    }):find()
end

M.commit_changed_files = function(sha, opts)
    opts = opts or {}

    local git_root = vim.fn.systemlist("git rev-parse --show-toplevel")[1]
    if not git_root or git_root == "" then
        vim.notify("Not in a git repository", vim.log.levels.ERROR)
        return
    end

    local raw = vim.fn.systemlist(string.format(
        "git -C %s diff-tree --no-commit-id --name-only -r %s",
        vim.fn.shellescape(git_root),
        vim.fn.shellescape(sha)
    ))

    local files = {}
    for _, f in ipairs(raw) do
        if f ~= "" then
            table.insert(files, f)
        end
    end

    if vim.tbl_isempty(files) then
        vim.notify("No files changed in commit " .. sha:sub(1, 8), vim.log.levels.INFO)
        return
    end

    local diff_previewer = previewers.new_buffer_previewer({
        title = "Changes in " .. sha:sub(1, 8),
        define_preview = function(self, entry)
            local cmd = string.format(
                "git -C %s show --color=never %s -- %s",
                vim.fn.shellescape(git_root),
                vim.fn.shellescape(sha),
                vim.fn.shellescape(entry.value)
            )
            local lines = vim.fn.systemlist(cmd)
            if vim.tbl_isempty(lines) then
                lines = { "(no diff available)" }
            end
            vim.api.nvim_buf_set_lines(self.state.bufnr, 0, -1, false, lines)
            vim.bo[self.state.bufnr].filetype = "diff"
        end,
    })

    pickers.new(opts, {
        prompt_title = "Files in " .. sha:sub(1, 8),
        finder = finders.new_table({
            results = files,
            entry_maker = function(file)
                return {
                    value = file,
                    display = file,
                    ordinal = file,
                    path = git_root .. "/" .. file,
                }
            end,
        }),
        previewer = diff_previewer,
        sorter = conf.file_sorter(opts),
        attach_mappings = function(_, map)
            actions.select_default:replace(function(prompt_bufnr)
                local selection = action_state.get_selected_entry()
                actions.close(prompt_bufnr)
                M.open_file_at_commit(sha, selection.value)
            end)
            return true
        end,
    }):find()
end

M.open_file_at_commit = function(sha, file)
    local git_root = vim.fn.systemlist("git rev-parse --show-toplevel")[1]
    if not git_root or git_root == "" then
        vim.notify("Not in a git repository", vim.log.levels.ERROR)
        return
    end

    local fullpath = git_root .. "/" .. file
    if vim.fn.filereadable(fullpath) == 1 then
        vim.cmd("edit " .. vim.fn.fnameescape(fullpath))
    else
        vim.notify("File not in working tree (deleted or renamed); showing historical view only", vim.log.levels.INFO)
        vim.cmd("enew")
        vim.api.nvim_buf_set_name(0, fullpath)
    end

    vim.cmd("Gitsigns show " .. sha)

    vim.defer_fn(function()
        local ok, gs = pcall(require, "gitsigns")
        if not ok then
            vim.notify("Gitsigns not available", vim.log.levels.ERROR)
            return
        end
        local success, err = pcall(gs.change_base, sha .. "^", false)
        if not success then
            vim.notify("Failed to set buffer-local base: " .. tostring(err), vim.log.levels.ERROR)
            return
        end
        vim.notify(string.format("Showing %s @ %s (vs %s^). <Leader>gh to toggle.", file, sha:sub(1, 8), sha:sub(1, 8)), vim.log.levels.INFO)
    end, 150)
end

M.branch_changed_files = function(opts)
    opts = opts or {}

    local merge_base = require("mmp.pr_gitsigns").get_merge_base()
    if not merge_base then
        vim.notify("Could not determine PR or branch base (need gs/gh PR context or an origin remote)", vim.log.levels.ERROR)
        return
    end

    local git_root = vim.fn.systemlist("git rev-parse --show-toplevel")[1]
    if not git_root or git_root == "" then
        vim.notify("Not in a git repository", vim.log.levels.ERROR)
        return
    end

    -- "True PR base": parent of the first first-parent commit since merge_base.
    -- When the PR has main merged in, merge_base sits before those merges and
    -- the per-file diff would include main's lines; this base sits right before
    -- the first PR commit instead. For a clean (no-merge) PR they're equal.
    local diff_base = merge_base
    local first_pr_commit = vim.fn.system(
        string.format(
            "git -C %s log --first-parent --reverse --pretty=format:%%H %s..HEAD 2>/dev/null | head -n1",
            vim.fn.shellescape(git_root),
            vim.fn.shellescape(merge_base)
        )
    ):gsub("%s+", "")
    if first_pr_commit ~= "" then
        local parent = vim.fn.system(
            string.format(
                "git -C %s rev-parse %s^ 2>/dev/null",
                vim.fn.shellescape(git_root),
                vim.fn.shellescape(first_pr_commit)
            )
        ):gsub("%s+", "")
        if parent ~= "" then
            diff_base = parent
        end
    end

    -- --first-parent skips main commits brought in by merges; --no-merges drops
    -- the merge commits themselves. Together they give "files the PR author
    -- actually touched", excluding files only changed by merged-in main.
    local committed = vim.fn.systemlist(
        string.format(
            "git -C %s log --first-parent --no-merges --name-only --pretty=format: %s..HEAD",
            vim.fn.shellescape(git_root),
            vim.fn.shellescape(diff_base)
        )
    )
    local uncommitted = vim.fn.systemlist(
        string.format("git -C %s diff --name-only HEAD", vim.fn.shellescape(git_root))
    )
    local untracked = vim.fn.systemlist(
        string.format("git -C %s ls-files --others --exclude-standard", vim.fn.shellescape(git_root))
    )

    local seen, files = {}, {}
    for _, list in ipairs({ committed, uncommitted, untracked }) do
        for _, f in ipairs(list) do
            if f ~= "" and not seen[f] then
                seen[f] = true
                table.insert(files, f)
            end
        end
    end

    if #files == 0 then
        vim.notify("No changed files in this branch", vim.log.levels.INFO)
        return
    end

    local diff_previewer = previewers.new_buffer_previewer({
        title = "Diff vs " .. diff_base:sub(1, 8),
        define_preview = function(self, entry)
            local file = entry.value
            local diff_cmd = string.format(
                "git -C %s diff %s -- %s",
                vim.fn.shellescape(git_root),
                vim.fn.shellescape(diff_base),
                vim.fn.shellescape(file)
            )
            local lines = vim.fn.systemlist(diff_cmd)
            local ft = "diff"
            if vim.tbl_isempty(lines) then
                local fullpath = git_root .. "/" .. file
                if vim.fn.filereadable(fullpath) == 1 then
                    lines = vim.fn.readfile(fullpath)
                    ft = vim.filetype.match({ filename = file }) or ""
                else
                    lines = { "(no diff available; file may be deleted)" }
                end
            end
            vim.api.nvim_buf_set_lines(self.state.bufnr, 0, -1, false, lines)
            vim.bo[self.state.bufnr].filetype = ft
        end,
    })

    pickers.new(opts, {
        prompt_title = "Branch Changed Files (vs " .. merge_base:sub(1, 8) .. ")",
        finder = finders.new_table({
            results = files,
            entry_maker = function(file)
                return {
                    value = file,
                    display = file,
                    ordinal = file,
                    path = git_root .. "/" .. file,
                }
            end,
        }),
        previewer = diff_previewer,
        sorter = conf.file_sorter(opts),
    }):find()
end

return M
