-- ~/.config/nvim/init.lua  (needs Neovim >= 0.11)
-- This file only decides the load order. Everything lives in lua/config/*.lua,
-- lsp/*.lua (one file per language server) and after/ftplugin/*.lua
-- (per-filetype settings, loaded automatically).

vim.g.mapleader = " "          -- must be set before any keymaps are defined
vim.g.maplocalleader = " "

require("config.options")
require("config.colors")
require("config.statusline")
require("config.lsp")
require("config.completion")
require("config.diagnostics")
require("config.explorer")
require("config.autocmds")
require("config.keymaps")
require("config.completion")
require("config.pairs")
require("config.finder")

