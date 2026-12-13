-- Headless smoke test. With this repo as the nvim config, from the repo root:
--   nvim --headless -c "luafile tests/smoke.lua"
-- Exits non-zero and lists the problems if anything is wrong.

local failures = {}
local function check(ok, msg)
  if not ok then failures[#failures + 1] = msg end
end

-- Every plugin is installed and loads, including the lazy-loaded ones.
local plugins = require("lazy.core.config").plugins
for name, p in pairs(plugins) do
  check(p._.installed, "not installed: " .. name)
end
require("lazy").load({ plugins = vim.tbl_keys(plugins) })

check(vim.g.colors_name == "sora", "colorscheme is not sora")

local caps = vim.lsp.config.lua_ls.capabilities
check(caps and caps.textDocument.completion.completionItem.snippetSupport,
  "lsp: cmp capabilities not applied to lua_ls")

check(require("nvim-treesitter").install({ "python" }):wait(300000),
  "treesitter: failed to install the python parser")

local dir = vim.fn.tempname()
vim.fn.mkdir(dir, "p")
local function open(name, lines)
  vim.fn.writefile(lines, dir .. "/" .. name)
  vim.cmd.edit(dir .. "/" .. name)
  return vim.api.nvim_get_current_buf()
end

-- Headless nvim never redraws, so run the highlight queries by hand.
local function highlights_ok(buf)
  if not vim.treesitter.highlighter.active[buf] then return false, "highlighter not active" end
  return pcall(function()
    local parser = vim.treesitter.get_parser(buf)
    parser:parse(true)
    parser:for_each_tree(function(tree, ltree)
      local query = vim.treesitter.query.get(ltree:lang(), "highlights")
      if query then
        for _ in query:iter_captures(tree:root(), buf) do end
      end
    end)
  end)
end

local ok, err = highlights_ok(open("a.py", { "def f(x):", "    return x + 1" }))
check(ok, "treesitter python: " .. tostring(err))

ok, err = highlights_ok(open("a.md", {
  "# Title", "", "Inline $x^2$ math.", "", "```lua", "local x = 1", "```",
}))
check(ok, "treesitter markdown: " .. tostring(err))

local tex = open("a.tex", { "\\documentclass{article}", "\\begin{document}", "Hi", "\\end{document}" })
check(vim.b[tex].vimtex ~= nil, "vimtex did not attach to .tex")
check(not vim.treesitter.highlighter.active[tex], "treesitter should be off for .tex")
check(vim.fn.maparg("<localleader>lt", "n"):find("VimtexTocToggle") ~= nil,
  "vimtex: <localleader>lt is not mapped to VimtexTocToggle")

-- Let scheduled callbacks run (lazy.nvim reports plugin errors this way), then
-- fail if any error was reported since startup.
vim.wait(1000)
check(vim.v.errmsg == "", "an error was reported (see :messages above)")

if #failures > 0 then
  io.stdout:write(vim.api.nvim_exec2("messages", { output = true }).output .. "\n")
  io.stdout:write("\nFAIL\n  " .. table.concat(failures, "\n  ") .. "\n")
  vim.cmd("cquit 1")
end
io.stdout:write("\nOK\n")
vim.cmd("qall!")
