return {
    {
        "akinsho/toggleterm.nvim",
        version = "*",
        config = function()
            require('toggleterm').setup {
                autochdir = true,
            }
        end,
    },

    -- Keymaps
    vim.keymap.set("n", "<leader>t", vim.cmd.ToggleTerm), -- correct spelling
    vim.keymap.set("t", "<esc>", [[<C-\><C-n>]]),         -- exit terminal mode
}
