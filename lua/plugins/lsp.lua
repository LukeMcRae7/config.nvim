return {
    "neovim/nvim-lspconfig",
    dependencies = {
        "williamboman/mason.nvim",
        "williamboman/mason-lspconfig.nvim",
        -- Autocompletion
        "hrsh7th/nvim-cmp",
        "hrsh7th/cmp-buffer",
        "hrsh7th/cmp-path",
        "saadparwaiz1/cmp_luasnip",
        "hrsh7th/cmp-nvim-lsp",
        "hrsh7th/cmp-nvim-lua",
        -- Snippets
        "L3MON4D3/LuaSnip",
        "rafamadriz/friendly-snippets",
    },
    config = function()
        local autoformat_filetypes = {
            "lua",
        }

        -- clangd has no code action that adds a missing search directory to its
        -- include path (it can't parse a header it can't find, so there's
        -- nothing to build a fix from -- see clangd/clangd#937). This is the
        -- practical equivalent: prompts for a directory, appends it to
        -- compile_flags.txt in the project root, and restarts clangd so it
        -- picks the change up immediately.
        local function add_clangd_include_path()
            vim.ui.input({ prompt = "Include directory to add: ", completion = "dir" }, function(dir)
                if not dir or dir == "" then
                    return
                end
                dir = vim.fn.fnamemodify(dir, ":p"):gsub("/$", "")

                local flags_file = vim.fn.getcwd() .. "/compile_flags.txt"
                local f = io.open(flags_file, "a")
                if not f then
                    vim.notify("Could not open " .. flags_file, vim.log.levels.ERROR)
                    return
                end
                f:write("-I" .. dir .. "\n")
                f:close()

                vim.notify("Added -I" .. dir .. " to compile_flags.txt, restarting clangd")
                vim.cmd("LspRestart")
            end)
        end

        -- Global (not gated behind LspAttach) so these keys are never left
        -- completely unmapped -- an unmapped <leader>c* falls straight through
        -- to vim's own "c" (change) operator, which is confusing to debug.
        -- These check for an attached client themselves and say so plainly if
        -- there isn't one, instead of silently doing nothing.
        vim.keymap.set({ "n", "x" }, "<leader>ca", function()
            if #vim.lsp.get_clients({ bufnr = 0 }) == 0 then
                vim.notify("No LSP client attached to this buffer", vim.log.levels.WARN)
                return
            end
            vim.lsp.buf.code_action()
        end, { desc = "Code actions" })

        vim.keymap.set("n", "<leader>ci", function()
            if #vim.lsp.get_clients({ bufnr = 0, name = "clangd" }) == 0 then
                vim.notify("No clangd client attached to this buffer", vim.log.levels.WARN)
                return
            end
            add_clangd_include_path()
        end, { desc = "Add include path (clangd)" })

        vim.api.nvim_create_autocmd("LspAttach", {
            callback = function(args)
                local client = vim.lsp.get_client_by_id(args.data.client_id)
                if not client then
                    return
                end
                if vim.tbl_contains(autoformat_filetypes, vim.bo.filetype) then
                    vim.api.nvim_create_autocmd("BufWritePre", {
                        buffer = args.buf,
                        callback = function()
                            vim.lsp.buf.format({
                                formatting_options = { tabSize = 4, insertSpaces = true },
                                bufnr = args.buf,
                                id = client.id,
                            })
                        end,
                    })
                end
            end,
        })

        -- Add borders to floating windows
        vim.lsp.handlers["textDocument/hover"] = vim.lsp.with(vim.lsp.handlers.hover, { border = "rounded" })
        vim.lsp.handlers["textDocument/signatureHelp"] =
            vim.lsp.with(vim.lsp.handlers.signature_help, { border = "rounded" })

        -- Configure error/warnings interface
        vim.diagnostic.config({
            virtual_text = true,
            severity_sort = true,
            float = {
                style = "minimal",
                border = "rounded",
                header = "",
                prefix = "",
            },
            signs = {
                text = {
                    [vim.diagnostic.severity.ERROR] = "✘",
                    [vim.diagnostic.severity.WARN] = "▲",
                    [vim.diagnostic.severity.HINT] = "⚑",
                    [vim.diagnostic.severity.INFO] = "»",
                },
            },
        })

        local lspconfig_defaults = require("lspconfig").util.default_config
        lspconfig_defaults.capabilities = vim.tbl_deep_extend(
            "force",
            lspconfig_defaults.capabilities,
            require("cmp_nvim_lsp").default_capabilities()
        )

        vim.api.nvim_create_autocmd("LspAttach", {
            callback = function(event)
                local opts = { buffer = event.buf }

                vim.keymap.set("n", "K", "<cmd>lua vim.lsp.buf.hover()<cr>", opts)
                vim.keymap.set("n", "gd", "<cmd>lua vim.lsp.buf.definition()<cr>", opts)
                vim.keymap.set("n", "gD", "<cmd>lua vim.lsp.buf.declaration()<cr>", opts)
                vim.keymap.set("n", "gi", "<cmd>lua vim.lsp.buf.implementation()<cr>", opts)
                vim.keymap.set("n", "go", "<cmd>lua vim.lsp.buf.type_definition()<cr>", opts)
                vim.keymap.set("n", "gr", "<cmd>lua vim.lsp.buf.references()<cr>", opts)
                vim.keymap.set("n", "gs", "<cmd>lua vim.lsp.buf.signature_help()<cr>", opts)
                vim.keymap.set("n", "gl", "<cmd>lua vim.diagnostic.open_float()<cr>", opts)
                vim.keymap.set("n", "<F2>", "<cmd>lua vim.lsp.buf.rename()<cr>", opts)
                vim.keymap.set({ "n", "x" }, "<F3>", "<cmd>lua vim.lsp.buf.format({async = true})<cr>", opts)
                vim.keymap.set("n", "<F4>", "<cmd>lua vim.lsp.buf.code_action()<cr>", opts)
            end,
        })

        require("mason").setup({})
        require("mason-lspconfig").setup({
            ensure_installed = {
                "lua_ls",
                "clangd", -- C / C++ -- this was missing entirely, which is why
                -- go-to-definition and code actions never worked in .c/.cpp files:
                -- no LSP client was ever attaching to them.
                "pyright", -- Python
                -- Dropped intelephense/ts_ls/eslint (PHP + JS/TS) -- these are what
                -- were failing to install and erroring on every boot. They're
                -- unrelated to C/C++/Python; add them back below if you pick up
                -- JS/TS or PHP work later:
                -- "intelephense", "ts_ls", "eslint",
                -- Note: jdtls (Java) is managed by nvim-jdtls in java.lua, not here
            },
            handlers = {
                -- Default handler for all servers
                function(server_name)
                    require("lspconfig")[server_name].setup({})
                end,

                -- lua_ls needs special config for Neovim globals
                lua_ls = function()
                    require("lspconfig").lua_ls.setup({
                        settings = {
                            Lua = {
                                runtime = {
                                    version = "LuaJIT",
                                },
                                diagnostics = {
                                    globals = { "vim" },
                                },
                                workspace = {
                                    library = { vim.env.VIMRUNTIME },
                                },
                            },
                        },
                    })
                end,
            },
        })

        local cmp = require("cmp")
        require("luasnip.loaders.from_vscode").lazy_load()
        vim.opt.completeopt = { "menu", "menuone", "noselect" }

        cmp.setup({
            preselect = "item",
            completion = {
                completeopt = "menu,menuone,noinsert",
            },
            window = {
                documentation = cmp.config.window.bordered(),
            },
            sources = {
                { name = "path" },
                { name = "nvim_lsp" },
                { name = "buffer",  keyword_length = 3 },
                { name = "luasnip", keyword_length = 2 },
            },
            snippet = {
                expand = function(args)
                    require("luasnip").lsp_expand(args.body)
                end,
            },
            formatting = {
                fields = { "abbr", "menu", "kind" },
                format = function(entry, item)
                    local n = entry.source.name
                    if n == "nvim_lsp" then
                        item.menu = "[LSP]"
                    else
                        item.menu = string.format("[%s]", n)
                    end
                    return item
                end,
            },
            mapping = cmp.mapping.preset.insert({
                ["<CR>"] = cmp.mapping.confirm({ select = false }),
                ["<C-f>"] = cmp.mapping.scroll_docs(5),
                ["<C-u>"] = cmp.mapping.scroll_docs(-5),

                ["<C-e>"] = cmp.mapping(function(fallback)
                    if cmp.visible() then
                        cmp.abort()
                    else
                        cmp.complete()
                    end
                end),

                -- Tab: accept Supermaven AI suggestion if present, otherwise use cmp
                ["<Tab>"] = cmp.mapping(function(fallback)
                    local supermaven_ok, suggestion = pcall(require, "supermaven-nvim.completion_preview")
                    if supermaven_ok and suggestion.has_suggestion() then
                        suggestion.on_accept_suggestion()
                        return
                    end

                    local col = vim.fn.col(".") - 1
                    if cmp.visible() then
                        cmp.select_next_item({ behavior = "select" })
                    elseif col == 0 or vim.fn.getline("."):sub(col, col):match("%s") then
                        fallback()
                    else
                        cmp.complete()
                    end
                end, { "i", "s" }),

                ["<S-Tab>"] = cmp.mapping.select_prev_item({ behavior = "select" }),

                ["<C-d>"] = cmp.mapping(function(fallback)
                    local luasnip = require("luasnip")
                    if luasnip.jumpable(1) then
                        luasnip.jump(1)
                    else
                        fallback()
                    end
                end, { "i", "s" }),

                ["<C-b>"] = cmp.mapping(function(fallback)
                    local luasnip = require("luasnip")
                    if luasnip.jumpable(-1) then
                        luasnip.jump(-1)
                    else
                        fallback()
                    end
                end, { "i", "s" }),
            }),
        })
    end,
}
