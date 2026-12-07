return {
    "nvim-lualine/lualine.nvim",
    opts = function(_, opts)
        local bg, tan, dim = "#062329", "#d1b897", "#8f7d66"

        local bar = { fg = bg, bg = tan }
        local function mode(badge_bg, badge_fg)
            return {
                a = { fg = badge_fg or bg, bg = badge_bg, gui = "bold" },
                b = bar,
                c = bar,
                x = bar,
                y = bar,
                z = bar,
            }
        end

        local theme = {
            normal = mode("#7ad0c6"),
            insert = mode("#8cde94"),
            visual = mode("#ae81ff"),
            replace = mode("#f92672", "#ffffff"),
            command = mode("#ffaa00"),
            terminal = mode("ffffff"),
            inactive = {
                a = { fg = bg, bg = dim },
                b = { fg = bg, bg = dim },
                c = { fg = bg, bg = dim },
                x = { fg = bg, bg = dim },
                y = { fg = bg, bg = dim },
                z = { fg = bg, bg = dim },
            },
        }

        opts.options = vim.tbl_deep_extend("force", opts.options or {}, {
            theme = theme,
            section_separators = { left = "", right = "" },
            component_separators = { left = "", right = "" },
        })

        -- Branch per directory, cached. Updated by events, never while drawing.
        local branches = {} -- dir -> branch name
        local pending = {} -- dir -> true while a git call is in flight

        local function buf_dir()
            local name = vim.api.nvim_buf_get_name(0)
            if vim.bo.buftype == "" and name ~= "" then
                return vim.fs.dirname(name)
            end
            return vim.fn.getcwd() -- terminals, pickers, other non-file buffers
        end

        local function refresh_branch(dir)
            if not dir or pending[dir] then
                return
            end
            pending[dir] = true
            local started = pcall(
                vim.system,
                { "git", "branch", "--show-current" },
                { cwd = dir, text = true },
                function(res)
                    vim.schedule(function()
                        pending[dir] = nil
                        if res.code == 0 then -- a failed call never clears a known branch
                            local out = vim.trim(res.stdout or "")
                            if out ~= branches[dir] then
                                branches[dir] = out
                                require("lualine").refresh()
                            end
                        end
                    end)
                end
            )
            if not started then
                pending[dir] = nil
            end
        end

        vim.api.nvim_create_autocmd(
            { "BufEnter", "DirChanged", "FocusGained", "BufWritePost", "TermLeave", "TermClose" },
            {
                group = vim.api.nvim_create_augroup("lualine_branch_cache", { clear = true }),
                callback = function()
                    refresh_branch(buf_dir())
                end,
            }
        )
        refresh_branch(buf_dir())

        opts.sections.lualine_b = {
            {
                function()
                    return branches[buf_dir()] or ""
                end,
                icon = vim.fn.nr2char(0xe0a0),
                cond = function()
                    return (branches[buf_dir()] or "") ~= ""
                end,
            },
        }

        -- Replace LazyVim's Trouble symbols component (tan-on-tan name) with a
        -- version that draws the name in the bar's dark text color.
        local has_trouble, trouble = pcall(require, "trouble")
        if has_trouble and vim.g.trouble_lualine ~= false then
            table.remove(opts.sections.lualine_c) -- LazyVim appends it last
            local symbols = trouble.statusline({
                mode = "symbols",
                groups = {},
                title = false,
                filter = {
                    range = true,
                    kind = { "Method", "Function", "Constructor", "Property" },
                },
                format = "{symbol.name}",
                hl_group = "lualine_c_normal",
            })
            table.insert(opts.sections.lualine_c, {
                symbols.get,
                cond = function()
                    return vim.b.trouble_lualine ~= false and symbols.has()
                end,
            })
        end

        -- Darkened semantic colors that stay readable on the tan bar
        local red, orange, teal, green = "#8f0000", "#6e3600", "#0a4f54", "#14561f"

        for _, section in pairs(opts.sections or {}) do
            for _, comp in ipairs(section) do
                if type(comp) == "table" then
                    comp.color = nil
                    if comp[1] == "filetype" then
                        comp.colored = false
                    elseif comp[1] == "diagnostics" then
                        comp.diagnostics_color = {
                            error = { fg = red },
                            warn = { fg = orange },
                            info = { fg = teal },
                            hint = { fg = green },
                        }
                    elseif comp[1] == "diff" then
                        comp.diff_color = {
                            added = { fg = green },
                            modified = { fg = teal },
                            removed = { fg = red },
                        }
                    end
                end
            end
        end
    end,
}
