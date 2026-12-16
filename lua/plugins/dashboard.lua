return {
    {
        "goolord/alpha-nvim",
        -- IMPORTANT: must load eagerly, not on an event/cmd trigger. If
        -- lazy.nvim loads this plugin via `event = "VimEnter"`, alpha's own
        -- internal VimEnter autocmd gets registered *while* VimEnter is
        -- already being dispatched, which on most Neovim versions means it
        -- never actually fires for that startup -- so the dashboard
        -- silently doesn't show. `lazy = false` makes sure alpha.setup()
        -- (and its VimEnter hook) is in place well before VimEnter fires.
        lazy = false,
        config = function()
            -- Capture the directory nvim was actually launched from, once,
            -- before anything (workspaces, etc.) has a chance to `:cd`
            -- elsewhere. `:Home` uses this to know what "leaving the
            -- workspace" should return you to.
            if not _G.__nvim_launch_cwd then
                _G.__nvim_launch_cwd = vim.fn.getcwd()
            end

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

            -- FIXED: previously hardcoded `grep! -r`, which breaks if
            -- 'grepprg' is set to ripgrep -- `-r` means "replace" for rg,
            -- not "recursive", so it silently ate the search query as a
            -- replacement string instead of searching for it. This
            -- fallback only runs when telescope isn't available at all, so
            -- it now bypasses 'grepprg' entirely and builds the quickfix
            -- list itself, using flags that are correct for whichever tool
            -- is actually being invoked.
            _G.__alpha_find_word = function()
                if safe_telescope("live_grep") then return end
                vim.ui.input({ prompt = "Grep for: " }, function(query)
                    if not query or query == "" then return end

                    local has_rg = vim.fn.executable("rg") == 1
                    local cmd = has_rg
                        and { "rg", "--vimgrep", "--smart-case", "--", query }
                        or { "grep", "-rn", "--", query, "." }

                    local results = vim.fn.systemlist(cmd)
                    if vim.v.shell_error ~= 0 and #results == 0 then
                        vim.notify("No matches for: " .. query, vim.log.levels.INFO)
                        return
                    end

                    vim.fn.setqflist({}, " ", {
                        title = "Grep: " .. query,
                        lines = results,
                        efm = has_rg and "%f:%l:%c:%m" or "%f:%l:%m",
                    })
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

            -- :Home -- return to the dashboard and leave the current
            -- workspace. workspaces.nvim only exposes add/remove/open/
            -- rename -- there's no public "close" API -- so `ws.name()`
            -- will still report the workspace you just left until you open
            -- a different one. What we CAN and do undo are the actual
            -- effects of being in it: cwd, the file tree, and any open
            -- terminals' directories.
            local function go_home()
                pcall(vim.cmd, "NvimTreeClose")

                if _G.__nvim_launch_cwd then
                    pcall(vim.cmd, "cd " .. fnameescape(_G.__nvim_launch_cwd))

                    local ok_term, terms = pcall(require, "toggleterm.terminal")
                    if ok_term then
                        for _, term in ipairs(terms.get_all()) do
                            pcall(function() term:change_dir(_G.__nvim_launch_cwd) end)
                        end
                    end
                end

                pcall(vim.cmd, "only")
                pcall(vim.cmd, "Alpha")
            end

            vim.api.nvim_create_user_command("Home", go_home, {
                desc = "Return to the Alpha dashboard and leave the current workspace",
            })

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
                dashboard.button("a", "＋ Add workspace", "<cmd>lua __alpha_add_workspace_prompt()<CR>"),
            }

            dashboard.opts.layout[1].val = 2
            require("alpha").setup(dashboard.opts)

            -- Safety-net re-bind, in case a given alpha buffer somehow ends
            -- up without the button-level keymaps dashboard.button()
            -- already sets up (those are the ones doing the real work).
            --
            -- FIXED: this previously used the "BufEnter" event with
            -- pattern = "alpha". BufEnter patterns match against the
            -- buffer's *name/path* (like a file glob), not its filetype --
            -- and alpha's dashboard buffer isn't literally named "alpha",
            -- so this never matched anything and silently never ran.
            -- "FileType" is the event whose pattern actually matches
            -- against the filetype string, which is what was intended.
            vim.api.nvim_create_autocmd("FileType", {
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

            -- Belt-and-suspenders: alpha already shows itself on VimEnter
            -- when there's no file argument, but that relies on its own
            -- autocmd being the one that "wins" the startup sequence (see
            -- the `lazy = false` note above for why that can go wrong).
            -- This checks whether the dashboard is already up and, only if
            -- it isn't (and it's actually safe to -- no file args, target
            -- window's buffer is still the empty scratch buffer nvim
            -- opened), forces it. Can't cause a double-render: if alpha
            -- already showed itself, the filetype check below bails out.
            --
            -- Deliberately deferred 50ms, not just one event-loop tick:
            -- keybinds.lua's "Ghost Window Fix" also runs on VimEnter and
            -- briefly opens a floating nvzone/menu window, closing it via
            -- a 10ms timer. A same-tick check can run *while that floating
            -- window still has focus* -- vim.bo would then reflect ITS
            -- buffer, our safety checks correctly refuse to touch it, and
            -- since this only runs once, nothing retries after the menu
            -- closes. 50ms clears that window with room to spare, and we
            -- also look up the actual normal (non-floating) window
            -- explicitly rather than trusting "current window", as a
            -- second line of defense against the same race.
            vim.api.nvim_create_autocmd("VimEnter", {
                callback = function()
                    vim.defer_fn(function()
                        if vim.fn.argc() > 0 then return end

                        local target_win = nil
                        for _, win in ipairs(vim.api.nvim_list_wins()) do
                            if vim.api.nvim_win_get_config(win).relative == "" then
                                target_win = win
                                break
                            end
                        end
                        if not target_win then return end

                        local buf = vim.api.nvim_win_get_buf(target_win)
                        if vim.bo[buf].filetype == "alpha" then return end
                        if vim.bo[buf].buftype ~= "" or vim.bo[buf].modified then return end

                        local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
                        if #lines > 1 or (lines[1] and lines[1] ~= "") then return end

                        vim.api.nvim_set_current_win(target_win)
                        pcall(vim.cmd, "Alpha")
                    end, 50)
                end,
            })
        end,
    },
}
