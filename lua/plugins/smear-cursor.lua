return {
  "sphamba/smear-cursor.nvim",
  init = function()
    -- Turns off smear-cursor during visual mode
    -- Need this because errors show up with noice during visual mode
    local group = vim.api.nvim_create_augroup("SmearVisualOff", { clear = true })

    vim.api.nvim_create_autocmd("ModeChanged", {
      group = group,
      pattern = "*:[vV\22]*", -- entering visual / visual-line / visual-block
      callback = function()
        require("smear_cursor").enabled = false
      end,
    })

    vim.api.nvim_create_autocmd("ModeChanged", {
      group = group,
      pattern = "[vV\22]*:*", -- leaving visual
      callback = function()
        -- also fires when switching v -> V, so only re-enable on a non-visual target
        if not vim.fn.mode():match("^[vV\22]") then
          require("smear_cursor").enabled = true
        end
      end,
    })

    vim.api.nvim_create_autocmd("CmdlineEnter", {
      callback = function()
        vim.defer_fn(function()
          require("smear_cursor").enabled = false
        end, 50)
        require("smear_cursor").enabled = false
      end,
    })
    vim.api.nvim_create_autocmd("CmdlineLeave", {
      callback = function()
        vim.defer_fn(function()
          require("smear_cursor").enabled = true
        end, 50)
      end,
    })
  end,
  opts = {
    -- Smear cursor when switching buffers or windows.
    smear_between_buffers = true,

    -- Smear cursor when moving within line or to neighbor lines.
    -- Use `min_horizontal_distance_smear` and `min_vertical_distance_smear` for finer control
    smear_between_neighbor_lines = true,

    -- Draw the smear in buffer space instead of screen space when scrolling
    scroll_buffer_space = true,

    -- Set to `true` if your font supports legacy computing symbols (block unicode symbols).
    -- Smears and particles will look a lot less blocky.
    legacy_computing_symbols_support = false,

    -- Smear cursor in insert mode.
    -- See also `vertical_bar_cursor_insert_mode` and `distance_stop_animating_vertical_bar`.
    smear_insert_mode = true,

    -- How fast smear's head moves towards target
    trailing_stiffness = 0.25,
  },
}
