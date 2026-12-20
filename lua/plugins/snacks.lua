-- snacks.nvim is already installed as a difftastic dependency; this turns on a
-- few of its modules. Its picker/explorer/dashboard stay off: telescope,
-- neo-tree and alpha cover those.
return {
  "folke/snacks.nvim",
  lazy = false,
  priority = 1000, -- bigfile must be set up before any file is read
  opts = {
    -- quantikz circuits are previewed by quantikz-preview.nvim (lua/plugins/quantikz-preview.lua)
    image = { enabled = true, doc = { inline = false, float = true } },
    bigfile = { enabled = true }, -- disable heavy features (LSP, treesitter...) on huge files
    indent = { enabled = true }, -- indent guides + highlight of the current scope
    words = { enabled = true }, -- highlight LSP references of the word under the cursor
  },
  keys = {
    { "]r", function() Snacks.words.jump(vim.v.count1) end, desc = "Snacks: next reference" },
    { "[r", function() Snacks.words.jump(-vim.v.count1) end, desc = "Snacks: previous reference" },
  },
}
