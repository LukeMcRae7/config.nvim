return {
    {
        'tpope/vim-fugitive',
    },
    {
        'brenoprata10/nvim-highlight-colors',
        config = function()
            require('nvim-highlight-colors').setup({})
        end
    },
    { "nvim-tree/nvim-web-devicons", opts = {} },
    { "nvzone/volt",                 lazy = true },
    { "nvzone/menu",                 lazy = true },
    { 'stevearc/conform.nvim',       opts = {} },
}
