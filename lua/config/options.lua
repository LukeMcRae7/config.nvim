local node_bin = vim.fn.system("which node 2>/dev/null"):gsub("%s+", "")
if node_bin ~= "" then
    vim.env.PATH = vim.fn.fnamemodify(node_bin, ":h") .. ":" .. vim.env.PATH
end

vim.opt.termguicolors = true
vim.opt.number = true
vim.opt.cursorline = true
vim.opt.relativenumber = true

vim.opt.shiftwidth = 4
vim.opt.tabstop = 4
vim.opt.softtabstop = 4
vim.opt.expandtab = true

vim.opt.mouse = "a"
-- ADDED: Disables Neovim's native right-click popup so it doesn't overlap with nvzone/menu
vim.opt.mousemodel = "extend"

vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.scrolloff = 8
vim.opt.clipboard = "unnamedplus"
vim.opt.wrap = false
