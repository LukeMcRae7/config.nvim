return {
    {
        "mfussenegger/nvim-dap",
        lazy = true,                             -- Load only when debugging is initiated
        dependencies = {
            "rcarriga/nvim-dap-ui",              -- For a visual debugger UI
            "theHamsta/nvim-dap-virtual-text",   -- To display variable values inline
            "nvim-telescope/telescope-dap.nvim", -- Optional: for Telescope integration
        },
        -- ... other configuration for nvim-dap ...
    },
    { "rcarriga/nvim-dap-ui", dependencies = { "mfussenegger/nvim-dap", "nvim-neotest/nvim-nio" } },
}
