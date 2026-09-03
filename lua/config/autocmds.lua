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

local ratio = 0.25
local skip_filetypes = { "lua", "typescript" }

local M = { enabled = true }

vim.opt.scrolloff = 0

local function reposition()
  if not M.enabled then
    return
  end
  if vim.tbl_contains(skip_filetypes, vim.bo.filetype) then
    return
  end
  if vim.bo.buftype ~= "" then
    return
  end

  local height = vim.api.nvim_win_get_height(0)
  local target = math.floor(height * ratio) + 1

  -- Scrolling must never go through `normal! <C-e>` / `<C-y>`: `:normal!` from
  -- a CursorMovedI autocmd briefly leaves insert mode, which clamps the cursor
  -- off the one-past-end-of-line column that only insert mode can hold, so `a`
  -- on the last character landed *before* it. Moving the viewport with
  -- `winrestview` touches neither the cursor nor the mode.
  --
  -- Step one buffer line at a time and re-measure, rather than computing a
  -- topline in one shot: `winline()` counts SCREEN rows while `topline` counts
  -- BUFFER lines, and with `wrap` on those are different units -- a line that
  -- folds into four rows makes `topline + delta` overshoot fourfold, which
  -- parked the cursor near the bottom of the window and thrashed the view near
  -- the end of the file. Bail out as soon as a step stops closing the gap, so
  -- a line taller than the remaining distance settles on the nearest reachable
  -- row instead of oscillating past the target forever.
  local best = math.abs(vim.fn.winline() - target)
  for _ = 1, height do
    if best == 0 then
      break
    end
    local topline = vim.fn.line("w0")
    local want = vim.fn.winline() > target and topline + 1 or topline - 1
    if want < 1 then
      break
    end
    vim.fn.winrestview({ topline = want })
    if vim.fn.line("w0") == topline then
      break -- viewport refused to move: already at the start or end of the buffer
    end
    local delta = math.abs(vim.fn.winline() - target)
    if delta >= best then
      vim.fn.winrestview({ topline = topline }) -- that step overshot; undo it
      break
    end
    best = delta
  end
end

vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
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
