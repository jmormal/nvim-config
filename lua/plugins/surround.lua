return {
  "kylechui/nvim-surround",
  version = "*", -- Use for stability
  event = "VeryLazy",
  config = function()
    require("nvim-surround").setup({
      -- We leave this empty to use the default keymaps like 'ds('
    })
  end,
}
