-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- Remove LazyVim <C-hjkl> window movement in favor of <C-w hjkl> window movement
for _, mode in ipairs({ "n", "t" }) do
  for _, k in ipairs({ "h", "j", "k", "l" }) do
    pcall(vim.keymap.del, mode, "<C-" .. k .. ">")
  end
end

-- Restore Neovim 0.13's built-in <C-l> (clears cursors)
if _G.default_ctrl_l and not vim.tbl_isempty(_G.default_ctrl_l) then
  vim.fn.mapset("n", false, _G.default_ctrl_l)
end

-- Keybind for Neovim 0.13's 'restart' command
vim.keymap.set("n", "<leader>qr", "<Cmd>restart<CR>", { desc = "Restart Neovim" })

-- Load CmdAtom functionality from Neovim 0.13
require("config.cmdatom-repeat")
