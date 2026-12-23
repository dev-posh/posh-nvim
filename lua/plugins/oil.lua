return {
  "stevearc/oil.nvim",
  opts = {},
  dependencies = { "nvim-tree/nvim-web-devicons" },
  keys = {
    {
      "-",
      "<CMD>Oil<CR>",
      mode = { "n", "x" },
      desc = "Open parent directory",
    },
  },
  config = function()
    require("oil").setup({
      default_file_explorer = true,
    })
  end,
}
