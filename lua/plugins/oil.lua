return {
  "stevearc/oil.nvim",
  opts = {
    default_file_explorer = true,
    skip_confirm_for_simple_edits = true,
    delete_to_trash = true,
    float = {
      max_width = 0.6,
      max_height = 0.7,
      border = "rounded",
    },
    keymaps = {
      ["q"] = "actions.close",
      -- Remapped <C-s> to be my classic save instead of opening file
      -- in vertical split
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
      function()
        require("oil").toggle_float()
      end,
      mode = { "n", "x" },
      desc = "Oil (float)",
    },
  },
}
