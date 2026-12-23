return {
  "akinsho/bufferline.nvim",
  opts = {
    options = { auto_toggle_bufferline = false },
  },
  keys = {
    { "<S-h>", "<cmd>bprevious<cr>", desc = "Prev Buffer" },
    { "<S-l>", "<cmd>bnext<cr>", desc = "Next Buffer" },
  },
}
