return {
  -- enable the language server
  {
    "neovim/nvim-lspconfig",
    opts = { servers = { roslyn_ls = {} } },
  },
  -- have Mason download the tools automatically
  {
    "mason-org/mason.nvim",
    opts = { ensure_installed = { "roslyn-language-server", "csharpier", "netcoredbg" } },
  },
  -- format C# files with csharpier
  {
    "stevearc/conform.nvim",
    opts = { formatters_by_ft = { cs = { "csharpier" } } },
  },
  -- have nvim-treesitter download its config automatically
  {
    "nvim-treesitter/nvim-treesitter",
    opts = { ensure_installed = { "c_sharp" } },
  },
}
