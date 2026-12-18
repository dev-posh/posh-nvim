-- CmdAtom only exists in Neovim 0.13 dev builds
if vim.fn.exists("##CmdAtom") == 1 then
  local last ---@type vim.event.cmdatom.data?

  vim.api.nvim_create_autocmd("CmdAtom", {
    callback = function(ev)
      -- skip edits and "," mapping itself
      if not ev.data.changed and ev.data.lhs ~= "," then
        last = ev.data
      end
    end,
  })

  vim.keymap.set({ "n", "x" }, ",", function()
    -- CmdAtom is deferred, so schedule the replay in case "," follows a motion
    local count = vim.v.count1
    vim.schedule(function()
      if not last then
        return
      end
      local keys = last.keys or last.lhs
      local mode = last.keys and "n" or "m"
      for _ = 1, count do
        vim.api.nvim_feedkeys(keys, mode, false)
      end
    end)
  end, { desc = "Repeat last action" })
end
