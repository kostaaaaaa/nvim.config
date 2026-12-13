-- LSP: Mason installs the servers, Neovim's built-in client (vim.lsp) runs them,
-- nvim-lspconfig supplies the default per-server configs.

-- Language servers to install. mason-lspconfig also runs vim.lsp.enable() on
-- every server installed through Mason (automatic_enable, on by default).
local servers = {
  "lua_ls",
  "stylua", -- Lua formatter; runs as its own language server (`stylua --lsp`)
  "basedpyright", -- Python: types, hover, go-to-definition
  "ruff", -- Python: formatting (<leader>gf), linting, import sorting
  "texlab", -- LaTeX (completion of commands/refs/cites, diagnostics, rename...)
}

return {
  { "mason-org/mason.nvim", opts = {} },

  {
    "mason-org/mason-lspconfig.nvim",
    dependencies = { "mason-org/mason.nvim", "neovim/nvim-lspconfig" },
    opts = {
      ensure_installed = servers,
    },
  },

  {
    "neovim/nvim-lspconfig",
    dependencies = { "hrsh7th/cmp-nvim-lsp" },
    config = function()
      -- Advertise nvim-cmp's completion capabilities to every server.
      vim.lsp.config("*", {
        capabilities = require("cmp_nvim_lsp").default_capabilities(),
      })

      -- Let stylua be the only Lua formatter.
      vim.lsp.config("lua_ls", {
        settings = { Lua = { format = { enable = false } } },
      })

      -- Python runs two servers: basedpyright for types, ruff for format/lint.
      -- ruff owns import sorting (its "Organize imports" code action).
      vim.lsp.config("basedpyright", {
        settings = { basedpyright = { disableOrganizeImports = true } },
      })

      -- Buffer-local keymaps, only where a server is attached.
      -- Neovim already maps K (hover), grn (rename), gra (code action),
      -- grr (references), gri (implementation), [d / ]d (diagnostics).
      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("user-lsp-keymaps", { clear = true }),
        callback = function(ev)
          local client = vim.lsp.get_client_by_id(ev.data.client_id)
          if client and client.name == "ruff" then
            -- basedpyright's hover is the useful one; ruff's only documents lint rules.
            client.server_capabilities.hoverProvider = false
          end

          local function map(lhs, rhs, desc)
            vim.keymap.set("n", lhs, rhs, { buffer = ev.buf, desc = desc })
          end
          map("<leader>gd", vim.lsp.buf.definition, "LSP: go to definition")
          map("<leader>gr", vim.lsp.buf.references, "LSP: references")
          map("<leader>ca", vim.lsp.buf.code_action, "LSP: code action")
          map("<leader>gf", vim.lsp.buf.format, "LSP: format buffer")
        end,
      })
    end,
  },
}
