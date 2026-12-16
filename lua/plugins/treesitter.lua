return {
    "nvim-treesitter/nvim-treesitter",
    branch = "master",
    build = ":TSUpdate",
    config = function()
        local configs = require("nvim-treesitter.configs")
        configs.setup({
            highlight = {
                enable = true,
            },
            indent = { enable = true },
            ensure_installed = {
                "c",
                "cpp",
                "python",
                "cmake",
                "lua",
                "javascript",
                "typescript",
                "tsx",
                "java",
                "markdown",        -- ADDED: Required by render-markdown.nvim
                "markdown_inline", -- ADDED: Required by render-markdown.nvim
            },
        })
    end,
}
