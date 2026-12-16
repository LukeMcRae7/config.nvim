return {
    {
        "nvim-focus/focus.nvim",
        version = false,
        config = function()
            require("focus").setup({
                enable = true, -- Enable module
                commands = true, -- Create Focus commands
                autoresize = {
                    enable = false, -- Don’t auto-resize splits
                },
            })

            -- Keymap
            vim.keymap.set("n", ";", vim.cmd.FocusSplitRight)
        end,
    },
}
