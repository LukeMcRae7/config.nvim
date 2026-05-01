local node_bin = vim.fn.system("which node 2>/dev/null"):gsub("%s+", "")
if node_bin ~= "" then
    vim.env.PATH = vim.fn.fnamemodify(node_bin, ":h") .. ":" .. vim.env.PATH
end
vim.opt.number = true
vim.opt.cursorline = true
vim.opt.relativenumber = true
vim.opt.shiftwidth = 4
