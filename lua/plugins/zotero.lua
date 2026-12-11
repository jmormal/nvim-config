return {
  {
    "jmbuhr/telescope-zotero.nvim",
    dependencies = {
      "kkharji/sqlite.lua",
      "nvim-telescope/telescope.nvim",
    },
    config = function()
      local zbib = require("zotero.bib")
      local bibutils = require("bibutils")

      -- `insert_key_formatter` is called before the plugin inspects or appends
      -- to the .bib, so deleting the stale entry here turns its append into an
      -- upsert: the fresh copy from Zotero replaces whatever was there.
      local function upsert(locate, fmt)
        return function(citekey)
          local ok, path = pcall(locate)
          if ok and path and path ~= "" then
            pcall(bibutils.remove_entry, vim.fn.expand(path), citekey)
          end
          vim.schedule(function()
            vim.cmd("checktime")
          end)
          return fmt(citekey)
        end
      end

      -- The plugin looks this up on the module at call time, so replacing it
      -- here makes every append write biblatex instead of Zotero's own names.
      zbib.entry_to_bib_entry = bibutils.from_zotero

      local cite = function(citekey)
        return "\\cite{" .. citekey .. "}"
      end

      require("zotero").setup({
        ft = {
          tex = {
            insert_key_formatter = upsert(zbib.locate_tex_bib, cite),
            locate_bib = zbib.locate_tex_bib,
          },
          plaintex = {
            insert_key_formatter = upsert(zbib.locate_tex_bib, cite),
            locate_bib = zbib.locate_tex_bib,
          },
        },
      })

      require("telescope").load_extension("zotero")

      -- Safety net: collapse duplicates that already accumulated, or that slip
      -- in if the plugin ever changes its call order. Destructive to comments
      -- between entries -- see lua/bibutils.lua.
      vim.api.nvim_create_user_command("BibTidy", function(a)
        local path = a.args ~= "" and a.args or zbib.locate_tex_bib()
        if not path or path == "" then
          return vim.notify("BibTidy: no .bib found", vim.log.levels.WARN)
        end
        path = vim.fn.expand(path)
        if vim.fn.filereadable(path) == 0 then
          return vim.notify("BibTidy: cannot read " .. path, vim.log.levels.WARN)
        end
        local n = bibutils.dedupe(path)
        vim.notify(("BibTidy: %d duplicate(s) removed from %s"):format(n, vim.fn.fnamemodify(path, ":t")))
        vim.cmd("checktime")
      end, { nargs = "?", complete = "file" })
    end,
  },
}
