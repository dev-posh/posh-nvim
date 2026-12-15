return {
  "stevearc/overseer.nvim",
  keys = {
    {
      "<leader>rd",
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
      desc = "dotnet: Save all & build (async)",
    },
  },
}
