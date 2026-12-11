require("config.remote_clipboard").setup()
-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here
vim.opt.relativenumber = true
-- set the local leader to Backslash
vim.g.maplocalleader = "º"
-- Prettier (formatting.prettier extra) only in projects that have a prettier config
-- (Graphmo's .prettierrc); elsewhere the LSP formats as before.
vim.g.lazyvim_prettier_needs_config = true
