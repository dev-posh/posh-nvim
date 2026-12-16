return {
  {
    "rcarriga/nvim-dap-ui",
    keys = {
      {
        "<leader>dv",
        function()
          require("dapui").toggle(1)
        end,
        desc = "Toggle Locals",
      },
      {
        "<leader>dL",
        function()
          require("config.godot-log").toggle()
        end,
        desc = "Toggle Godot Log",
      },
    },
    opts = {
      expand_lines = true,
      controls = { enabled = true }, -- May change this later if it looks weird
      floating = { border = "rounded" },
      render = { max_type_length = 60, max_value_lines = 200 },
      layouts = {
        {
          elements = { { id = "scopes", size = 1.0 } },
          size = 15,
          position = "bottom",
        },
      },
    },
    config = function(_, opts)
      local dap = require("dap")
      local dapui = require("dapui")
      dapui.setup(opts)

      -- open the Godot log on the right when a session starts
      dap.listeners.after.event_initialized["dapui_config"] = function()
        dapui.open()
      end
      dap.listeners.after.event_initialized["config.godot-log"] = function()
        vim.schedule(function()
          require("config.godot-log").open()
        end)
      end

      -- close debug ui when session is over
      dap.listeners.before.event_terminated["dapui_config"] = function()
        dapui.close()
      end
      dap.listeners.before.event_exited["dapui_config"] = function()
        dapui.close()
      end
      dap.listeners.before.event_terminated["config.godot-log"] = function()
        vim.schedule(function()
          require("config.godot-log").close()
        end)
      end
      dap.listeners.before.event_exited["config.godot-log"] = function()
        vim.schedule(function()
          require("config.godot-log").close()
        end)
      end
    end,
  },
  {
    "mfussenegger/nvim-dap",
    init = function()
      -- Float DAP Console
      vim.keymap.set("n", "<leader>df", function()
        require("dapui").float_element("console", {
          width = 120,
          height = 35,
          enter = true,
        })
      end, { desc = "Float DAP Console" })

      -- Float DAP RIPL
      vim.keymap.set("n", "<leader>dF", function()
        require("dapui").float_element("repl", {
          width = 120,
          height = 35,
          enter = true,
        })
      end, { desc = "Float DAP REPL" })

      -- debugging movements
      vim.keymap.set("n", "<F5>", require("dap").continue, { desc = "DAP continue" })
      vim.keymap.set("n", "<F10>", require("dap").step_over, { desc = "DAP step over" })
      vim.keymap.set("n", "<F11>", require("dap").step_into, { desc = "DAP step into" })
      vim.keymap.set("n", "<S-F11>", require("dap").step_out, { desc = "DAP step out" })
      vim.keymap.set("n", "<F9>", require("dap").toggle_breakpoint, { desc = "DAP toggle breakpoint" })
    end,
    opts = function()
      local dap = require("dap")

      -- Normalize source paths sent to the debugger. On Windows, buffers can end up
      -- with mixed or forward-slash names (e.g. C:\Users\me/Desktop/...), which
      -- netcoredbg won't match against the PDB, leaving breakpoints unverified.
      local Session = require("dap.session")
      if not Session._path_fix_applied then
        local orig_request = Session.request
        Session.request = function(self, command, arguments, on_result)
          if
            vim.fn.has("win32") == 1
            and command == "setBreakpoints"
            and type(arguments) == "table"
            and type(arguments.source) == "table"
            and type(arguments.source.path) == "string"
          then
            arguments.source.path = arguments.source.path:gsub("/", "\\")
          end
          return orig_request(self, command, arguments, on_result)
        end
        Session._path_fix_applied = true
      end

      -- GDScript: Godot's built-in DAP server (the editor must be running)
      dap.adapters.godot = { type = "server", host = "127.0.0.1", port = 6006 }
      dap.configurations.gdscript = {
        {
          type = "godot",
          request = "launch",
          name = "Godot: launch project",
          project = "${workspaceFolder}",
        },
      }

      -- C#: netcoredbg
      local function netcoredbg_path()
        local is_win = vim.fn.has("win32") == 1
        local exe = is_win and "netcoredbg.cmd" or "netcoredbg"
        local data = vim.fn.stdpath("data")

        -- 0. Mason package binary directly (skips the .cmd shim)
        local pkg = data .. "/mason/packages/netcoredbg/netcoredbg/" .. (is_win and "netcoredbg.exe" or "netcoredbg")
        if vim.uv.fs_stat(pkg) then
          return pkg
        end

        -- 1. Mason's bin dir, without depending on PATH
        local mason = vim.fn.stdpath("data") .. "/mason/bin/" .. exe
        if vim.uv.fs_stat(mason) then
          return mason
        end

        -- 2. Anything on PATH
        local onpath = vim.fn.exepath("netcoredbg")
        if onpath ~= "" then
          return onpath
        end

        -- 3. Manual install fallback
        local manual = vim.fn.expand("~/.local/share/netcoredbg/netcoredbg")
        if vim.uv.fs_stat(manual) then
          return manual
        end

        return nil
      end

      dap.adapters["netcoredbg-godot"] = function(callback)
        local cmd = netcoredbg_path()
        vim.notify("netcoredbg: " .. tostring(cmd))
        if not cmd then
          vim.notify("netcoredbg not found. Run :MasonInstall netcoredbg", vim.log.levels.ERROR)
          return
        end
        callback({
          type = "executable",
          command = cmd,
          args = { "--interpreter=vscode" },
        })
      end
    end,
  },
}
