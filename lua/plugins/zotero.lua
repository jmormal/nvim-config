return {
  {
    "nvim-telescope/telescope.nvim",
    dependencies = {
      "kkharji/sqlite.lua",
      "jmbuhr/telescope-zotero.nvim",
    },
    config = function()
      require("telescope").load_extension("zotero")
    end,
  },
}
