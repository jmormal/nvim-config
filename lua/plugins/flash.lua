-- lua/plugins/flash.lua
return {
  "folke/flash.nvim",
  opts = {
    modes = {
      char = { enabled = true },
      -- free up `s` in operator-pending so ds/cs work for surround
      search = { enabled = true },
    },
  },
  keys = {
    {
      "s",
      mode = { "n", "x" },
      function()
        require("flash").jump()
      end,
      desc = "Flash",
    },
    {
      "S",
      mode = { "n", "x" },
      function()
        require("flash").treesitter()
      end,
      desc = "Flash Treesitter",
    },
    {
      "r",
      mode = "o",
      function()
        require("flash").remote()
      end,
      desc = "Remote Flash",
    },
    -- remove `s` from operator-pending ("o") mode entirely
    { "s", mode = "o", false },
  },
}
