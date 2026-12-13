return {
  "lervag/vimtex",
  lazy = false, -- VimTeX must not be lazy-loaded (it sets itself up per filetype)
  init = function()
    -- VimTeX reads these when a .tex file opens, so set them before loading.
    vim.g.vimtex_view_method = "general"
    vim.g.vimtex_view_general_viewer = "kpdf"
    vim.g.vimtex_view_general_options = "--synctex-forward @line:@col:@tex @pdf"
    vim.g.vimtex_compiler_method = "latexmk"
  end,
  config = function()
    -- VimTeX already maps these in TeX buffers (<localleader> is "\" by default):
    --   \ll compile   \lv view   \lc clean   \lt open table of contents
    -- Override \lt so it toggles the table of contents instead of only opening it.
    vim.api.nvim_create_autocmd("FileType", {
      group = vim.api.nvim_create_augroup("user-vimtex", { clear = true }),
      pattern = "tex",
      callback = function(ev)
        vim.keymap.set("n", "<localleader>lt", "<cmd>VimtexTocToggle<cr>",
          { buffer = ev.buf, silent = true, desc = "VimTeX: toggle TOC" })
      end,
    })
  end,
}
