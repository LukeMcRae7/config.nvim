vim.g.mapleader = " "

local h = require("config.treehelpers")

-- NvimTree Toggle / Focus
vim.keymap.set("n", "<leader>fw", vim.cmd.NvimTreeFocus)
vim.keymap.set("n", "<leader>e", vim.cmd.NvimTreeToggle)

-- NvimTree Global Actions
vim.keymap.set("n", "<leader>i", function()
    local node = require("nvim-tree.api").tree.get_node_under_cursor()
    if node then h.add_compile_flags({ h.node_dir(node) }) end
end, { desc = "Add NvimTree node to include path" })

vim.keymap.set("n", "<leader>I", function()
    local node = require("nvim-tree.api").tree.get_node_under_cursor()
    if node then h.add_compile_flags(h.dirs_recursive(h.node_dir(node))) end
end, { desc = "Add NvimTree dir + subdirs to include path" })

vim.keymap.set("n", "<leader>x", function()
    local node = require("nvim-tree.api").tree.get_node_under_cursor()
    if node then h.reveal_in_explorer(node) end
end, { desc = "Reveal NvimTree node in Explorer" })

-- CHANGED: Terminal hotkey is now `tt`
vim.keymap.set("n", "tt", function()
    local node = require("nvim-tree.api").tree.get_node_under_cursor()
    if node then h.open_terminal_at(h.node_dir(node)) end
end, { desc = "Open terminal at NvimTree node" })

-- Jump windows
vim.keymap.set("n", "<A-h>", "<C-w>h", { desc = "Focus left window" })
vim.keymap.set("n", "<A-l>", "<C-w>l", { desc = "Focus right window" })
vim.keymap.set("n", "<A-k>", "<C-w>k", { desc = "Focus upper window" })
vim.keymap.set("n", "<A-j>", "<C-w>j", { desc = "Focus lower window" })

-- Resize windows
vim.keymap.set("n", "<A-Left>", ":vertical resize -2<CR>", { desc = "Resize split narrower" })
vim.keymap.set("n", "<A-Right>", ":vertical resize +2<CR>", { desc = "Resize split wider" })
vim.keymap.set("n", "<A-Up>", ":resize -2<CR>", { desc = "Resize split shorter" })
vim.keymap.set("n", "<A-Down>", ":resize +2<CR>", { desc = "Resize split taller" })

-- Save (Ctrl+S)
vim.keymap.set({ "n", "v" }, "<C-s>", "<cmd>w<CR>", { desc = "Save file" })
vim.keymap.set("i", "<C-s>", "<C-o>:w<CR>", { desc = "Save file" })

-- Delete word before cursor (Ctrl+Backspace)
vim.keymap.set("i", "<C-BS>", "<C-w>", { desc = "Delete word before cursor" })
vim.keymap.set("i", "<C-h>", "<C-w>", { desc = "Delete word before cursor" })

-- Menu
-- Styling (including nested submenus like "Lsp Actions") is handled by the
-- shared, recursive h.style_menu() in treehelpers.lua -- see that file for
-- why a shallow strip-and-reapply loop here isn't enough on its own.
vim.keymap.set("n", "<C-t>", function()
    require("menu").open(h.style_menu("default"))
end, {})

-- mouse users + nvimtree users
vim.keymap.set({ "n", "v" }, "<RightMouse>", function()
    require("menu.utils").delete_old_menus()
    vim.cmd.exec('"normal! \\<LeftMouse>"')

    local buf = vim.api.nvim_win_get_buf(vim.fn.getmousepos().winid)
    if vim.bo[buf].ft == "NvimTree" then
        local node = require("nvim-tree.api").tree.get_node_under_cursor()
        local options = node and h.nvimtree_menu(node) or h.style_menu("nvimtree")
        require("menu").open(options, { mouse = true })
        return
    end

    require("menu").open(h.style_menu("default"), { mouse = true })
end, {})

-- The Ghost Window Fix
vim.api.nvim_create_autocmd("VimEnter", {
    callback = function()
        pcall(function()
            require("menu").open("default")
            vim.defer_fn(function()
                require("menu.utils").delete_old_menus()
            end, 10)
        end)
    end,
})
