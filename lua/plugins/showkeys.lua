return {
  "nvzone/showkeys",
  event = "VeryLazy",
  cmd = "ShowkeysToggle",
  opts = {
    maxkeys = 7,
    position = "bottom-right",
    excluded_modes = { "r" },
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
