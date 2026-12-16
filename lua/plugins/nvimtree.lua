return {
    "nvim-tree/nvim-tree.lua",
    version = "*",
    lazy = false,
    dependencies = {
        "nvim-tree/nvim-web-devicons",
    },
    config = function()
        -- nvim-tree plugin config (where you configure nvim-tree.lua)
        require("nvim-tree").setup({
            -- make the tree follow changes to the current working directory
            sync_root_with_cwd = true,
            respect_buf_cwd = true,

            -- optionally also update tree root when focused file changes
            update_focused_file = {
                enable = true,
                update_root = {
                    enable = true,
                },
            },

            -- other options you already have can live here...
        })
    end,
}
