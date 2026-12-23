return {
  "stevearc/oil.nvim",
  opts = {
    default_file_explorer = true,
    -- Remapped <C-s> to be my classic save instead of opening file
    -- in vertical split
    keymaps = {
      ["<C-s>"] = {
        callback = function()
          vim.cmd.stopinsert()
          require("oil").save()
        end,
        mode = { "n", "i", "x" },
        desc = "Save oil changes",
      },
    },
  },
  dependencies = { "nvim-tree/nvim-web-devicons" },
  keys = {
    {
      "-",
      "<CMD>Oil<CR>",
      mode = { "n", "x" },
      desc = "Open parent directory",
    },
  },
}
