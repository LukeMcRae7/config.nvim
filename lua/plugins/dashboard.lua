return {
    {
        "goolord/alpha-nvim",
        config = function()
            local function safe_telescope(fn, ...)
                local ok, tb = pcall(require, "telescope.builtin")
                if ok and tb and tb[fn] then
                    tb[fn](...)
                    return true
                end
                return false
            end

            local function q(s) return string.format("%q", s) end
            local function fnameescape(s) return vim.fn.fnameescape(s) end

            -- actions
            _G.__alpha_new_file = function()
                vim.cmd.enew()
                vim.cmd.startinsert()
            end

            _G.__alpha_find_file = function()
                if safe_telescope("find_files") then return end
                vim.ui.input({ prompt = "Find file: " }, function(input)
                    if input and input ~= "" then vim.cmd("edit " .. fnameescape(input)) end
                end)
            end

            _G.__alpha_recent_files = function()
                if safe_telescope("oldfiles") then return end
                local old = vim.v.oldfiles or {}
                if #old == 0 then return vim.notify("No recent files", vim.log.levels.INFO) end
                vim.ui.select(old, { prompt = "Recent files" }, function(choice)
                    if choice then vim.cmd("edit " .. fnameescape(choice)) end
                end)
            end

            _G.__alpha_find_word = function()
                if safe_telescope("live_grep") then return end
                vim.ui.input({ prompt = "Grep for: " }, function(q)
                    if not q or q == "" then return end
                    local esc = vim.fn.escape(q, '/\\')
                    vim.cmd('silent grep! -r "' .. esc .. '" .')
                    vim.cmd("copen")
                end)
            end

            _G.__alpha_open_workspace_ui = function()
                local ok, ws = pcall(require, "workspaces")
                if not ok or not ws then
                    pcall(vim.cmd, "WorkspacesOpen")
                    return
                end

                local raw = ws.get() or {}
                if #raw == 0 then return vim.notify("No saved workspaces", vim.log.levels.INFO) end

                local list = vim.tbl_map(function(w)
                    return (w.name ~= "" and w.name or vim.fn.fnamemodify(w.path or "", ":t")) ..
                        " — " .. (w.path or "<no path>")
                end, raw)

                vim.ui.select(list, { prompt = "Open workspace" }, function(choice, idx)
                    if not choice then return end
                    local w = raw[idx]
                    if not w then return end
                    if pcall(function() ws.open(w.name) end) then return end

                    -- fallback: try to add+open by path (if valid)
                    if w.path and vim.fn.isdirectory(w.path) == 1 then
                        local cmd = string.format("WorkspacesAdd %s %s", q(w.name or ""), q(w.path))
                        pcall(vim.cmd, cmd)
                        pcall(vim.cmd, "WorkspacesOpen")
                        return
                    end
                    vim.notify("Could not open workspace (invalid path)", vim.log.levels.WARN)
                end)
            end

            _G.__alpha_add_workspace_prompt = function()
                local ok, ws = pcall(require, "workspaces")
                vim.ui.input({ prompt = "Workspace directory: ", default = vim.fn.getcwd() }, function(input)
                    if not input or input == "" then return end

                    local abs = vim.loop.fs_realpath(input) or input
                    if vim.fn.isdirectory(abs) ~= 1 then
                        return vim.notify("Directory does not exist: " .. tostring(abs), vim.log.levels.WARN)
                    end

                    local name = vim.fn.fnamemodify(abs, ":t")
                    if name == "" then name = abs end

                    -- Prefer Lua API: workspaces.add(path, name)
                    if ok and ws and type(ws.add) == "function" then
                        local add_ok, add_err = pcall(function() ws.add(abs, name) end) -- <--- correct order: path, name
                        if add_ok then
                            pcall(function() ws.open(name) end)
                            --return vim.notify("Workspace added: " .. name .. " → " .. abs, vim.log.levels.INFO)
                        else
                            vim.notify("workspaces.add error: " .. tostring(add_err), vim.log.levels.WARN)
                        end
                    end

                    -- Fallback to command: WorkspacesAdd <name> <path>  (note order)
                    local cmd = string.format("WorkspacesAdd %s %s", q(name), q(abs))
                    local okcmd = pcall(vim.cmd, cmd)
                    if okcmd then
                        pcall(vim.cmd, "WorkspacesOpen")
                        return vim.notify("Workspace added (via command): " .. abs, vim.log.levels.INFO)
                    end

                    --vim.notify("Failed to add workspace: " .. tostring(abs), vim.log.levels.ERROR)
                end)
            end

            -- UI
            local dashboard = require("alpha.themes.dashboard")
            dashboard.section.header.val = {
                [[                                                                       ]],
                [[                                                                     ]],
                [[       ████ ██████           █████      ██                     ]],
                [[      ███████████             █████                             ]],
                [[      █████████ ███████████████████ ███   ███████████   ]],
                [[     █████████  ███    █████████████ █████ ██████████████   ]],
                [[    █████████ ██████████ █████████ █████ █████ ████ █████   ]],
                [[  ███████████ ███    ███ █████████ █████ █████ ████ █████  ]],
                [[ ██████  █████████████████████ ████ █████ █████ ████ ██████ ]],
                [[                                                                       ]],
                "                          -Config by Luke McRae-                          ",
            }

            dashboard.section.buttons.val = {
                dashboard.button("e", "  New file", "<cmd>lua __alpha_new_file()<CR>"),
                dashboard.button("f", "󰱼  Find file", "<cmd>lua __alpha_find_file()<CR>"),
                dashboard.button("r", "  Recently opened", "<cmd>lua __alpha_recent_files()<CR>"),
                dashboard.button("w", "  Find word", "<cmd>lua __alpha_find_word()<CR>"),
                dashboard.button("o", "  Open workspace", "<cmd>lua __alpha_open_workspace_ui()<CR>"),
                dashboard.button("a", "＋  Add workspace", "<cmd>lua __alpha_add_workspace_prompt()<CR>"),
            }

            dashboard.opts.layout[1].val = 2
            require("alpha").setup(dashboard.opts)

            vim.api.nvim_create_autocmd("BufEnter", {
                pattern = "alpha",
                callback = function()
                    local buf = vim.api.nvim_get_current_buf()
                    local opts = { noremap = true, silent = true, buffer = buf }
                    local map = {
                        e = "__alpha_new_file",
                        f = "__alpha_find_file",
                        r = "__alpha_recent_files",
                        w = "__alpha_find_word",
                        o = "__alpha_open_workspace_ui",
                        a = "__alpha_add_workspace_prompt",
                    }
                    for k, fn in pairs(map) do
                        vim.keymap.set("n", k, "<cmd>lua " .. fn .. "()<CR>", opts)
                    end
                end,
            })
        end,
    },
}
