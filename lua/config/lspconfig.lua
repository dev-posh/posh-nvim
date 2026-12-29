require("nvchad.configs.lspconfig").defaults()

local servers = { "html", "cssls" }
vim.lsp.enable(servers)

-- your diagnostic config goes below
vim.diagnostic.config({
  underline = false,
  virtual_text = false,
  update_in_insert = false,
  severity_sort = true,
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = "● ",
      [vim.diagnostic.severity.WARN] = "▲ ",
      [vim.diagnostic.severity.INFO] = "■ ",
      [vim.diagnostic.severity.HINT] = "◆ ",
    },
  },
})
