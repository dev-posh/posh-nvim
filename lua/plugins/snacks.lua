local frecency = require("snacks.picker.core.frecency")
return {
  "folke/snacks.nvim",
  --@type snacks.Config
  opts = {
    picker = {
      on_show = function(picker)
        local start_in_insert = {
          files = true,
          grep = true,
          grep_buffers = true,
          grep_word = true,
          git_grep = true,
          autocmds = true,
          keymaps = true,
          treesitter = true,
        }
        if not start_in_insert[picker.opts.source] then
          vim.cmd.stopinsert()
        end
      end,
      matcher = {
        frecency = true,
      },
      layout = { preset = "sidebar" },
      sources = {
        buffers = {
          win = {
            input = {
              keys = {
                ["dd"] = { "bufdelete", mode = "n" },
              },
            },
          },
        },
      },
    },
  },
}
