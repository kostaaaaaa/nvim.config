-- Git changes in the sign column, plus hunk actions. Full diffs: difftastic.
return {
  "lewis6991/gitsigns.nvim",
  event = { "BufReadPre", "BufNewFile" },
  opts = {
    on_attach = function(buf)
      local gs = require("gitsigns")
      local function map(mode, lhs, rhs, desc)
        vim.keymap.set(mode, lhs, rhs, { buffer = buf, desc = "Git: " .. desc })
      end

      -- ]c / [c jump between hunks; in a diff window they keep their built-in meaning.
      map("n", "]c", function()
        if vim.wo.diff then return vim.cmd.normal({ "]c", bang = true }) end
        gs.nav_hunk("next")
      end, "next hunk")
      map("n", "[c", function()
        if vim.wo.diff then return vim.cmd.normal({ "[c", bang = true }) end
        gs.nav_hunk("prev")
      end, "previous hunk")

      map("n", "<leader>hp", gs.preview_hunk_inline, "preview hunk")
      map("n", "<leader>hs", gs.stage_hunk, "stage/unstage hunk")
      map("n", "<leader>hr", gs.reset_hunk, "reset hunk")
      map("v", "<leader>hs", function() gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") }) end, "stage selection")
      map("v", "<leader>hr", function() gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") }) end, "reset selection")
      map("n", "<leader>hb", function() gs.blame_line({ full = true }) end, "blame line")
      map("n", "<leader>tb", gs.toggle_current_line_blame, "toggle inline blame")
      map({ "o", "x" }, "ih", gs.select_hunk, "select hunk") -- e.g. `dih`, `yih`
    end,
  },
}
