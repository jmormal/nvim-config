-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")
--
--
vim.api.nvim_create_autocmd("FileType", {
  pattern = "tex",
  desc = "LaTeX toggle bold/italic mappings",
  callback = function(event)
    local buf = event.buf

    local function toggle_format(cmd_name)
      return function()
        -- 1. Check if VimTeX is loaded
        if vim.fn.exists("*vimtex#cmd#get_current") == 0 then
          vim.notify("VimTeX is not fully loaded yet!", vim.log.levels.WARN)
          return
        end

        -- 2. Ask VimTeX: "Am I inside a command right now?"
        local current_cmd = vim.fn["vimtex#cmd#get_current"]()

        if type(current_cmd) == "table" and current_cmd.name ~= vim.NIL and current_cmd.name ~= "" then
          -- We are inside a command, delete it
          local keys = vim.api.nvim_replace_termcodes("dsc", true, false, true)
          vim.api.nvim_feedkeys(keys, "m", false)
        else
          -- We are not in a command, wrap the current word
          local word = vim.fn.expand("<cword>")
          if word == "" then
            return
          end -- Do nothing on blank space

          vim.cmd('normal! "_diw')
          local formatted = "\\" .. cmd_name .. "{" .. word .. "}"
          vim.api.nvim_put({ formatted }, "c", true, true)
        end
      end
    end

    -- NORMAL MODE: Using <localleader> (which you set to \)
    vim.keymap.set("n", "<localleader>b", toggle_format("textbf"), { buffer = buf, desc = "Toggle Bold (LaTeX)" })
    vim.keymap.set("n", "<localleader>i", toggle_format("textit"), { buffer = buf, desc = "Toggle Italic (LaTeX)" })

    -- VISUAL MODE: Wrap selection using <localleader>
    vim.keymap.set("v", "<localleader>b", 'c\\textbf{<C-R>"}<Esc>', { buffer = buf, desc = "Make selection bold" })
    vim.keymap.set("v", "<localleader>i", 'c\\textit{<C-R>"}<Esc>', { buffer = buf, desc = "Make selection italic" })

    -- <localleader>s* = citations, sitting beside VimTeX's <localleader>l* namespace
    vim.keymap.set("n", "<localleader>sz", "<cmd>Telescope zotero<cr>", { buffer = buf, desc = "Cite from Zotero" })
    vim.keymap.set("n", "<localleader>sb", "<cmd>Telescope bibtex<cr>", { buffer = buf, desc = "Cite from .bib" })

    vim.keymap.set("n", "<localleader>w", "<cmd>VimtexCountWords<cr>", { buffer = buf, desc = "Word count" })

    -- LazyVim's wrap_spell autocmd covers plaintex/markdown but not `tex`.
    vim.opt_local.spell = true
    vim.opt_local.spelllang = { "en" }

    -- latexindent takes ~5s on the larger model files, so a 5s block on every
    -- save is not worth it. Format on demand with <leader>cf instead.
    vim.b[buf].autoformat = false
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  pattern = "markdown",
  desc = "Spell check markdown in English and Spanish",
  callback = function()
    vim.opt_local.spelllang = { "en", "es" }
  end,
})

local ratio = 0.25
local skip_filetypes = { "lua", "typescript" }

local M = { enabled = true }

vim.opt.scrolloff = 0

local function reposition()
  if not M.enabled or vim.bo.buftype ~= "" or vim.tbl_contains(skip_filetypes, vim.bo.filetype) then
    return
  end
  -- WinResized also fires in insert mode (e.g. when blink's completion menu
  -- resizes), and running `normal! <C-e>` there knocks the cursor back one
  -- column, so the next typed char lands to the right of it.
  if vim.api.nvim_get_mode().mode:match("^[iRct]") then
    return
  end
  -- A "zz at 25%": scroll by however many screen rows the cursor is away from
  -- the target row. 'smoothscroll' makes <C-e>/<C-y> move one screen row even
  -- inside a wrapped line, so this anchors the row the cursor is on -- not the
  -- start of its line, which pushed the cursor off screen in long paragraphs.
  vim.wo.smoothscroll = true
  local target = math.floor(vim.api.nvim_win_get_height(0) * ratio) + 1
  local delta = vim.fn.winline() - target
  -- Nvim always draws a line taller than the window from the top, so nothing
  -- above it can be scrolled into view; a <C-y> past its first row instead
  -- kicks the cursor onto the previous line. Only scroll back the rows of
  -- this line that are hidden above the window.
  local lnum = vim.fn.line(".")
  local height = vim.api.nvim_win_get_height(0)
  if delta < 0 and vim.api.nvim_win_text_height(0, { start_row = lnum - 1, end_row = lnum - 1 }).all >= height then
    local width = vim.api.nvim_win_get_width(0) - vim.fn.getwininfo(vim.api.nvim_get_current_win())[1].textoff
    local hidden = vim.fn.line("w0") == lnum and math.floor(vim.fn.winsaveview().skipcol / width) or 0
    delta = math.max(delta, -hidden)
  end
  if delta ~= 0 then
    pcall(vim.cmd, "normal! " .. math.abs(delta) .. vim.keycode(delta > 0 and "<C-e>" or "<C-y>"))
  end
end

-- Normal/visual mode only: scrolling while typing is what made `a` and the
-- end of wrapped lines jump. The view catches up when you leave insert mode.
vim.api.nvim_create_autocmd({ "CursorMoved", "InsertLeave", "BufWinEnter", "WinResized" }, {
  group = vim.api.nvim_create_augroup("stay_at_ratio", { clear = true }),
  callback = reposition,
})

vim.api.nvim_create_user_command("StayAtRatioToggle", function()
  M.enabled = not M.enabled
  vim.opt.scrolloff = M.enabled and 0 or 8 -- your normal scrolloff here
  vim.notify("stay-at-ratio: " .. (M.enabled and "on" or "off"))
end, {})

vim.keymap.set({ "n", "v" }, "<leader>ut", "<cmd>StayAtRatioToggle<cr>", { desc = "Toggle cursor ratio scrolling" })

vim.keymap.set("n", "<leader>sz", "<cmd>Telescope zotero<cr>", { desc = "Buscar en Zotero" })
