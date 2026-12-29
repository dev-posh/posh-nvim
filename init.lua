-- bootstrap lazy.nvim, LazyVim and your plugins
require("config.lazy")

-- make for C# projects
vim.opt.makeprg = "dotnet build --nologo --verbosity:minimal -property:GenerateFullPaths=true"
vim.opt.errorformat = "%f(%l\\,%c): %t%*[^ ] %m"

-- Commented out to prioritize overseer.lua build system
-- vim.keymap.set("n", "<leader>rb", "<cmd>wa<bar>silent make<bar>cwindow<cr>", { desc = "Save all & build" })

-- tiny-inline-diagnostic bootstrap
require("tiny-inline-diagnostic").setup({
  signs = {
    left = "",
    right = "",
    diag = "●",
    arrow = "    ",
    up_arrow = "    ",
    vertical = " │",
    vertical_end = " └",
  },
  blend = {
    factor = 0.22,
  },
})
