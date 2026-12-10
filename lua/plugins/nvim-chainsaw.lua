return {
  "chrisgrieser/nvim-chainsaw",
  init = function()
    vim.keymap.set("n", "<leader>pl", require("chainsaw").variableLog, {
      desc = "Print variable",
    })
  end,
  opts = {},
}
