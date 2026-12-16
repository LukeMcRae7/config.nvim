function _G.nvimtree_add_workspace()
    local api = require("nvim-tree.api")
    local node = api.tree.get_node_under_cursor()
    if not node then return end

    local path = node.absolute_path
    if node.type == "file" then
        path = vim.fn.fnamemodify(path, ":h")
    end
    vim.cmd("WorkspacesAdd " .. path)
    print("Added workspace: " .. path)
end

local function rename_workspace()
    local ws = require("workspaces")
    local current = ws.name()
    if not current then
        vim.notify("No active workspace to rename", vim.log.levels.WARN)
        return
    end

    vim.ui.input({ prompt = "Rename workspace (" .. current .. "): " }, function(new_name)
        if not new_name or new_name == "" then return end

        for _, w in ipairs(ws.get()) do
            if w.name == new_name then
                vim.notify("A workspace named '" .. new_name .. "' already exists", vim.log.levels.ERROR)
                return
            end
        end

        ws.rename(current, new_name)
        vim.notify("Workspace renamed to: " .. new_name, vim.log.levels.INFO)
    end)
end

local function remove_all_workspaces()
    local ws = require("workspaces")
    local all = ws.get()
    if #all == 0 then
        vim.notify("No workspaces to remove", vim.log.levels.INFO)
        return
    end

    vim.ui.select({ "Yes", "No" }, {
        prompt = "Remove ALL workspaces? This cannot be undone.",
    }, function(choice)
        if choice ~= "Yes" then return end
        for _, w in ipairs(all) do
            ws.remove(w.name)
        end
        vim.notify("All workspaces removed", vim.log.levels.WARN)
    end)
end

return {
    {
        "natecraddock/workspaces.nvim",
        config = function()
            local function resolve_dir(p)
                if not p or p == "" then return nil end
                if vim.fn.isdirectory(p) ~= 1 then
                    p = vim.fn.fnamemodify(p, ":h")
                end
                local real = vim.loop.fs_realpath(p) or p
                real = real:gsub("[/\\]+$", "")
                return real
            end

            require("workspaces").setup({
                hooks = {
                    open = function(path)
                        local abs = resolve_dir(path)
                        vim.cmd("cd " .. vim.fn.fnameescape(abs))

                        -- FIXED: Loop through and sync ALL open terminal instances
                        local ok_term, terms = pcall(require, "toggleterm.terminal")
                        if ok_term then
                            for _, term in ipairs(terms.get_all()) do
                                term:change_dir(abs)
                            end
                        end

                        local ok, api = pcall(require, "nvim-tree.api")
                        if ok and api and api.tree and api.tree.open then
                            pcall(vim.cmd, "NvimTreeClose")
                            pcall(vim.cmd, "NvimTreeOpen")
                            pcall(api.tree.reload)
                        else
                            pcall(vim.cmd, "NvimTreeOpen")
                        end
                    end,
                },
            })

            -- Keymaps
            vim.keymap.set("n", "<leader>wa", "<cmd>WorkspacesAdd<CR>", { desc = "Add workspace" })
            vim.keymap.set("n", "<leader>wl", "<cmd>WorkspacesList<CR>", { desc = "List workspaces" })
            vim.keymap.set("n", "<leader>wo", function()
                pcall(vim.cmd, "NvimTreeOpen")
                pcall(vim.cmd, "WorkspacesOpen")
                pcall(vim.cmd, "only")
            end, { desc = "Open workspace after focusing tree" })

            vim.keymap.set("n", "<leader>wd", "<cmd>WorkspacesRemove<CR>", { desc = "Remove workspace" })
            vim.keymap.set("n", "<leader>wr", rename_workspace, { desc = "Rename workspace" })
            vim.keymap.set("n", "<leader>wx", remove_all_workspaces, { desc = "Rename all workspaces" })
        end,
    },
}
