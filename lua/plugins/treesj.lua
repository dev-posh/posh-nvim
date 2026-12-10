return {
  {
    "wansmer/treesj",
    init = function()
      vim.keymap.set("n", "<leader>m", require("treesj").toggle)
    end,
    opts = {
      use_default_keymaps = false,
    },
  },
}
