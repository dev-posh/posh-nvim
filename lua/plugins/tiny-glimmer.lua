return {
  "rachartier/tiny-glimmer.nvim",
  event = "VeryLazy",
  priority = 10,
  config = function()
    require("tiny-glimmer").setup({
      overwrite = {
        yank = {
          default_animation = {
            name = "fade",
            settings = {
              from_color = "GlimmerHighlight",
              to_color = "Normal",
            },
          },
        },
        paste = {
          default_animation = {
            name = "fade",
            settings = {
              from_color = "GlimmerHighlight",
              to_color = "Normal",
            },
          },
        },
        undo = {
          enabled = true,
          default_animation = {
            name = "fade",
            settings = {
              from_color = "DiagnosticError",
              max_duration = 500,
              min_duration = 500,
            },
          },
        },
        redo = {
          enabled = true,
          default_animation = {
            name = "fade",
            settings = {
              from_color = "DiagnosticOk",
              max_duration = 500,
              min_duration = 500,
            },
          },
        },
      },
    })
  end,
}
