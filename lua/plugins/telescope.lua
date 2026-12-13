return {
  "nvim-telescope/telescope.nvim",
  -- Latest release. The old pin (0.1.6, 2024) predates Neovim 0.12 and calls
  -- nvim-treesitter APIs that no longer exist, which breaks file previews.
  version = "*",
  dependencies = {
    "nvim-lua/plenary.nvim",
    "nvim-telescope/telescope-ui-select.nvim",
  },
  config = function()
    local telescope = require("telescope")
    telescope.setup({
      extensions = {
        ["ui-select"] = { require("telescope.themes").get_dropdown({}) },
      },
    })
    telescope.load_extension("ui-select")

    local builtin = require("telescope.builtin")
    vim.keymap.set("n", "<C-p>", builtin.find_files, { desc = "Telescope: find files" })
    vim.keymap.set("n", "<leader>fg", builtin.live_grep, { desc = "Telescope: live grep (needs ripgrep)" })
  end,
}
