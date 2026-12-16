return {
    {
        "navarasu/onedark.nvim",
        lazy = false,
        priority = 1000,
        config = function()
            require('onedark').setup({
                -- 'darker' provides the slightly less saturated, deeper version of One Dark you requested
                style = 'darker',
                transparent = false,
                term_colors = true,
                ending_tildes = false,
                cmp_itemkind_reverse = false,

                -- Inject your base VSCode hex colors
                colors = {
                    bg0 = "#1a1a1d", -- editor.background
                    bg1 = "#1f1f24", -- sideBar.background
                    bg2 = "#212127", -- status/tabs
                    bg3 = "#292931", -- selections/hovers
                    bg_d = "#1a1a1d",

                    fg = "#cfcfcf",         -- editorCursor.foreground
                    grey = "#898994",       -- editorLineNumber.foreground
                    light_grey = "#bbbbc9", -- activeForeground
                },

                -- Map your exact VSCode UI elements to Neovim highlights
                highlights = {


                    -- Tree Hover/Selection Background
                    NvimTreeCursorLine = { bg = "#292931" },

                    -- Line Numbers
                    -- LineNr = { fg = "#898994", bg = "#1a1a1d" },
                    -- CursorLineNr = { fg = "#bbbbc9", bg = "#1a1a1d", fmt = "bold" },
                    LineNr = { fg = "$grey", bg = "$bg0" },
                    CursorLineNr = { fg = "$light_grey", bg = "$bg0", fmt = "bold" },

                    -- -- Selections & Cursor (Darkened Visual Selection)
                    -- Visual = { bg = "#26262d" },
                    CursorLine = { bg = "#1f1f24" },
                    Cursor = { fg = "#000000", bg = "#cfcfcf" },

                    -- -- Menus and Floating Windows
                    Pmenu = { bg = "#1e1e24" },
                    PmenuSel = { bg = "#292931" },
                    -- NormalFloat = { bg = "#1e1e24" },
                    -- FloatBorder = { fg = "#292931", bg = "#1e1e24" },
                    -- MenuNormal = { bg = "#1e1e24", fg = "#cfcfcf" },
                    MenuSel = { bg = "#292931", fg = "#cfcfcf", fmt = "bold" },
                    -- MenuBorder = { fg = "#292931" },
                    MenuDelete = { fg = "#e06c75" }, -- Red: destructive actions
                    MenuAccent = { fg = "#61afef" }, -- Blue: Lsp Actions + Open in terminal

                    -- Dividers and right-aligned keybind hints in menus.
                    -- nvzone/menu is built on nvzone/volt, which manages its
                    -- own small set of highlight groups (CommentFg,
                    -- ExLightGrey, etc.) derived from Comment/Normal/diff
                    -- colors, and re-applies them unconditionally on every
                    -- session's first menu open -- even over ones you've
                    -- already set (open upstream bug: nvzone/volt PR #14).
                    -- We redirect those groups at the window level instead
                    -- of fighting that; MenuHint just needs to exist here.
                    -- MenuHint = { fg = "#5a5a63" }, -- darker than MenuNormal's fg on purpose

                    -- Tabs & Statusline
                    TabLine = { bg = "#212127", fg = "#898994" },
                    TabLineFill = { bg = "#212127" },
                    TabLineSel = { bg = "#19191d", fg = "#cfcfcf", fmt = "bold" },
                    StatusLine = { bg = "#212127" },
                    StatusLineNC = { bg = "#212127" },
                },
            })
            -- setup must be called before loading
            vim.cmd("colorscheme onedark")
        end,
    },

    -- Kept as an alternative
    {
        "folke/tokyonight.nvim",
        lazy = true,
    },

    {
        "nvim-lualine/lualine.nvim",
        dependencies = {
            "nvim-tree/nvim-web-devicons",
        },
        opts = {
            options = {
                theme = "auto",
            },
            sections = {
                lualine_x = {
                    function()
                        local ok, ecu = pcall(require, "esx-compiler")
                        if not ok then
                            return ""
                        end
                        return ecu.statusline()
                    end,
                    "encoding",
                    "fileformat",
                    "filetype",
                },
            },
        },
    },
}
