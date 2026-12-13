-- nvim-treesitter `main` branch.
--
-- The old `master` branch is frozen and incompatible with Neovim 0.12 (its
-- query directives crash on every markdown code block). `main` is a rewrite:
-- it only installs parsers/queries; highlighting itself is Neovim's built-in
-- `vim.treesitter.start()`, which we turn on per buffer below.
--
-- Requires: tree-sitter CLI >= 0.26.1 (Arch: `pacman -S tree-sitter-cli`,
-- not the npm package), a C compiler, tar and curl.
return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  lazy = false, -- this plugin does not support lazy-loading
  build = ":TSUpdate",
  config = function()
    local ts = require("nvim-treesitter")

    -- Parsers to keep installed (a no-op when already present). Neovim itself
    -- ships c, lua, markdown, markdown_inline, query, vim and vimdoc.
    -- Anything else is installed automatically the first time you open it.
    ts.install({
      "bash", "bibtex", "cmake", "cpp", "fish", "gitignore", "git_rebase",
      "html", "javascript", "json", "julia", "matlab", "python", "rust",
      "toml", "yaml",
      "latex", -- only for $math$ inside markdown; .tex buffers use VimTeX (below)
    })

    -- Filetypes where treesitter highlighting should stay off.
    local skip = {
      tex = true, -- VimTeX's own syntax is better, and its features rely on it
    }

    local function attach(buf, lang)
      if not vim.api.nvim_buf_is_valid(buf) then return end
      if not vim.treesitter.language.add(lang) then return end -- install failed
      -- Without a highlights query, start() would just blank out the regex syntax.
      if not vim.treesitter.query.get(lang, "highlights") then return end
      vim.treesitter.start(buf, lang)
      if vim.treesitter.query.get(lang, "indents") then
        vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
      end
    end

    local available -- list of installable parsers, computed on first need

    vim.api.nvim_create_autocmd("FileType", {
      group = vim.api.nvim_create_augroup("user-treesitter", { clear = true }),
      callback = function(args)
        if skip[args.match] then return end
        local lang = vim.treesitter.language.get_lang(args.match)
        if not lang then return end

        if vim.treesitter.language.add(lang) then
          attach(args.buf, lang)
          return
        end

        -- Same as the old `auto_install = true`: fetch missing parsers on demand.
        available = available or ts.get_available()
        if vim.list_contains(available, lang) then
          ts.install(lang):await(vim.schedule_wrap(function()
            attach(args.buf, lang)
          end))
        end
      end,
    })
  end,
}
