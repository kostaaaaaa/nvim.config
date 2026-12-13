-- Not the active colorscheme (sora is). Kept around and loaded on demand:
-- lazy.nvim loads it automatically when you run `:colorscheme nord`.
-- (lualine's "nord" theme is built into lualine and doesn't need this plugin.)
return {
  "shaunsingh/nord.nvim",
  lazy = true,
  init = function()
    vim.g.nord_disable_background = false
  end,
}
