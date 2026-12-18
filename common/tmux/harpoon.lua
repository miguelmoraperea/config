pcall(vim.cmd.colorscheme, "nightfox")

vim.wo.number = true
vim.wo.conceallevel = 2
vim.wo.concealcursor = "nvic"
vim.fn.matchadd("Conceal", [[^@\d\+ ]], 10, -1, { conceal = " " })

local function close()
  vim.cmd("silent write | qall")
end

local function jump(line)
  local id = vim.fn.getline(line):match("^@%d+")
  if not id then
    return
  end
  local file = assert(io.open(os.getenv("HARPOON_CHOICE"), "w"))
  file:write(id)
  file:close()
  close()
end

local opts = { buffer = true, nowait = true }
vim.keymap.set("n", "<CR>", function() jump(".") end, opts)
for slot = 1, 9 do
  vim.keymap.set("n", tostring(slot), function() jump(slot) end, opts)
end
vim.keymap.set("n", "q", close, opts)
vim.keymap.set("n", "<Esc>", close, opts)
