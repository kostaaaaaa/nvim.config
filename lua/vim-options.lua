-- Leader must be set before lazy.nvim loads plugins (init.lua requires this file first).
vim.g.mapleader = "\\"

-- Indentation: 2 spaces
vim.opt.expandtab = true
vim.opt.tabstop = 2
vim.opt.softtabstop = 2
vim.opt.shiftwidth = 2

-- Hybrid line numbers: absolute on the cursor line, relative elsewhere.
vim.opt.number = true
vim.opt.relativenumber = true
