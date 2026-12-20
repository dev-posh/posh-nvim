return {
  "folke/snacks.nvim",
  opts = {
    dashboard = {
      preset = {
        header = [[
                          __                           
                         /\ \                          
 _____     ___     ____  \ \ \___                      
/\ '__`\  / __`\  /',__\  \ \  _ `\                    
\ \ \L\ \/\ \L\ \/\__, `\  \ \ \ \ \                   
 \ \ ,__/\ \____/\/\____/   \ \_\ \_\                  
  \ \ \/  \/___/  \/___/     \/_/\/_/                  
   \ \_\                                               
    \/_/                                               
                                    _                  
                   ___     __  __  /\_\     ___ ___    
                 /' _ `\  /\ \/\ \ \/\ \  /' __` __`\  
                 /\ \/\ \ \ \ \_/ | \ \ \ /\ \/\ \/\ \ 
                 \ \_\ \_\ \ \___/   \ \_\\ \_\ \_\ \_\
                  \/_/\/_/  \/__/     \/_/ \/_/\/_/\/_/
]],
      },
    },
    words = {
      modes = { "n" },
      debounce = 2,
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
