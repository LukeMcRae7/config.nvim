vim.g.mapleader = " "

-- NvimTree
vim.keymap.set("n", "<leader>fw", vim.cmd.NvimTreeFocus)
vim.keymap.set("n", "<leader>e", vim.cmd.NvimTreeToggle)

-- Jump windows
vim.keymap.set("n", "<leader>h", "<C-w>h", { desc = "Focus left window" })
vim.keymap.set("n", "<leader>l", "<C-w>l", { desc = "Focus right window" })
vim.keymap.set("n", "<leader>k", "<C-w>k", { desc = "Focus upper window" })
vim.keymap.set("n", "<leader>j", "<C-w>j", { desc = "Focus lower window" })

-- Resize windows
vim.keymap.set("n", "<A-Left>", ":vertical resize -2<CR>", { desc = "Resize split narrower" })
vim.keymap.set("n", "<A-Right>", ":vertical resize +2<CR>", { desc = "Resize split wider" })
vim.keymap.set("n", "<A-Up>", ":resize -2<CR>", { desc = "Resize split shorter" })
vim.keymap.set("n", "<A-Down>", ":resize +2<CR>", { desc = "Resize split taller" })

-- Auto enter insert mode when focusing ToggleTerm
vim.api.nvim_create_autocmd({ "TermOpen", "BufEnter" }, {
    pattern = "term://*toggleterm#*",
    callback = function()
        if vim.bo.buftype == "terminal" then
            vim.cmd("startinsert")
        end
    end,
})

-- Menu
vim.keymap.set("n", "<C-t>", function()
    require("menu").open("default")
end, {})

-- mouse users + nvimtree users!
vim.keymap.set({ "n", "v" }, "<RightMouse>", function()
    require("menu.utils").delete_old_menus()

    vim.cmd.exec '"normal! \\<RightMouse>"'

    -- clicked buf
    local buf = vim.api.nvim_win_get_buf(vim.fn.getmousepos().winid)
    local options = vim.bo[buf].ft == "NvimTree" and "nvimtree" or "default"

    require("menu").open(options, { mouse = true })
end, {})

-- return to home screen alias
vim.api.nvim_create_user_command("Home", function()
    vim.cmd("only")
    vim.cmd("Alpha")
end, { desc = "Return to dashboard" })
vim.keymap.set("c", "home", "Home", { noremap = true })
