-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

-- Swap file buffer options
vim.api.nvim_create_autocmd({ "BufNew", "BufAdd" }, {
  pattern = "roslyn-source-generated://*",
  callback = function(args)
    vim.bo[args.buf].swapfile = false
  end,
})

-- Godot debugging pip options
local is_win = vim.fn.has("win32") == 1
local pipe

if is_win then
  pipe = [[\\.\pipe\godot-nvim]]
else
  pipe = vim.fn.stdpath("cache") .. "/godot.pipe"
  vim.fn.mkdir(vim.fn.fnamemodify(pipe, ":h"), "p")
end

-- If another Neovim already owns the pipe, leave it alone.
-- Otherwise clear any stale socket and start the server.
local ok, chan = pcall(vim.fn.sockconnect, "pipe", pipe, { rpc = true })
if ok and chan > 0 then
  vim.fn.chanclose(chan)
else
  -- Unix sockets leave a file behind after crash; named pipes do not
  if not is_win then
    vim.uv.fs_unlink(pipe)
  end
  local started, err = pcall(vim.fn.serverstart, pipe)
  if not started then
    vim.notify("godot pipe failed: " .. tostring(err), vim.log.levels.WARN)
  end
end
