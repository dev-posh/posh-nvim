---------------------------------------------------------------------------
-- Palette - naysayer
---------------------------------------------------------------------------
return {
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
  d_red = "#8f0000",
  d_orange = "#6e3600",
  d_teal = "#0a4f54",
  d_green = "#14561f",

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
