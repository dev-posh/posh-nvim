-- Flash + fade freshly typed text (insert mode), like fred's typing effect.
local M = {}

local cfg = {
  color = "#3b82c4", -- flash color (pick something that suits your theme)
  duration = 300, -- total fade time in ms
  steps = 10, -- number of fade steps
  priority = 200,
}

local api, uv = vim.api, (vim.uv or vim.loop)
local ns = api.nvim_create_namespace("type_flash")
local active = {} -- { {buf=, id=, born=}, ... }
local timer

local function hex(n)
  return string.format("#%06x", n)
end
local function rgb(n)
  return math.floor(n / 65536) % 256, math.floor(n / 256) % 256, n % 256
end

local function normal_bg()
  local hl = api.nvim_get_hl(0, { name = "Normal", link = false })
  return hl.bg or 0x000000 -- transparent background: fade toward black
end

local FALLBACK = 0x3b82c4

-- Resolve cfg.color to a 24-bit number: hex string, number, or highlight group name.
local function flash_color()
  local c = cfg.color
  if type(c) == "number" then
    return c
  end
  if type(c) ~= "string" then
    return FALLBACK
  end
  local hexv = c:match("^#(%x%x%x%x%x%x)$")
  if hexv then
    return tonumber(hexv, 16)
  end
  local ok, hl = pcall(api.nvim_get_hl, 0, { name = c, link = false })
  if ok and hl then
    return hl.bg or hl.fg or FALLBACK
  end
  return FALLBACK
end

-- (Re)build the fade ramp: TypeFlash1 (strongest) .. TypeFlashN (almost bg)
local function build_groups()
  local r1, g1, b1 = rgb(flash_color())
  local r2, g2, b2 = rgb(normal_bg())
  for i = 1, cfg.steps do
    local t = (i - 1) / cfg.steps
    local function mix(a, b)
      return math.floor(a + (b - a) * t + 0.5)
    end
    api.nvim_set_hl(0, "TypeFlash" .. i, { bg = hex(mix(r1, r2) * 65536 + mix(g1, g2) * 256 + mix(b1, b2)) })
  end
end

local function tick()
  local now = uv.hrtime() / 1e6
  local step_ms = cfg.duration / cfg.steps
  local keep = {}
  for _, m in ipairs(active) do
    local step = math.floor((now - m.born) / step_ms) + 1
    if not api.nvim_buf_is_valid(m.buf) then
      -- buffer gone, drop it
    elseif step > cfg.steps then
      pcall(api.nvim_buf_del_extmark, m.buf, ns, m.id)
    else
      if step ~= m.step then
        m.step = step
        pcall(api.nvim_buf_set_extmark, m.buf, ns, m.row, m.col, {
          id = m.id,
          end_row = m.erow,
          end_col = m.ecol,
          hl_group = "TypeFlash" .. step,
          priority = cfg.priority,
          strict = false,
        })
      end
      keep[#keep + 1] = m
    end
  end
  active = keep
  if #active == 0 and timer then
    timer:stop()
    timer:close()
    timer = nil
  end
end

local function ensure_timer()
  if timer then
    return
  end
  timer = uv.new_timer()
  timer:start(0, 16, vim.schedule_wrap(tick))
end

local function flash(buf, row, col, erow, ecol)
  if not api.nvim_buf_is_valid(buf) then
    return
  end
  local ok, id = pcall(
    api.nvim_buf_set_extmark,
    buf,
    ns,
    row,
    col,
    { end_row = erow, end_col = ecol, hl_group = "TypeFlash1", priority = cfg.priority, strict = false }
  )
  if not ok then
    return
  end
  active[#active + 1] =
    { buf = buf, id = id, row = row, col = col, erow = erow, ecol = ecol, born = uv.hrtime() / 1e6, step = 1 }
  ensure_timer()
end

local function attach(buf)
  if vim.b[buf].type_flash_attached then
    return
  end
  vim.b[buf].type_flash_attached = true
  api.nvim_buf_attach(buf, false, {
    on_bytes = function(_, b, _, sr, sc, _, _, _, _, ner, nec, neb)
      if neb == 0 then
        return
      end -- deletion only
      if not api.nvim_get_mode().mode:find("^[iR]") then
        return
      end -- insert/replace only
      local er = sr + ner
      local ec = (ner == 0) and (sc + nec) or nec
      vim.schedule(function()
        flash(b, sr, sc, er, ec)
      end)
    end,
    on_detach = function()
      pcall(function()
        vim.b[buf].type_flash_attached = nil
      end)
    end,
  })
end

function M.setup(opts)
  cfg = vim.tbl_extend("force", cfg, opts or {})
  build_groups()
  local group = api.nvim_create_augroup("TypeFlash", { clear = true })
  api.nvim_create_autocmd("ColorScheme", { group = group, callback = build_groups })
  api.nvim_create_autocmd("User", { group = group, pattern = "VeryLazy", callback = build_groups })
  api.nvim_create_autocmd({ "BufEnter", "BufNewFile", "BufReadPost" }, {
    group = group,
    callback = function(a)
      attach(a.buf)
    end,
  })
  attach(api.nvim_get_current_buf())
end

return M
