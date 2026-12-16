return {
    "folke/which-key.nvim",
    event = "VeryLazy",
    config = function()
        local wk = require("which-key")
        wk.setup({
            preset = "modern", -- clean popup style similar to NvChad
            delay = 300,       -- ms before popup appears
            icons = {
                mappings = true,
                keys = {
                    Space = "󱁐 ",
                },
            },
            win = {
                border = "rounded",
            },
        })
        -- Register group names (these label the sections in the popup)
        wk.add({
            -- Groups
            { "<leader>f",  group = "Find / File" },
            { "<leader>j",  group = "Java" },
            { "<leader>r",  group = "Run" },
            { "<leader>w",  group = "Workspace" },
            { "<leader>m",  group = "Markdown" },
            { "<leader>s",  group = "Split" },
            { "<leader>c",  group = "Code" },
            -- File tree
            { "<leader>e",  desc = "Toggle file tree" },
            { "<leader>fw", desc = "Focus file tree" },
            -- Telescope
            { "<leader>ff", desc = "Find files" },
            { "<leader>fg", desc = "Live grep" },
            { "<leader>fb", desc = "Buffers" },
            { "<leader>fh", desc = "Help tags" },
            { "<leader>fl", desc = "Harpoon list" },
            { "<leader>fd", desc = "LSP definitions (telescope)" },
            { "<leader>fr", desc = "LSP references (telescope)" },
            -- Harpoon
            { "<leader>a",  desc = "Harpoon: add file" },
            -- Terminal
            { "<leader>t",  desc = "Toggle terminal" },
            -- Split management (focus.nvim)
            { "<leader>sh", desc = "Split left" },
            { "<leader>sl", desc = "Split right" },
            { "<leader>sk", desc = "Split up" },
            { "<leader>sj", desc = "Split down" },
            { "<leader>s=", desc = "Equalize splits" },
            { "<leader>sm", desc = "Maximize/equalize toggle" },
            { "<leader>sx", desc = "Close split" },
            -- Code runner
            { "<leader>rr", desc = "Run (filetype)" },
            { "<leader>rf", desc = "Run file" },
            { "<leader>rc", desc = "Close runner" },
            -- Markdown
            { "<leader>mp", desc = "Markdown preview" },
            -- Workspaces
            { "<leader>wa", desc = "Add workspace" },
            { "<leader>wl", desc = "List workspaces" },
            { "<leader>wo", desc = "Open workspace" },
            { "<leader>wd", desc = "Remove workspace" },
            { "<leader>wr", desc = "Rename workspace" },
            { "<leader>wx", desc = "Remove all workspaces" },
            -- Java (only show in java files)
            { "<leader>jo", desc = "Organize imports" },
            { "<leader>jv", desc = "Extract variable" },
            { "<leader>jc", desc = "Extract constant" },
            { "<leader>jm", desc = "Extract method" },
            -- LSP (shown when LSP is attached)
            { "<F2>",       desc = "Rename symbol" },
            { "<F3>",       desc = "Format file" },
            { "<F4>",       desc = "Code actions (generate getters, constructors...)" },
            { "<leader>ca", desc = "Code actions" },
            { "<leader>ci", desc = "Add include path (clangd, C/C++ only)" },
            { "<leader>cf", desc = "Find header & add its path (clangd, C/C++ only)" },
        })
    end,
}
