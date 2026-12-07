-- lua/plugins/odin.lua
return {
  -- enable the Odin language server
  {
    "neovim/nvim-lspconfig",
    opts = { servers = { ols = {} } },
  },
  -- have Mason download it automatically
  {
    "mason-org/mason.nvim",
    opts = { ensure_installed = { "ols" } },
  },
  -- format Odin files with odinfmt
  {
    "stevearc/conform.nvim",
    opts = {
      formatters = {
        odinfmt = { command = "odinfmt", args = { "-stdin" }, stdin = true },
      },
      formatters_by_ft = { odin = { "odinfmt" } },
    },
  },
  -- syntax highlighting parser
  {
    "nvim-treesitter/nvim-treesitter",
    opts = { ensure_installed = { "odin" } },
  },
}
