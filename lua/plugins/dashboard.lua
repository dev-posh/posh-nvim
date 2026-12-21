-- Change this name to swap headers (file in <config>/headers/, without .txt)
local header_name = "posh-nvim_loginjp2"

local function load_header(name)
  local path = vim.fn.stdpath("config") .. "/headers/" .. name .. ".txt"
  if vim.fn.filereadable(path) == 0 then
    return name, 60 -- fall back to plain text if the file is missing
  end

  local lines = vim.fn.readfile(path)
  local width = 0
  for _, line in ipairs(lines) do
    width = math.max(width, vim.fn.strdisplaywidth(line))
  end
  -- pad every line to the same length so centering doesn't skew the art
  for i, line in ipairs(lines) do
    lines[i] = line .. string.rep(" ", width - vim.fn.strdisplaywidth(line))
  end

  return table.concat(lines, "\n"), math.max(width, 60)
end

local header, width = load_header(header_name)

return {
  "folke/snacks.nvim",
  opts = {
    dashboard = {
      preset = {
        header = header,
      },
      words = {
        modes = { "n" },
        debounce = 2,
      },
    },
  },
  init = function()
    local function set_hl()
      vim.api.nvim_set_hl(0, "SnacksDashboardHeader", { fg = "#ffffff" })
    end
    set_hl()
    vim.api.nvim_create_autocmd("ColorScheme", { callback = set_hl })
  end,
}
