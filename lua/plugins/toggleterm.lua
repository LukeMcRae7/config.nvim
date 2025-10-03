return {
    {
        "akinsho/toggleterm.nvim",
        version = "*",
        config = true,
    },

    -- Keymaps
    vim.keymap.set("n", "<leader>t", vim.cmd.ToggleTerm), -- correct spelling
    vim.keymap.set("t", "<esc>", [[<C-\><C-n>]]),         -- exit terminal mode
}
