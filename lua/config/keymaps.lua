-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
--- Custom mappings to delete surrounding pairs (Bypasses WhichKey/Plugins)

vim.keymap.set({ "n", "x", "o" }, "'", "`", { noremap = true })
vim.keymap.set({ "n", "x", "o" }, "`", "'", { noremap = true })

-- Cycle spell language: en+es -> en -> es
vim.keymap.set("n", "<leader>uS", function()
  local langs = { "en,es", "en", "es" }
  local current = vim.bo.spelllang
  local idx = 0
  for i, l in ipairs(langs) do
    if l == current then
      idx = i
    end
  end
  local next_lang = langs[idx % #langs + 1]
  vim.opt_local.spelllang = next_lang
  vim.opt_local.spell = true
  vim.notify("Spell language: " .. next_lang)
end, { desc = "Cycle spell language" })
