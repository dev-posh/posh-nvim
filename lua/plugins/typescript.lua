return {
  -- Enable JavaScript and TypeScript language servers
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        vtsls = {
          settings = {
            typescript = {
              inlayHints = {
                -- parameterNames = { enabled = "none" },
                -- parameterTypes = { enabled = false },
                -- variableTypes = { enabled = false },
                -- propertyDeclarationTypes = { enabled = false },
                -- functionLikeReturnTypes = { enabled = false },
                -- enumMemberValues = { enabled = false },
              },
            },
            javascript = {
              inlayHints = {
                -- parameterNames = { enabled = "none" },
                -- parameterTypes = { enabled = false },
                -- variableTypes = { enabled = false },
                -- propertyDeclarationTypes = { enabled = false },
                -- functionLikeReturnTypes = { enabled = false },
                -- enumMemberValues = { enabled = false },
              },
            },
          },
        },
        eslint = {},
      },
    },
  },

  -- Have Mason download the tools automatically
  {
    "mason-org/mason.nvim",
    opts = {
      ensure_installed = {
        "vtsls",
        "eslint-lsp",
        "prettier",
      },
    },
  },

  -- Format JavaScript and TypeScript files with Prettier
  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = {
        javascript = { "prettier" },
        javascriptreact = { "prettier" },
        typescript = { "prettier" },
        typescriptreact = { "prettier" },
        json = { "prettier" },
        jsonc = { "prettier" },
        css = { "prettier" },
        scss = { "prettier" },
        html = { "prettier" },
      },
      default_format_opts = {
        timeout_ms = 5000,
        lsp_format = "fallback",
      },
    },
  },

  -- Have Treesitter install the required parsers automatically
  {
    "nvim-treesitter/nvim-treesitter",
    opts = {
      ensure_installed = {
        "javascript",
        "typescript",
        "tsx",
        "json",
        "jsonc",
        "css",
        "html",
      },
    },
  },
}
