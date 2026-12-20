-- colors/naysayer.lua
-- Ported from VS Code workbench.colorCustomizations + tokenColorCustomizations.
-- Drop this in your nvim config at: colors/naysayer.lua  ->  :colorscheme naysayer

vim.cmd("highlight clear")
if vim.fn.exists("syntax_on") == 1 then
  vim.cmd("syntax reset")
end
vim.o.termguicolors = true
vim.o.background = "dark"
vim.g.colors_name = "naysayer"

---------------------------------------------------------------------------
-- Palette
---------------------------------------------------------------------------
local c = {
  bg = "#062329",
  bg_alt = "#0b3335", -- line highlight, popups, widgets
  teal = "#126367", -- borders, line numbers, whitespace
  teal_hi = "#1f7a7f",
  fg = "#d1b897",
  fg_dim = "#8f7d66",
  white = "#ffffff",
  cyan = "#7ad0c6",
  sky = "#66d9ef",
  green = "#44b340", -- comments
  mint = "#8cde94", -- types, macros, decorators
  string = "#2ec09c",
  func = "#ffffff",
  attr = "#c1d1e3",
  blue = "#0000ff",
  sel_blue = "#3b82c4", -- selection (used by tiny-glimmer)
  sel_blue_dim = "#215377", -- visual mode
  red = "#ff0000",
  orange = "#ffaa00",
  yellow = "#e6db74",
  purple = "#ae81ff",
  pink = "#f92672",
  lime = "#a6e22e",

  -- Neovim has no alpha channel, so these are the VS Code translucent
  -- colors pre-blended over bg.
  find = "#7a6216", -- editor.findMatchBackground (#ffaa0077)
  find_dim = "#48471e", -- editor.findMatchHighlightBackground (#ffaa0044)
  word = "#0c454a", -- editor.wordHighlightBackground (#12636788)
  diff_add = "#0f3b2e",
  diff_del = "#3a1f24",
  diff_chg = "#0e3a44",
  diff_text = "#17566a",
}

---------------------------------------------------------------------------
-- Terminal colors (terminal.ansi*)
---------------------------------------------------------------------------
local term = {
  "#126367",
  "#f92672",
  "#44b340",
  "#e6db74",
  "#66d9ef",
  "#ae81ff",
  "#2ec09c",
  "#d1b897",
  "#1f7a7f",
  "#ff4d8d",
  "#a6e22e",
  "#f2e88f",
  "#8fe6f7",
  "#fd5ff0",
  "#a1efe4",
  "#ffffff",
}
for i, color in ipairs(term) do
  vim.g["terminal_color_" .. (i - 1)] = color
end

---------------------------------------------------------------------------
-- Highlight groups
---------------------------------------------------------------------------
local groups = {
  -- Editor UI -------------------------------------------------------------
  Normal = { fg = c.fg, bg = c.bg },
  NormalNC = { fg = c.fg, bg = c.bg },
  NormalFloat = { fg = c.fg, bg = c.bg_alt },
  Bold = { bold = true },
  Italic = { italic = true },
  FloatBorder = { fg = c.teal, bg = c.bg_alt },
  FloatTitle = { fg = c.white, bg = c.bg_alt, bold = true },
  Cursor = { fg = c.bg, bg = c.white },
  lCursor = { link = "Cursor" },
  TermCursor = { link = "Cursor" },
  CursorLine = { bg = c.bg_alt },
  CursorColumn = { bg = c.bg_alt },
  ColorColumn = { bg = c.bg_alt },
  LineNr = { fg = c.teal },
  CursorLineNr = { fg = c.white, bold = true },
  SignColumn = { fg = c.teal, bg = c.bg },
  FoldColumn = { fg = c.teal, bg = c.bg },
  Folded = { fg = c.fg_dim, bg = c.bg_alt },
  Visual = { bg = c.sel_blue_dim },
  VisualNOS = { bg = c.sel_blue_dim },
  Search = { bg = c.find_dim },
  CurSearch = { fg = c.white, bg = c.find },
  IncSearch = { fg = c.white, bg = c.find },
  Substitute = { fg = c.bg, bg = c.orange },
  MatchParen = { bg = c.teal, bold = true },
  NonText = { fg = c.teal },
  Whitespace = { fg = c.word },
  SpecialKey = { fg = c.teal },
  EndOfBuffer = { fg = c.bg },
  Conceal = { fg = c.teal },
  WinSeparator = { fg = c.teal },
  VertSplit = { link = "WinSeparator" },
  Directory = { fg = c.cyan },
  Title = { fg = c.white, bold = true },
  Question = { fg = c.mint },
  MoreMsg = { fg = c.mint },
  ModeMsg = { fg = c.white },
  ErrorMsg = { fg = c.red },
  WarningMsg = { fg = c.orange },
  WildMenu = { fg = c.white, bg = c.blue },
  Underlined = { fg = c.cyan, underline = true },

  -- tiny-glimmer highlight -------------------------------------------------
  GlimmerHighlight = { bg = c.sel_blue },

  -- Statusline / tabline / winbar ------------------------------------------
  StatusLine = { fg = c.bg, bg = c.fg },
  StatusLineNC = { fg = c.bg, bg = c.fg_dim },
  TabLine = { fg = c.fg, bg = c.bg },
  TabLineFill = { bg = c.bg },
  TabLineSel = { fg = c.bg, bg = c.fg, bold = true },
  WinBar = { fg = c.fg, bg = c.bg },
  WinBarNC = { fg = c.teal_hi, bg = c.bg },

  -- Popup menu / completion -------------------------------------------------
  Pmenu = { fg = c.fg, bg = c.bg_alt },
  PmenuSel = { fg = c.white, bg = c.sel_blue_dim },
  PmenuSbar = { bg = c.bg_alt },
  PmenuThumb = { bg = c.teal },
  PmenuMatch = { fg = c.white, bold = true },
  PmenuMatchSel = { fg = c.white, bold = true },

  -- Diffs --------------------------------------------------------------------
  DiffAdd = { bg = c.diff_add },
  DiffDelete = { fg = c.red, bg = c.diff_del },
  DiffChange = { bg = c.diff_chg },
  DiffText = { bg = c.diff_text },
  Added = { fg = c.green },
  Removed = { fg = c.red },
  Changed = { fg = c.cyan },

  -- Spell ----------------------------------------------------------------------
  SpellBad = { undercurl = true, sp = c.red },
  SpellCap = { undercurl = true, sp = c.orange },
  SpellLocal = { undercurl = true, sp = c.cyan },
  SpellRare = { undercurl = true, sp = c.mint },

  -- Legacy syntax groups (most plugins and treesitter fall back to these) -----
  Comment = { fg = c.green },
  Constant = { fg = c.cyan },
  String = { fg = c.string },
  Character = { fg = c.string },
  Number = { fg = c.cyan },
  Boolean = { fg = c.cyan },
  Float = { fg = c.cyan },
  Identifier = { fg = c.fg },
  Function = { fg = c.func },
  Statement = { fg = c.white },
  Conditional = { fg = c.white },
  Repeat = { fg = c.white },
  Label = { fg = c.white },
  Operator = { fg = c.fg },
  Keyword = { fg = c.white },
  Exception = { fg = c.white },
  PreProc = { fg = c.mint },
  Include = { fg = c.mint },
  Define = { fg = c.mint },
  Macro = { fg = c.mint },
  PreCondit = { fg = c.mint },
  Type = { fg = c.mint },
  StorageClass = { fg = c.white },
  Structure = { fg = c.mint },
  Typedef = { fg = c.mint },
  Special = { fg = c.cyan },
  SpecialChar = { fg = c.cyan },
  Tag = { fg = c.white },
  Delimiter = { fg = c.fg },
  SpecialComment = { fg = c.white },
  Debug = { fg = c.orange },
  Todo = { fg = c.bg, bg = c.orange, bold = true },
  Error = { fg = c.red },
  Ignore = { fg = c.teal },

  -- Treesitter ---------------------------------------------------------------
  ["@variable"] = { fg = c.fg },
  ["@variable.builtin"] = { fg = c.white },
  ["@variable.parameter"] = { fg = c.fg },
  ["@variable.member"] = { fg = c.fg },
  ["@property"] = { fg = c.fg },
  ["@field"] = { fg = c.fg },
  ["@constant"] = { fg = c.cyan },
  ["@constant.builtin"] = { fg = c.cyan },
  ["@constant.macro"] = { fg = c.mint },
  ["@number"] = { fg = c.cyan },
  ["@boolean"] = { fg = c.cyan },
  ["@string"] = { fg = c.string },
  ["@string.escape"] = { fg = c.cyan },
  ["@string.regexp"] = { fg = c.string },
  ["@character"] = { fg = c.string },
  ["@function"] = { fg = c.func },
  ["@function.call"] = { fg = c.func },
  ["@function.method"] = { fg = c.func },
  ["@function.method.call"] = { fg = c.func },
  ["@function.builtin"] = { fg = c.white },
  ["@function.macro"] = { fg = c.mint },
  ["@constructor"] = { fg = c.mint },
  ["@keyword"] = { fg = c.white },
  ["@keyword.function"] = { fg = c.white },
  ["@keyword.operator"] = { fg = c.white },
  ["@keyword.return"] = { fg = c.white },
  ["@keyword.import"] = { fg = c.mint },
  ["@keyword.directive"] = { fg = c.mint },
  ["@keyword.directive.define"] = { fg = c.mint },
  ["@operator"] = { fg = c.fg },
  ["@punctuation"] = { fg = c.fg },
  ["@punctuation.delimiter"] = { fg = c.fg },
  ["@punctuation.bracket"] = { fg = c.fg },
  ["@punctuation.special"] = { fg = c.mint },
  ["@type"] = { fg = c.mint },
  ["@type.builtin"] = { fg = c.mint },
  ["@type.definition"] = { fg = c.mint },
  ["@module"] = { fg = c.fg },
  ["@attribute"] = { fg = c.mint },
  ["@label"] = { fg = c.white },
  ["@comment"] = { fg = c.green },
  ["@comment.documentation"] = { fg = c.green },
  ["@comment.error"] = { fg = c.bg, bg = c.red, bold = true },
  ["@comment.warning"] = { fg = c.bg, bg = c.orange, bold = true },
  ["@comment.todo"] = { fg = c.bg, bg = c.orange, bold = true },
  ["@comment.note"] = { fg = c.bg, bg = c.cyan, bold = true },
  ["@tag"] = { fg = c.white },
  ["@tag.attribute"] = { fg = c.attr },
  ["@tag.delimiter"] = { fg = c.white },

  -- Markup (markdown, etc.)
  ["@markup.heading"] = { fg = c.white, bold = true },
  ["@markup.strong"] = { fg = c.white, bold = true },
  ["@markup.italic"] = { fg = c.fg, italic = true },
  ["@markup.strikethrough"] = { fg = c.fg_dim, strikethrough = true },
  ["@markup.raw"] = { fg = c.string },
  ["@markup.link"] = { fg = c.cyan },
  ["@markup.link.url"] = { fg = c.cyan, underline = true },
  ["@markup.link.label"] = { fg = c.cyan },
  ["@markup.list"] = { fg = c.mint },
  ["@markup.quote"] = { fg = c.green },
  ["@diff.plus"] = { fg = c.green },
  ["@diff.minus"] = { fg = c.red },
  ["@diff.delta"] = { fg = c.orange },

  -- LSP ------------------------------------------------------------------------
  LspReferenceText = { bg = c.word },
  LspReferenceRead = { bg = c.word },
  LspReferenceWrite = { bg = c.word },
  LspInlayHint = { fg = c.teal_hi, italic = true },
  LspSignatureActiveParameter = { fg = c.white, bold = true },
  LspCodeLens = { fg = c.teal_hi },

  -- Diagnostics ----------------------------------------------------------------
  DiagnosticError = { fg = c.red },
  DiagnosticWarn = { fg = c.orange },
  DiagnosticInfo = { fg = c.cyan },
  DiagnosticHint = { fg = c.mint },
  DiagnosticOk = { fg = c.green },
  DiagnosticVirtualTextError = { fg = c.red },
  DiagnosticVirtualTextWarn = { fg = c.orange },
  DiagnosticVirtualTextInfo = { fg = c.cyan },
  DiagnosticVirtualTextHint = { fg = c.mint },
  DiagnosticUnderlineError = { undercurl = true, sp = c.red },
  DiagnosticUnderlineWarn = { undercurl = true, sp = c.orange },
  DiagnosticUnderlineInfo = { undercurl = true, sp = c.cyan },
  DiagnosticUnderlineHint = { undercurl = true, sp = c.mint },
  DiagnosticUnnecessary = { fg = c.teal_hi },

  -- Plugins ----------------------------------------------------------------------
  -- gitsigns
  GitSignsAdd = { fg = c.green },
  GitSignsChange = { fg = c.cyan },
  GitSignsDelete = { fg = c.red },

  -- indent guides (indent-blankline / snacks)
  IblIndent = { fg = c.bg_alt },
  IblScope = { fg = c.teal },
  SnacksIndent = { fg = c.bg_alt },
  SnacksIndentScope = { fg = c.teal },

  -- flash.nvim
  FlashLabel = { fg = c.white, bg = c.pink, bold = true },
  FlashMatch = { fg = c.fg, bg = c.find_dim },
  FlashCurrent = { fg = c.white, bg = c.find },

  -- TODO
  RainbowDelimiterGreen = { fg = c.lime },
  RainbowDelimiterYellow = { fg = c.yellow },
  RainbowDelimiterOrange = { fg = "#fd971f" },
  RainbowDelimiterRed = { fg = c.pink },
  RainbowDelimiterViolet = { fg = c.purple },
}

-- counters for matches that aren't the nearest one
vim.api.nvim_set_hl(0, "HlSearchLens", { fg = "#7ad0c6" })

-- counter for the nearest match
vim.api.nvim_set_hl(0, "HlSearchLensNear", { fg = "#062329", bg = "#7ad0c6", bold = true })

-- the nearest match itself (the text in the buffer)
vim.api.nvim_set_hl(0, "HlSearchNear", { link = "IncSearch" })

-- floating window version of the counter, if you use it
vim.api.nvim_set_hl(0, "HlSearchFloat", { link = "HlSearchLensNear" })

for group, opts in pairs(groups) do
  vim.api.nvim_set_hl(0, group, opts)
end
