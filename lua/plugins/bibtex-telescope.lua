return {
  {
    "nvim-telescope/telescope-bibtex.nvim",
    dependencies = { "nvim-telescope/telescope.nvim" },
    config = function()
      require("telescope").setup({
        extensions = {
          bibtex = {
            -- Resolve the .bib from \bibliography{} / \addbibresource{} in the
            -- current buffer. Without this the picker only scans the cwd, so it
            -- comes up empty whenever nvim was started outside the project root.
            context = true,
            context_fallback = true,
            depth = 2,
          },
        },
      })
      require("telescope").load_extension("bibtex")
    end,
  },
}
