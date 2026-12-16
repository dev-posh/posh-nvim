return {
  -- Enable XML language server
  {
    "neovim/nvim-lspconfig",
    keys = {
      {
        "<leader>cx",
        function()
          vim.cmd("FormatEmbeddedXml")
        end,
        mode = { "n", "x" },
        desc = "Format selected XML",
      },
    },
    opts = {
      servers = {
        lemminx = {},
      },
    },
  },

  -- Install XML tools automatically
  {
    "mason-org/mason.nvim",
    opts = {
      ensure_installed = {
        "lemminx",
        "xmlformatter",
      },
    },
  },

  -- Format XML files
  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = {
        xml = { "xmlformatter" },
      },
    },
  },

  -- XML syntax highlighting
  {
    "nvim-treesitter/nvim-treesitter",
    opts = {
      ensure_installed = {
        "xml",
      },
    },
  },
}
