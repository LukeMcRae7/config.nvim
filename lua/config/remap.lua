local map = vim.keymap.set

-- Move highlighted lines up/down with auto-indent
map("v", "J", ":m '>+1<CR>gv=gv", { desc = "Move selection down" })
map("v", "K", ":m '<-2<CR>gv=gv", { desc = "Move selection up" })

-- Anchored line joins & centered jumps
map("n", "J", "mzJ`z", { desc = "Join line below (keep cursor)" })
map("n", "<C-d>", "<C-d>zz", { desc = "Half-page down (centered)" })
map("n", "<C-u>", "<C-u>zz", { desc = "Half-page up (centered)" })
map("n", "n", "nzzzv", { desc = "Next search result (centered)" })
map("n", "N", "Nzzzv", { desc = "Prev search result (centered)" })

-- Void register paste & delete (preserves yank register)
map("x", "<leader>p", [["_dP]], { desc = "Paste over without yanking" })
map({ "n", "v" }, "<leader>d", [["_d]], { desc = "Delete to void register" })

-- Separate Vim register from System clipboard
map({ "n", "v" }, "<leader>y", [["+y]], { desc = "Yank to system clipboard" })
map("n", "<leader>Y", [["+Y]], { desc = "Yank line to system clipboard" })

-- Visual block <C-c> behaves like <Esc>
map("i", "<C-c>", "<Esc>")

-- Search-and-replace word under cursor & chmod +x
map("n", "<leader>s", [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]], { desc = "Replace word under cursor" })
map("n", "<leader>x", "<cmd>!chmod +x %<CR>", { silent = true, desc = "Make file executable" })

-- Directional Splits (<leader>h/j/k/l)
map("n", "<leader>h", "<cmd>leftabove vsplit<CR>", { desc = "Split left" })
map("n", "<leader>j", "<cmd>rightbelow split<CR>", { desc = "Split down" })
map("n", "<leader>k", "<cmd>leftabove split<CR>", { desc = "Split up" })
map("n", "<leader>l", "<cmd>rightbelow vsplit<CR>", { desc = "Split right" })

-- Window Focus Navigation (Alt + Arrow keys in Normal & Terminal modes)
map({ "n", "t" }, "<A-Left>", "<C-\\><C-n><C-w>h", { desc = "Focus left window" })
map({ "n", "t" }, "<A-Down>", "<C-\\><C-n><C-w>j", { desc = "Focus lower window" })
map({ "n", "t" }, "<A-Up>", "<C-\\><C-n><C-w>k", { desc = "Focus upper window" })
map({ "n", "t" }, "<A-Right>", "<C-\\><C-n><C-w>l", { desc = "Focus right window" })

-- Quickfix navigation
map("n", "]q", "<cmd>cnext<CR>zz", { desc = "Next quickfix item" })
map("n", "[q", "<cmd>cprev<CR>zz", { desc = "Prev quickfix item" })

-- Built-in Neovim 0.13 Undotree
map("n", "<leader>uu", "<cmd>Undotree<CR>", { desc = "Toggle Undotree" })

-- Note: 'Q' and 'zq' are left unmapped for Neovim 0.13 native multicursors!
