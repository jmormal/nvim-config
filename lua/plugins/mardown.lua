return {
  -- lazy.nvim
  {
    "MeanderingProgrammer/render-markdown.nvim",
    dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" },
    ft = { "markdown" },
    opts = { log_level = "debug" },
  },
  {
    -- Renders the LaTeX formula under the cursor as ASCII art in a floating window.
    -- Self-contained (no image.nvim/graphics-protocol dependency).
    "jbyuki/nabla.nvim",
    keys = {
      {
        "<localleader>p",
        function()
          require("nabla").popup()
        end,
        ft = { "markdown", "tex" },
        desc = "Preview LaTeX formula",
      },
    },
  },
}
