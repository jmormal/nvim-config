-- ============================================================================
-- Custom LaTeX Smart Toggles (Bold/Italic)
-- ============================================================================
-- ============================================================================
-- Custom LaTeX Smart Toggles (Bold/Italic)
-- ============================================================================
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
    vim.keymap.set("n", "<localleader>v", "<Cmd>VimtexView<CR>", { buffer = buf, desc = "Forward search to PDF" })
  end,
})
