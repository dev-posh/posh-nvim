return {
  "stevearc/overseer.nvim",
  keys = {
    -- C# build tasks
    {
      "<leader>od",
      function()
        require("overseer")
          .new_task({
            name = "dotnet build",
            cmd = { "dotnet", "build", "--nologo", "--verbosity:minimal", "-property:GenerateFullPaths=true" },
            components = {
              { "on_output_quickfix", open_on_match = true },
              "default",
            },
          })
          :start()
      end,
      desc = "dotnet: Run build (async)",
    },
    {
      "<leader>oD",
      function()
        vim.cmd(":noautocmd wa")
        require("overseer")
          .new_task({
            name = "dotnet build",
            cmd = { "dotnet", "build", "--nologo", "--verbosity:minimal", "-property:GenerateFullPaths=true" },
            components = {
              { "on_output_quickfix", open_on_match = true },
              "default",
            },
          })
          :start()
      end,
      desc = "dotnet: Save all and run build (async)",
    },
  },
}
