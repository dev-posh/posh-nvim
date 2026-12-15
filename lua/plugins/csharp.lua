return {
  -- enable the language server
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        roslyn_ls = {
          settings = {
            ["csharp|background_analysis"] = {
              dotnet_analyzer_diagnostics_scope = "openFiles",
              dotnet_compiler_diagnostics_scope = "openFiles",
            },
            ["csharp|inlay_hints"] = {
              csharp_enable_inlay_hints_for_implicit_variable_types = false,
              csharp_enable_inlay_hints_for_lambda_parameter_types = false,
              csharp_enable_inlay_hints_for_implicit_object_creation = false,
            },
          },
        },
      },
    },
  },
  -- have Mason download the tools automatically
  {
    "mason-org/mason.nvim",
    opts = { ensure_installed = { "roslyn-language-server", "csharpier", "netcoredbg" } },
  },
  -- format C# files with csharpier
  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = { cs = { "csharpier" } },
      defaut_format_opts = {
        timeout_ms = 5000,
        lsp_format = "fallback",
      },
    },
  },
  -- have nvim-treesitter download its config automatically
  {
    "nvim-treesitter/nvim-treesitter",
    opts = { ensure_installed = { "c_sharp" } },
  },
}
