-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
--- Custom mappings to delete surrounding pairs (Bypasses WhichKey/Plugins)

vim.keymap.set({ "n", "x", "o" }, "'", "`", { noremap = true })
vim.keymap.set({ "n", "x", "o" }, "`", "'", { noremap = true })
