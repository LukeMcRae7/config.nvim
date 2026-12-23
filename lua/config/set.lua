-- Leader keys (must load before lazy.nvim)
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Clean Canvas UI
vim.opt.laststatus = 3            -- Single global bottom statusline
vim.opt.winborder = "rounded"     -- Native rounded borders on floats
vim.opt.fillchars = { eob = " " } -- Hide '~' below EOF
vim.opt.termguicolors = true
vim.opt.signcolumn = "yes"
vim.opt.colorcolumn = ""
vim.opt.scrolloff = 8

-- Cursor & Line Numbers (Primeagen style)
vim.opt.guicursor = "n-v-c-sm:block,i-ci-ve:ver25,r-cr-o:hor20"
vim.opt.nu = true
vim.opt.relativenumber = true

-- Indentation (4 spaces default; 2 spaces for web/config/docs via autocmd)
vim.opt.tabstop = 4
vim.opt.softtabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true
vim.opt.smartindent = true
vim.opt.wrap = false

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("nvim_indent_2space", { clear = true }),
  pattern = {
    "javascript", "typescript", "javascriptreact", "typescriptreact",
    "json", "jsonc", "yaml", "markdown", "lua",
  },
  callback = function()
    vim.opt_local.tabstop = 2
    vim.opt_local.softtabstop = 2
    vim.opt_local.shiftwidth = 2
  end,
})

-- Persistent Undo (feeds built-in :Undotree across restarts)
vim.opt.swapfile = false
vim.opt.backup = false
vim.opt.undodir = vim.fn.stdpath("state") .. "/undo"
vim.opt.undofile = true

-- Search, Splits & Responsiveness
vim.opt.hlsearch = false
vim.opt.incsearch = true
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.splitright = true
vim.opt.splitbelow = true
vim.opt.updatetime = 250  -- Responsive CursorHold/gitsigns without constant churn
vim.opt.timeoutlen = 300  -- Crisp keymap response (matches which-key delay)
vim.opt.isfname:append("@-@")

-- Mouse (required for nvzone/menu right-click)
vim.opt.mouse = "a"
vim.opt.mousemodel = "extend"

-- Minimal diagnostics: squiggles only (use <leader>xx or gl to read details)
vim.diagnostic.config({
  virtual_text = false,
  virtual_lines = false,
  signs = false,
  underline = true,
  severity_sort = true,
  update_in_insert = false,
  float = {
    border = "rounded",
    source = "if_many",
  },
})

-- On-demand popup when you actually want to read the squiggle error
vim.keymap.set("n", "gl", vim.diagnostic.open_float, { desc = "Show line diagnostic" })
