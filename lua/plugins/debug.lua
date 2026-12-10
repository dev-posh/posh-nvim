return {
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
    end,
    opts = function()
      local dap = require("dap")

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
        local exe = vim.fn.has("win32") == 1 and "netcoredbg.cmd" or "netcoredbg"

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

      dap.adapters.coreclr = function(callback)
        local cmd = netcoredbg_path()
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

      dap.configurations.cs = {
        {
          type = "coreclr",
          name = "Godot C#: launch game",
          request = "launch",
          program = function()
            return vim.env.GODOT_BIN or vim.fn.input("Godot .NET executable: ", "", "file")
          end,
          args = { "--path", "${workspaceFolder}" },
          cwd = "${workspaceFolder}",
          stopAtEntry = false,
        },
        {
          type = "coreclr",
          name = "Godot C#: attach to running Godot",
          request = "attach",
          processId = function()
            return require("dap.utils").pick_process({ filter = "Godot" })
          end,
        },
      }
    end,
  },
}
