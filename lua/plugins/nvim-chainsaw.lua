return {
  "chrisgrieser/nvim-chainsaw",
  event = "VeryLazy",
  opts = {
    -- logging templates for both Godot C# and standard C# projects
    logStatements = {
      assertLog = { cs = 'System.Diagnostics.Debug.Assert({{var}}, "{{marker}} {{insert}}");' },
      debugLog = { cs = "System.Diagnostics.Debugger.Break(); // {{marker}}" },
      clearLog = { cs = "System.Console.Clear(); // {{marker}}" },
      sound = { cs = 'System.Console.Write("\\a"); // {{marker}}' },
    },
  },
  config = function(_, opts)
    require("chainsaw").setup(opts)

    local profiles = {
      console = {
        variableLog = 'System.Console.WriteLine("{{marker}} {{var}}: " + {{var}});',
        objectLog = {
          cs = 'System.Console.WriteLine("{{marker}} {{var}}: " + System.Text.Json.JsonSerializer.Serialize({{var}}));',
        },
        typeLog = 'System.Console.WriteLine("{{marker}} {{var}} type: " + {{var}}.GetType());',
        messageLog = 'System.Console.WriteLine("{{marker}} {{insert}}");',
        emojiLog = 'System.Console.WriteLine("{{marker}} {{emoji}}");',
        stacktraceLog = 'System.Console.WriteLine("{{marker}} " + System.Environment.StackTrace);',
      },
      godot = {
        variableLog = 'GD.Print("{{marker}} {{var}}: ", {{var}});',
        objectLog = 'GD.Print("{{marker}} {{var}}: ", GD.VarToStr({{var}}));',
        typeLog = 'GD.Print("{{marker}} {{var}} type: ", {{var}}.GetType());',
        messageLog = 'GD.Print("{{marker}} {{insert}}");',
        emojiLog = 'GD.Print("{{marker}} {{emoji}}");',
        stacktraceLog = 'GD.Print("{{marker}} ", System.Environment.StackTrace);',
      },
    }

    local current
    local function applyProfile(name)
      if name == current then
        return
      end
      current = name
      local cfg = require("chainsaw.config.config").config
      for logType, template in pairs(profiles[name]) do
        cfg.logStatements[logType] = cfg.logStatements[logType] or {}
        cfg.logStatements[logType].cs = template
      end
    end

    local function detect(buf)
      if vim.bo[buf].filetype ~= "cs" then
        return
      end
      local isGodot = vim.fs.root(buf, "project.godot") ~= nil
      applyProfile(isGodot and "godot" or "console")
    end

    vim.api.nvim_create_autocmd({ "FileType", "BufEnter" }, {
      group = vim.api.nvim_create_augroup("ChainsawCsProfile", {}),
      callback = function(ev)
        detect(ev.buf)
      end,
    })

    detect(vim.api.nvim_get_current_buf())
  end,
  keys = {
    {
      "<leader>pv",
      function()
        require("chainsaw").variableLog()
      end,
      mode = { "n", "x" },
      desc = "Print variable",
    },
    {
      "<leader>pm",
      function()
        require("chainsaw").messageLog()
      end,
      mode = { "n", "x" },
      desc = "Print message",
    },
    {
      "<leader>po",
      function()
        require("chainsaw").objectLog()
      end,
      mode = { "n", "x" },
      desc = "Print object",
    },
    {
      "<leader>pt",
      function()
        require("chainsaw").typeLog()
      end,
      mode = { "n", "x" },
      desc = "Print type",
    },
    {
      "<leader>pe",
      function()
        require("chainsaw").emojiLog()
      end,
      mode = { "n", "x" },
      desc = "Print emoji",
    },
    {
      "<leader>ps",
      function()
        require("chainsaw").stacktraceLog()
      end,
      mode = { "n", "x" },
      desc = "Log stacktrace",
    },
    {
      "<leader>pr",
      function()
        require("chainsaw").removeLogs()
      end,
      mode = { "n", "x" },
      desc = "Remove logs",
    },
  },
}
