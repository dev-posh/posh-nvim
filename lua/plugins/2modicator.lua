return {
  {
    "mawkler/modicator.nvim",
    init = function()
      vim.o.cursorline = true
      vim.o.number = true
      vim.o.termguicolors = true

      -- same colors as your lualine theme
      local c = require("config.palette")
      local colors = {
        n = c.teal,
        i = c.mint,
        v = c.purple,
        V = c.purple,
        ["\22"] = c.purple, -- visual block
        s = c.purple,
        S = c.purple,
        R = c.red,
        c = c.orange,
        t = c.white,
      }

      vim.api.nvim_create_autocmd({ "VimEnter", "ColorScheme", "ModeChanged" }, {
        callback = function()
          local mode = vim.fn.mode():sub(1, 1)
          vim.api.nvim_set_hl(0, "WinSeparator", { fg = colors[mode] or colors.n })
        end,
      })
    end,
    opts = {},
  },
}
