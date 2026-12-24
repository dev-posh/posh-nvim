-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

-- Save Neovim's built-in <C-l> (clear cursors/hl/redraw) before LazyVim overrides it
_G.default_ctrl_l = vim.fn.maparg("<C-L>", "n", false, true)

-- Enable type-flash.lua and pick flash color
require("config.type-flash").setup({
  color = "GlimmerHighlight",
  duration = 300,
})

-- Enable bufferline to be toggled
vim.opt.showtabline = 0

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
  vim.schedule(function()
    vim.notify("Godot pipe already owned by another nvim (this is PID " .. vim.fn.getpid() .. ")", vim.log.levels.WARN)
  end)
else
  -- Unix sockets leave a file behind after crash; named pipes do not
  if not is_win then
    vim.uv.fs_unlink(pipe)
  end
  local started, err = pcall(vim.fn.serverstart, pipe)
  if not started then
    vim.notify("Godot pipe failed: " .. tostring(err), vim.log.levels.WARN)
  end
end

local function claim_godot_pipe()
  if vim.tbl_contains(vim.fn.serverlist(), pipe) then
    vim.notify("Current nvim already owns Godot pipe", vim.log.levels.INFO)
    return
  end
  local ok, chan = pcall(vim.fn.sockconnect, "pipe", pipe, { rpc = true })
  if ok and chan > 0 then
    pcall(vim.fn.rpcnotify, chan, "nvim_exec_lua", "pcall(vim.fn.serverstop, ...)", { pipe })
    vim.fn.chanclose(chan)
  end
  vim.defer_fn(function()
    local started, err = pcall(vim.fn.serverstart, pipe)
    vim.notify(
      started and "Godot pipe claimed" or ("Godot pipe still in use: " .. tostring(err)),
      started and vim.log.levels.INFO or vim.log.levels.WARN
    )
  end, 200)
end

vim.api.nvim_create_user_command("GodotClaim", claim_godot_pipe, {})
