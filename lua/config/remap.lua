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

-- Standard editor QoL: Ctrl+S saves, Ctrl+Backspace deletes word, Ctrl+C acts like Esc
map({ "i", "x", "n", "s" }, "<C-s>", "<cmd>w<CR>", { desc = "Save file" })
map("i", "<C-BS>", "<C-w>", { desc = "Delete word backwards" })
map("i", "<C-h>", "<C-w>", { desc = "Delete word backwards (terminal BS)" })
map("c", "<C-BS>", "<C-w>", { desc = "Delete word backwards" })
map("i", "<C-c>", "<Esc>")

-- Search-and-replace word under cursor & chmod +x
map("n", "<leader>s", [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]], { desc = "Replace word under cursor" })
map("n", "<leader>cx", function()
  local file = vim.fn.expand("%:p")
  if file == "" then
    vim.notify("No file associated with buffer", vim.log.levels.WARN)
    return
  end
  vim.fn.system({ "chmod", "+x", file })
  if vim.v.shell_error == 0 then
    vim.notify("Marked executable: " .. vim.fn.expand("%:t"), vim.log.levels.INFO)
  else
    vim.notify("chmod +x failed for: " .. file, vim.log.levels.ERROR)
  end
end, { desc = "Make file executable" })

-- Directional Splits (<leader>h/j/k/l)
map("n", "<leader>h", "<cmd>leftabove vsplit<CR>", { desc = "Split left" })
map("n", "<leader>j", "<cmd>rightbelow split<CR>", { desc = "Split down" })
map("n", "<leader>k", "<cmd>leftabove split<CR>", { desc = "Split up" })
map("n", "<leader>l", "<cmd>rightbelow vsplit<CR>", { desc = "Split right" })

-- Window Focus Navigation (Alt + h/j/k/l in Normal & Terminal modes)
map("n", "<A-h>", "<C-w>h", { desc = "Focus left window" })
map("n", "<A-j>", "<C-w>j", { desc = "Focus lower window" })
map("n", "<A-k>", "<C-w>k", { desc = "Focus upper window" })
map("n", "<A-l>", "<C-w>l", { desc = "Focus right window" })
map("t", "<A-h>", "<C-\\><C-n><C-w>h", { desc = "Focus left window" })
map("t", "<A-j>", "<C-\\><C-n><C-w>j", { desc = "Focus lower window" })
map("t", "<A-k>", "<C-\\><C-n><C-w>k", { desc = "Focus upper window" })
map("t", "<A-l>", "<C-\\><C-n><C-w>l", { desc = "Focus right window" })

-- Window Resize (Alt + Arrow keys in Normal & Terminal modes)
map({ "n", "t" }, "<A-Up>", "<cmd>resize +2<CR>", { desc = "Increase window height" })
map({ "n", "t" }, "<A-Down>", "<cmd>resize -2<CR>", { desc = "Decrease window height" })
map({ "n", "t" }, "<A-Left>", "<cmd>vertical resize -2<CR>", { desc = "Decrease window width" })
map({ "n", "t" }, "<A-Right>", "<cmd>vertical resize +2<CR>", { desc = "Increase window width" })

-- Quickfix navigation
map("n", "]q", "<cmd>cnext<CR>zz", { desc = "Next quickfix item" })
map("n", "[q", "<cmd>cprev<CR>zz", { desc = "Prev quickfix item" })

-- Built-in Neovim 0.12 Undotree (lazy-loaded optional pack)
map("n", "<leader>uu", function()
  if vim.fn.exists(":Undotree") == 0 then
    vim.cmd.packadd("nvim.undotree")
  end
  vim.cmd.Undotree()
end, { desc = "Toggle Undotree" })
