return {
    {
        "nvim-focus/focus.nvim",
        version = false,
        config = function()
            require("focus").setup({
                enable = true, -- Enable module
                commands = true, -- Create Focus commands
                autoresize = {
                    enable = false, -- Don't auto-resize splits
                },
            })

            -- Split management, mirrors your <A-h/j/k/l> window-jump mnemonic
            -- NOTE: this used to live on bare `;`, which silently ate vim's
            -- built-in "repeat last f/F/t/T find" motion -- a pretty commonly
            -- used one in C/C++ (f(, f;, t)). Moved it to <leader>s* instead so
            -- `;` goes back to being a normal motion.
            vim.keymap.set("n", "<leader>sh", vim.cmd.FocusSplitLeft, { desc = "Split left" })
            vim.keymap.set("n", "<leader>sl", vim.cmd.FocusSplitRight, { desc = "Split right" })
            vim.keymap.set("n", "<leader>sk", vim.cmd.FocusSplitUp, { desc = "Split up" })
            vim.keymap.set("n", "<leader>sj", vim.cmd.FocusSplitDown, { desc = "Split down" })
            vim.keymap.set("n", "<leader>s=", vim.cmd.FocusEqualise, { desc = "Equalize splits" })
            vim.keymap.set("n", "<leader>sm", vim.cmd.FocusMaxOrEqual, { desc = "Maximize/equalize toggle" })
            vim.keymap.set("n", "<leader>sx", "<cmd>close<CR>", { desc = "Close current split" })
        end,
    },
}
