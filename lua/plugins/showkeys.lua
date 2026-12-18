return {
  "nvzone/showkeys",
  event = "VeryLazy",
  cmd = "ShowkeysToggle",
  opts = {
    maxkeys = 7,
    position = "bottom-right",
  },
  keys = {
    {
      "<leader>uk",
      function()
        vim.cmd(":ShowkeysToggle")
      end,
      desc = "Toggle Showkeys",
    },
  },
}
