local M = {}
local uv = vim.uv or vim.loop

local state = { buf = nil, win = nil, poll = nil, pos = 0, partial = "", path = nil }

-- Where Godot keeps user:// on each OS
local function user_dir(project_name, custom_dir)
  local root, default_dir
  if vim.fn.has("win32") == 1 then
    local appdata = (vim.env.APPDATA or ""):gsub("\\", "/")
    root, default_dir = appdata, "Godot"
  elseif vim.fn.has("mac") == 1 then
    root, default_dir = vim.fn.expand("~/Library/Application Support"), "Godot"
  else
    local xdg = vim.env.XDG_DATA_HOME
    if not xdg or xdg == "" then
      xdg = vim.fn.expand("~/.local/share")
    end
    root, default_dir = xdg, "godot"
  end
  if custom_dir then
    return root .. "/" .. custom_dir
  end
  return root .. "/" .. default_dir .. "/app_userdata/" .. project_name
end

function M.path()
  local found = vim.fs.find("project.godot", { upward = true, path = vim.fn.getcwd() })[1]
  if not found then
    return nil
  end
  local name, custom, use_custom
  for line in io.lines(found) do
    name = name or line:match('^config/name="(.-)"')
    use_custom = use_custom or line:match("^config/use_custom_user_dir=true")
    custom = custom or line:match('^config/custom_user_dir_name="(.-)"')
  end
  if not name then
    return nil
  end
  return user_dir(name, use_custom and custom or nil) .. "/logs/godot.log"
end

local function append(lines)
  local buf = state.buf
  if #lines == 0 or not (buf and vim.api.nvim_buf_is_valid(buf)) then
    return
  end
  local count = vim.api.nvim_buf_line_count(buf)
  local win_ok = state.win and vim.api.nvim_win_is_valid(state.win)
  local follow = true
  if win_ok then
    follow = vim.api.nvim_win_get_cursor(state.win)[1] >= count
  end
  local first_empty = count == 1 and vim.api.nvim_buf_get_lines(buf, 0, 1, false)[1] == ""
  vim.bo[buf].modifiable = true
  vim.api.nvim_buf_set_lines(buf, first_empty and 0 or count, -1, false, lines)
  vim.bo[buf].modifiable = false
  if win_ok and follow then
    vim.api.nvim_win_set_cursor(state.win, { vim.api.nvim_buf_line_count(buf), 0 })
  end
end

local function read_new()
  local fd = uv.fs_open(state.path, "r", 438)
  if not fd then
    return
  end -- file doesn't exist yet; try again next tick
  local stat = uv.fs_fstat(fd)
  if stat.size < state.pos then
    -- new run: Godot started a fresh log, so clear the buffer
    state.pos, state.partial = 0, ""
    if state.buf and vim.api.nvim_buf_is_valid(state.buf) then
      vim.bo[state.buf].modifiable = true
      vim.api.nvim_buf_set_lines(state.buf, 0, -1, false, { "" })
      vim.bo[state.buf].modifiable = false
    end
  end
  if stat.size > state.pos then
    local data = uv.fs_read(fd, stat.size - state.pos, state.pos)
    state.pos = stat.size
    local lines = vim.split(state.partial .. (data or ""), "\n", { plain = true })
    state.partial = table.remove(lines) -- last piece may be an unfinished line
    for i, l in ipairs(lines) do
      lines[i] = l:gsub("\r$", "")
    end
    append(lines)
  end
  uv.fs_close(fd)
end

local function stop()
  if state.poll then
    state.poll:stop()
    state.poll:close()
  end
  state.buf, state.win, state.poll = nil, nil, nil
end

local function setup_highlights(win)
  -- default = true means any colors you define yourself take priority
  vim.api.nvim_set_hl(0, "GodotLogError", { link = "DiagnosticError", default = true })
  vim.api.nvim_set_hl(0, "GodotLogWarn", { link = "DiagnosticWarn", default = true })
  vim.api.nvim_set_hl(0, "GodotLogTrace", { link = "Comment", default = true })

  local o = { window = win }
  vim.fn.matchadd("GodotLogError", [[\C^\s*\%(\%(SCRIPT\|USER\|SHADER\) \)\?ERROR:.*]], 10, -1, o)
  vim.fn.matchadd("GodotLogWarn", [[\C^\s*\%(\%(SCRIPT\|USER\|SHADER\) \)\?WARNING:.*]], 10, -1, o)
  vim.fn.matchadd("GodotLogTrace", [[^\s\+at\>.*]], 10, -1, o) -- the "   at: ..." stack lines
end

function M.open()
  if state.win and vim.api.nvim_win_is_valid(state.win) then
    return
  end
  local path = M.path()
  if not path then
    vim.notify("godot_log: no project.godot found above the current directory", vim.log.levels.ERROR)
    return
  end
  state.path, state.pos, state.partial = path, 0, ""

  local prev = vim.api.nvim_get_current_win()
  state.buf = vim.api.nvim_create_buf(false, true)
  vim.bo[state.buf].bufhidden = "wipe"
  vim.bo[state.buf].modifiable = false
  vim.cmd("botright " .. math.max(40, math.floor(vim.o.columns * 0.3)) .. "vsplit")
  state.win = vim.api.nvim_get_current_win()
  vim.api.nvim_win_set_buf(state.win, state.buf)
  vim.wo[state.win].wrap = true
  vim.wo[state.win].linebreak = true -- wrap at spaces instead of mid-word
  vim.wo[state.win].breakindent = true -- wrapped lines keep the original indent
  vim.wo[state.win].showbreak = "↪ " -- marks continuation lines so you can tell them from new entries
  vim.wo[state.win].number = false
  vim.wo[state.win].winfixwidth = true
  vim.api.nvim_set_current_win(prev)

  setup_highlights(state.win)

  -- closing the window by any means wipes the buffer, which stops the watcher
  vim.api.nvim_create_autocmd("BufWipeout", { buffer = state.buf, once = true, callback = stop })

  read_new()
  state.poll = uv.new_fs_poll()
  state.poll:start(path, 200, function()
    vim.schedule(read_new)
  end)
end

function M.close()
  if state.win and vim.api.nvim_win_is_valid(state.win) then
    vim.api.nvim_win_close(state.win, true)
  end
end

function M.toggle()
  if state.win and vim.api.nvim_win_is_valid(state.win) then
    vim.api.nvim_win_close(state.win, true)
  else
    M.open()
  end
end

return M
