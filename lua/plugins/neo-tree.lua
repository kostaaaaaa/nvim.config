return {
  "nvim-neo-tree/neo-tree.nvim",
  branch = "v3.x",
  dependencies = {
    "nvim-lua/plenary.nvim",
    "nvim-tree/nvim-web-devicons",
    "MunifTanjim/nui.nvim",
  },
  config = function()
    require("neo-tree").setup({
      filesystem = {
        follow_current_file = { enabled = true }, -- track the current buffer
        use_libuv_file_watcher = true, -- auto-refresh when files change on disk
        hijack_netrw_behavior = "open_current", -- `nvim <dir>` opens neo-tree in place
      },
    })
    vim.keymap.set("n", "<C-n>", "<cmd>Neotree toggle filesystem reveal right<cr>",
      { silent = true, desc = "Neo-tree: toggle" })
  end,
}
