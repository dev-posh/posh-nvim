return {
  {
    "mawkler/modicator.nvim",
    init = function()
      vim.o.cursorline = true
      vim.o.number = true
      vim.o.termguicolors = true

      -- same colors as your lualine theme
      local colors = {
        n = "#126367",
        i = "#8cde94",
        v = "#ae81ff",
        V = "#ae81ff",
        ["\22"] = "#ae81ff", -- visual block
        s = "#ae81ff",
        S = "#ae81ff",
        R = "#f92672",
        c = "#ffaa00",
        t = "#ffffff",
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
