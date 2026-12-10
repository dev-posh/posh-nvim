return {
  -- Treesitter parsers
  {
    "nvim-treesitter/nvim-treesitter",
    opts = function(_, opts)
      opts.ensure_installed = opts.ensure_installed or {}
      vim.list_extend(opts.ensure_installed, {
        "gdscript",
        "godot_resource", -- .tscn / .tres
        "gdshader",
      })
    end,
  },
  -- GDScript LSP (served by the running Godot editor)
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        gdscript = {
          mason = false, -- not a Mason package
        },
      },
    },
  },
  -- Have Mason download gdtoolkit automatically
  {
    "mason-org/mason.nvim",
    opts = { ensure_installed = { "gdtoolkit" } },
  },
  -- Format gdscript files with gdtoolkit
  {
    "stevearc/conform.nvim",
    opts = { formatters_by_ft = { gdscript = { "gdformat" } } },
  },
}
