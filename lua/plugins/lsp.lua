return {
  -- LSP Keymaps on attach (lazy-loaded on file open; routed through Snacks Picker)
  {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
      { "mason-org/mason.nvim", opts = {} },
      {
        "mason-org/mason-lspconfig.nvim",
        opts = function()
          local servers = {
            "clangd",        -- C / C++
            "basedpyright",  -- Python
            "ruff",          -- Python lint/format
            "vtsls",         -- JS / TS
            "jsonls",        -- JSON
            "marksman",      -- Markdown
            "lua_ls",        -- Lua
          }
          if vim.fn.executable("go") == 1 then
            servers[#servers + 1] = "gopls"
          end
          return {
            ensure_installed = servers,
            -- Exclude duplicate servers already installed in Mason so only one attaches per language
            automatic_enable = {
              exclude = { "pyright", "ts_ls" },
            },
          }
        end,
      },
      "saghen/blink.cmp",
    },
    config = function()
      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("nvim_lsp_keymaps", { clear = true }),
        callback = function(ev)
          local map = function(mode, lhs, rhs, desc)
            vim.keymap.set(mode, lhs, rhs, { buffer = ev.buf, desc = desc })
          end
          map("n", "gd", function() Snacks.picker.lsp_definitions() end, "Go to definition")
          map("n", "gD", vim.lsp.buf.declaration, "Go to declaration")
          map("n", "gr", function() Snacks.picker.lsp_references() end, "Go to references")
          map("n", "gi", function() Snacks.picker.lsp_implementations() end, "Go to implementation")
          map("n", "gt", function() Snacks.picker.lsp_type_definitions() end, "Go to type definition")
          map("n", "K", vim.lsp.buf.hover, "Hover documentation")
          map({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, "Code action")
          map("n", "<leader>cr", vim.lsp.buf.rename, "Rename symbol")
          map("n", "]d", function() vim.diagnostic.jump({ count = 1, float = true }) end, "Next diagnostic")
          map("n", "[d", function() vim.diagnostic.jump({ count = -1, float = true }) end, "Prev diagnostic")
        end,
      })
    end,
  },

  -- Rust (handles cargo workspaces, inlay hints & clippy out of the box)
  {
    "mrcjkb/rustaceanvim",
    version = "^6",
    lazy = false,
  },

  -- Java (attaches per-buffer via FileType autocmd with accurate root-dir workspace naming)
  {
    "mfussenegger/nvim-jdtls",
    ft = "java",
    config = function()
      local function attach_jdtls()
        local root_dir = vim.fs.root(0, { "gradlew", "mvnw", "pom.xml", "build.gradle", ".git" })
          or vim.fn.getcwd()
        local project_name = vim.fn.fnamemodify(root_dir, ":t")
        local workspace_dir = vim.fn.stdpath("data") .. "/jdtls-workspace/" .. project_name
        require("jdtls").start_or_attach({
          cmd = { "jdtls", "-data", workspace_dir },
          root_dir = root_dir,
        })
      end

      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("nvim_jdtls_attach", { clear = true }),
        pattern = "java",
        callback = attach_jdtls,
      })
      attach_jdtls()
    end,
  },

  -- Formatting
  {
    "stevearc/conform.nvim",
    event = { "BufWritePre" },
    keys = {
      {
        "<leader>cf",
        function()
          require("conform").format({ async = true, lsp_format = "fallback" })
        end,
        mode = { "n", "v" },
        desc = "Format buffer",
      },
    },
    opts = {
      formatters_by_ft = {
        c = { "clang-format" },
        cpp = { "clang-format" },
        python = { "ruff_format" },
        go = { "gofumpt", "goimports" },
        rust = { "rustfmt" },
        lua = { "stylua" },
        javascript = { "prettierd", "prettier", stop_after_first = true },
        javascriptreact = { "prettierd", "prettier", stop_after_first = true },
        typescript = { "prettierd", "prettier", stop_after_first = true },
        typescriptreact = { "prettierd", "prettier", stop_after_first = true },
        json = { "prettierd", "prettier", stop_after_first = true },
        jsonc = { "prettierd", "prettier", stop_after_first = true },
        markdown = { "prettierd", "prettier", stop_after_first = true },
      },
    },
  },
}
