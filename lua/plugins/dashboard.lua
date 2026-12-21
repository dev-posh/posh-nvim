-- Change this name to swap headers (files in <config>/headers/, without .txt)
local header_name = "posh-nvim_loginjp2"

-- One color per letter. Keys match the characters in <name>.colors.txt
local c = require("config.palette")
local colors = {
  p = c.fg,
  o = c.fg,
  s = c.fg,
  h = c.fg,
  ["-"] = c.white,
  n = c.fg,
  v = c.fg,
  i = c.fg,
  m = c.fg,
}

local default_hl = "SnacksDashboardHeader"

local function group(key)
  return "PoshHeader" .. string.byte(key)
end

local function read(file)
  local path = vim.fn.stdpath("config") .. "/headers/" .. file
  return vim.fn.filereadable(path) == 1 and vim.fn.readfile(path) or {}
end

-- Turn the art plus its color map into snacks text chunks
local function build_header()
  local art = read(header_name .. ".txt")
  local map = read(header_name .. ".colors.txt") -- optional
  if #art == 0 then
    return { { header_name, hl = default_hl } }
  end

  local width = 0
  for _, line in ipairs(art) do
    width = math.max(width, vim.fn.strdisplaywidth(line))
  end

  local chunks = {}
  for row, line in ipairs(art) do
    -- equal line lengths keep the centering from skewing the art
    line = line .. string.rep(" ", width - vim.fn.strdisplaywidth(line))
    local keys = map[row] or ""
    local text, hl = "", default_hl
    for col, char in ipairs(vim.fn.split(line, "\\zs")) do
      local key = keys:sub(col, col)
      local next_hl = colors[key] and group(key) or default_hl
      if next_hl ~= hl and text ~= "" then
        table.insert(chunks, { text, hl = hl })
        text = ""
      end
      text, hl = text .. char, next_hl
    end
    table.insert(chunks, { text .. (row < #art and "\n" or ""), hl = hl })
  end
  return chunks
end

local function set_hl()
  vim.api.nvim_set_hl(0, default_hl, { fg = "#ffffff" })
  for key, fg in pairs(colors) do
    vim.api.nvim_set_hl(0, group(key), { fg = fg })
  end
end

return {
  "folke/snacks.nvim",
  opts = {
    dashboard = {
      sections = {
        { text = build_header(), align = "center", padding = 2 },
        { section = "keys", gap = 1, padding = 1 },
        { section = "startup" },
      },
      words = {
        modes = { "n" },
        debounce = 2,
      },
    },
  },
  init = function()
    set_hl()
    vim.api.nvim_create_autocmd("ColorScheme", { callback = set_hl })
  end,
}
