return {
    "nvim-tree/nvim-tree.lua",
    version = "*",
    lazy = false,
    dependencies = {
        "nvim-tree/nvim-web-devicons",
        "akinsho/toggleterm.nvim",
    },
    config = function()
        local h = require("config.treehelpers")

        local function on_attach(bufnr)
            local api = require("nvim-tree.api")
            api.config.mappings.default_on_attach(bufnr)

            local function opts(desc)
                return { desc = "nvim-tree: " .. desc, buffer = bufnr, noremap = true, silent = true, nowait = true }
            end

            -- The only buffer-local mapping needed is the NvimTree native <C-t> (tab open) override
            vim.keymap.set("n", "<C-t>", function()
                local node = api.tree.get_node_under_cursor()
                local options = node and h.nvimtree_menu(node) or h.style_menu("nvimtree")
                require("menu").open(options)
            end, opts("Open NvimTree right-click menu"))
        end

        require("nvim-tree").setup({
            on_attach = on_attach,
            sync_root_with_cwd = true,
            respect_buf_cwd = true,
            update_focused_file = {
                enable = true,
                update_root = {
                    enable = true,
                },
            },
        })
    end,
}
