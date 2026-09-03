return {
  {
    "nvim-neo-tree/neo-tree.nvim",
    opts = {
      window = {
        mappings = {
          -- Open the file under the cursor with the system handler (xdg-open):
          -- PDFs in sioyek, images in imv, etc. The global gx would only see
          -- the icon/text under the cursor, not the real path. Files whose
          -- system handler is nvim itself (text/plain -> nvim.desktop, a
          -- terminal app xdg-open can't meaningfully spawn from here) are
          -- opened in this nvim instance instead.
          ["O"] = { "system_open", desc = "Open with system app" },
          ["gx"] = { "system_open", desc = "Open with system app" },
        },
      },
      commands = {
        system_open = function(state)
          local node = state.tree:get_node()
          if node.type == "directory" then
            require("neo-tree.sources.filesystem.commands").toggle_node(state)
            return
          end
          local path = node.path or node:get_id()
          local mime = vim.trim(vim.fn.system({ "xdg-mime", "query", "filetype", path }))
          local handler = vim.trim(vim.fn.system({ "xdg-mime", "query", "default", mime }))
          if handler == "" or handler:find("nvim") or mime:find("^text/") then
            require("neo-tree.sources.filesystem.commands").open(state)
          else
            vim.ui.open(path)
          end
        end,
      },
      filesystem = {
        filtered_items = {
          visible = false, -- Make sure this is false so they stay hidden
          hide_dotfiles = false,
          hide_gitignored = true, -- This hides everything in your .gitignore!

          -- If you want to be EXTRA specific (even if not in gitignore):
          hide_by_pattern = {
            "*.aux",
            "*.bbl",
            "*.bcf",
            "*.blg",
            "*.fls",
            "*.fdb_latexmk",
            "*.log",
            "*.out",
            "*.run.xml",
            "*.synctex.gz",
            "*.toc",
            "*.lof",
            "*.lot",
          },
        },
      },
    },
  },
}
