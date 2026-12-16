return {
    "akinsho/toggleterm.nvim",
    version = "*",
    config = function()
        require("toggleterm").setup({
            autochdir = false,
            highlights = {
                Normal = {
                    guibg = "#131313", -- Replace with your desired HEX color
                },
            },
        })

        -- OS Detection for adaptive commands
        local is_wsl = vim.fn.has("wsl") == 1
        local is_win = vim.fn.has("win32") == 1

        -- Adaptive Environment Definitions (Default is the first item)
        local environments = {
            { name = "bash", icon = "", cmd = is_win and "wsl.exe" or "bash" },
            { name = "powershell", icon = "󰨊", cmd = is_wsl and "powershell.exe" or (is_win and "powershell" or "pwsh") },
            { name = "cmd", icon = "", cmd = (is_win or is_wsl) and "cmd.exe" or nil },
            { name = "python", icon = "󰌠", cmd = is_win and "python" or "python3" },
            { name = "node", icon = "󰎙", cmd = "node" },
        }

        -- Custom Session State Manager
        local Session = {
            is_open = false,
            layout = "bottom", -- "left", "right", "top", "bottom"
        }

        local function get_layout_cmds(layout)
            if layout == "left" then
                return "topleft 60vsplit", "split"
            elseif layout == "right" then
                return "botright 60vsplit", "split"
            elseif layout == "top" then
                return "topleft 15split", "vsplit"
            elseif layout == "bottom" then
                return "botright 15split", "vsplit"
            end
        end

        -- Define Custom Terminal Colors
        vim.api.nvim_set_hl(0, "CustomTermBg", { bg = "#1c1c22" })                 -- Slightly brighter than editor
        vim.api.nvim_set_hl(0, "WinBarHotkey", { fg = "#5a5a63", bg = "#1c1c22" }) -- Darker hotkey text

        local function setup_term_win(win, term, id)
            vim.api.nvim_win_set_buf(win, term.bufnr)
            term.window = win

            vim.wo[win].number = false
            vim.wo[win].relativenumber = false
            vim.wo[win].signcolumn = "no"
            vim.wo[win].foldcolumn = "0"
            vim.wo[win].spell = false

            -- Set background of winbar and terminal body to match the CustomTermBg
            vim.wo[win].winhl = "Normal:CustomTermBg,WinBar:CustomTermBg,WinBarNC:CustomTermBg"

            local env_str = term.custom_env_display or (environments[1].icon .. " " .. environments[1].name)

            -- Replaced Comment with WinBarHotkey
            vim.wo[win].winbar = string.format(
                "%%#Keyword# 󰆍 TERM %s %%#Normal#| %%#String#%s %%#WinBarHotkey#<spc>tc%%#Normal# | %%#String#󰑓 Reset %%#WinBarHotkey#<spc>tr%%#Normal# | %%#String#󰄶 New %%#WinBarHotkey#<spc>tw%%#Normal# | %%#String#󰖯 Close %%#WinBarHotkey#<spc>tj%%#Normal#",
                id, env_str
            )
        end

        local function close_session()
            local terms = require("toggleterm.terminal").get_all()
            for _, t in ipairs(terms) do
                if t:is_open() then t:close() end
            end
            Session.is_open = false
        end

        local function open_term_in_session(id)
            local terms = require("toggleterm.terminal")
            local term = terms.get(id)

            if not term then
                term = terms.Terminal:new({ id = id, direction = "vertical" })
            end

            if term:is_open() and vim.api.nvim_win_is_valid(term.window) then
                vim.api.nvim_set_current_win(term.window)
                vim.cmd("startinsert")
                return
            end

            if not term.bufnr or not vim.api.nvim_buf_is_valid(term.bufnr) then
                term:spawn()
            end

            local target_win = nil
            if Session.is_open then
                for _, t in ipairs(terms.get_all()) do
                    if t:is_open() and vim.api.nvim_win_is_valid(t.window) then
                        target_win = t.window
                        break
                    end
                end
                if not target_win then
                    Session.is_open = false
                end
            end

            if not Session.is_open then
                local main_cmd = select(1, get_layout_cmds(Session.layout))
                vim.cmd(main_cmd)
                setup_term_win(vim.api.nvim_get_current_win(), term, id)
                Session.is_open = true
            else
                vim.api.nvim_set_current_win(target_win)
                local sub_cmd = select(2, get_layout_cmds(Session.layout))
                vim.cmd(sub_cmd)
                setup_term_win(vim.api.nvim_get_current_win(), term, id)
            end

            vim.cmd("startinsert")
        end

        local function toggle_session(layout)
            if Session.is_open then
                close_session()
            else
                Session.layout = layout
                open_term_in_session(1)
            end
        end

        local function open_next_term()
            if not Session.is_open then
                Session.layout = "bottom"
            end

            local terms = require("toggleterm.terminal")
            local open_ids = {}
            for _, t in ipairs(terms.get_all()) do
                if t:is_open() then open_ids[t.id] = true end
            end

            local next_id = nil
            for i = 1, 3 do
                if not open_ids[i] then
                    next_id = i
                    break
                end
            end

            if next_id then
                open_term_in_session(next_id)
            else
                vim.notify("Session full (3 terminals max)", vim.log.levels.WARN)
            end
        end

        local function switch_term_env(term, env)
            local id = term.id
            local win = term.window
            local was_open = win and vim.api.nvim_win_is_valid(win)
            local scratch = nil

            if was_open then
                scratch = vim.api.nvim_create_buf(false, true)
                vim.api.nvim_win_set_buf(win, scratch)
                term.window = nil
            end

            pcall(function() term:shutdown() end)
            if term.bufnr and vim.api.nvim_buf_is_valid(term.bufnr) then
                pcall(vim.cmd, "bdelete! " .. term.bufnr)
            end

            local terms = require("toggleterm.terminal")
            local new_term = terms.Terminal:new({
                id = id,
                direction = "vertical",
                cmd = env.cmd,
            })
            new_term.custom_env_display = env.icon .. " " .. env.name

            new_term:spawn()

            if was_open then
                setup_term_win(win, new_term, id)
                if scratch and vim.api.nvim_buf_is_valid(scratch) then
                    vim.api.nvim_buf_delete(scratch, { force = true })
                end

                -- FIXED: A 50ms delay guarantees Neovim's background cleanup scripts
                -- are completely finished before we steal the cursor focus back.
                vim.defer_fn(function()
                    if vim.api.nvim_win_is_valid(win) then
                        vim.api.nvim_set_current_win(win)
                        vim.cmd("startinsert")
                    end
                end, 50)
            end
        end

        local function get_current_term()
            local current_buf = vim.api.nvim_get_current_buf()
            local terms = require("toggleterm.terminal").get_all()
            for _, t in ipairs(terms) do
                if t.bufnr == current_buf then return t end
            end
            return nil
        end

        local function change_env()
            local current_term = get_current_term()
            if not current_term then
                vim.notify("Must be focused on a terminal window to change environment", vim.log.levels.WARN)
                return
            end

            local env_opts = {}
            for _, env in ipairs(environments) do
                table.insert(env_opts, env.icon .. " " .. env.name)
            end

            vim.ui.select(env_opts, { prompt = "󰆍 Select Environment:" }, function(choice, idx)
                if not choice or not idx then return end

                local selected_env = environments[idx]
                if not selected_env.cmd then
                    vim.notify("Environment '" .. selected_env.name .. "' is not supported on this OS",
                        vim.log.levels.ERROR)
                    return
                end

                switch_term_env(current_term, selected_env)
            end)
        end

        local function reset_current_terminal()
            local current_term = get_current_term()
            if not current_term then
                vim.notify("Must be focused on a terminal window to reset", vim.log.levels.WARN)
                return
            end

            switch_term_env(current_term, environments[1])
            vim.notify("Terminal " .. current_term.id .. " reset to default", vim.log.levels.INFO)
        end

        _G.ToggleTerm_OpenDir = function(dir)
            if not Session.is_open then
                Session.layout = "bottom"
            end
            open_term_in_session(1)
            local term = require("toggleterm.terminal").get(1)
            if term then term:change_dir(dir) end
        end

        -- Main Session Keymaps
        vim.keymap.set("n", "<leader>th", function() toggle_session("left") end,
            { desc = "Toggle vertical session (left)" })
        vim.keymap.set("n", "<leader>tl", function() toggle_session("right") end,
            { desc = "Toggle vertical session (right)" })
        vim.keymap.set("n", "<leader>tk", function() toggle_session("top") end,
            { desc = "Toggle horizontal session (top)" })
        vim.keymap.set("n", "<leader>tj", function() toggle_session("bottom") end,
            { desc = "Toggle horizontal session (bottom)" })

        -- Window Management Keymaps
        vim.keymap.set("n", "<leader>tw", open_next_term, { desc = "Open next terminal in session" })
        vim.keymap.set("n", "<leader>tc", change_env, { desc = "Change terminal environment" })
        vim.keymap.set("n", "<leader>tr", reset_current_terminal, { desc = "Reset active terminal to default" })

        for i = 1, 3 do
            vim.keymap.set("n", "<leader>t" .. i, function() open_term_in_session(i) end,
                { desc = "Focus Terminal " .. i })
        end

        -- Exit terminal mode
        vim.keymap.set("t", "<esc>", [[<C-\><C-n>]], { desc = "Exit terminal mode" })
    end,
}
