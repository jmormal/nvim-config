return {
  {
    "eero-lehtinen/oklch-color-picker.nvim",
    event = "VeryLazy",
    version = "*",
    keys = {
      {
        "<leader>cp",
        function()
          require("oklch-color-picker").pick_under_cursor()
        end,
        desc = "Color pick under cursor",
      },
    },
    ---@type oklch.Opts
    opts = {
      patterns = {
        numbers_in_square_brackets = {
          priority = -10,
          format = "raw_rgb",
          "%[()[%d.,%s]+()%]",
        },
      },
    },
  },
}
