-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

local pipe = vim.fn.stdpath("cache") .. "/godot.pipe"
vim.fn.mkdir(vim.fn.fnamemodify(pipe, ":h"), "p")

-- If another Neovim already owns the pipe, leave it alone.
-- Otherwise clear any stale socket and start the server.
local ok, chan = pcall(vim.fn.sockconnect, "pipe", pipe, { rpc = true })
if ok and chan > 0 then
  vim.fn.chanclose(chan)
else
  vim.uv.fs_unlink(pipe)
  pcall(vim.fn.serverstart, pipe)
end
