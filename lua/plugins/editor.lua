return {
  -- File Tree (opens at project root to avoid "File not in cwd?" prompts; auto-closes on open)
  {
    "nvim-neo-tree/neo-tree.nvim",
    branch = "v3.x",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-tree/nvim-web-devicons",
      "MunifTanjim/nui.nvim",
    },
    keys = {
      {
        "<leader>e",
        function()
          local root = vim.fs.root(0, { ".git", "Makefile", "Cargo.toml", "go.mod", "pom.xml", "build.gradle", "package.json" })
            or vim.fn.expand("%:p:h")
          require("neo-tree.command").execute({
            toggle = true,
            dir = (root and root ~= "") and root or vim.fn.getcwd(),
          })
        end,
        desc = "Toggle file explorer (project root)",
      },
    },
    opts = {
      close_if_last_window = true,
      window = { width = 32 },
      filesystem = {
        bind_to_cwd = false,
        follow_current_file = { enabled = true, leave_dirs_open = false },
        hijack_netrw_behavior = "open_default",
      },
      event_handlers = {
        {
          event = "file_opened",
          handler = function()
            require("neo-tree.command").execute({ action = "close" })
          end,
        },
      },
    },
  },

  -- Harpoon 2 (Slots 1-4: <C-j/k/l/;>, Slots 5-8: <C-m/,/.//>)
  {
    "ThePrimeagen/harpoon",
    branch = "harpoon2",
    dependencies = { "nvim-lua/plenary.nvim" },
    config = function()
      local harpoon = require("harpoon")
      harpoon:setup()

      vim.keymap.set("n", "<leader>a", function() harpoon:list():add() end, { desc = "Harpoon add file" })
      vim.keymap.set("n", "<C-e>", function() harpoon.ui:toggle_quick_menu(harpoon:list()) end, { desc = "Harpoon quick menu" })

      local slot_keys = { "<C-j>", "<C-k>", "<C-l>", "<C-;>", "<C-m>", "<C-,>", "<C-.>", "<C-/>" }
      for idx, key in ipairs(slot_keys) do
        vim.keymap.set("n", key, function()
          harpoon:list():select(idx)
        end, { desc = "Harpoon file " .. idx })
      end
    end,
  },

-- Minimal Right-Click Context Menu (code buffer + Neo-tree; avoids volt #000000 bug)
  {
    "nvzone/menu",
    dependencies = { "nvzone/volt" },
    config = function()
      local FLOAT_BG = "#1e1e24"
      local MENU_WH = table.concat({
        "Normal:MenuNormal",
        "NormalFloat:MenuNormal",
        "EndOfBuffer:MenuNormal",
        "CursorLine:MenuSel",
        "FloatBorder:MenuBorder",
        "CommentFg:MenuHint",
        "ExLightGrey:MenuHint",
        "ExBlue:MenuAccent",
        "ExRed:MenuDelete",
      }, ",")

      local function patch_menu_win(win)
        if not vim.api.nvim_win_is_valid(win) then return end
        local wh = vim.wo[win].winhighlight or ""
        for grp in wh:gmatch(":([%w_]+)") do
          if grp:match("^ExBlack") or grp:match("^ExDark") then
            local hl = vim.api.nvim_get_hl(0, { name = grp, link = false })
            if not vim.tbl_isempty(hl) then
              hl.bg = FLOAT_BG
              vim.api.nvim_set_hl(0, grp, hl)
            end
          end
        end
        vim.wo[win].winhighlight = MENU_WH
      end

      -- Catch submenus opened on hover (e.g. "LSP Actions >")
      vim.api.nvim_create_autocmd("BufWinEnter", {
        group = vim.api.nvim_create_augroup("nvmenu_ui_fix", { clear = true }),
        callback = function()
          vim.schedule(function()
            local win = vim.api.nvim_get_current_win()
            if not vim.api.nvim_win_is_valid(win) then return end
            if vim.api.nvim_win_get_config(win).relative == "" then return end
            local wh = vim.wo[win].winhighlight or ""
            if wh:find("ExBlack") or wh:find("ExDark") or wh:find("ExLightGrey") or wh:find("CommentFg") then
              patch_menu_win(win)
            end
          end)
        end,
      })

      _G.OpenCustomContextMenu = function()
        local is_visual = vim.fn.mode():find("[vV\22]") ~= nil
        vim.cmd.exec('"normal! \\<RightMouse>"')
        local origin_win = vim.api.nvim_get_current_win()
        local origin_ft = vim.bo.ft

        local target_menu
        if origin_ft == "neo-tree" then
          local function nt_node_path()
            local ok_mgr, manager = pcall(require, "neo-tree.sources.manager")
            if not ok_mgr then return nil end
            local ok_state, state = pcall(manager.get_state, "filesystem")
            if not ok_state or not state or not state.tree then return nil end
            local ok_node, node = pcall(state.tree.get_node, state.tree)
            if not ok_node or not node then return nil end
            return node:get_id()
          end

          local function nt_key(keys)
            return function()
              vim.schedule(function()
                if vim.api.nvim_win_is_valid(origin_win) then
                  vim.api.nvim_set_current_win(origin_win)
                  local raw = vim.api.nvim_replace_termcodes(keys, true, false, true)
                  vim.api.nvim_feedkeys(raw, "m", false)
                end
              end)
            end
          end

          target_menu = {
            { name = "Open", cmd = nt_key("<CR>"), rtxt = "Enter" },
            { name = "Open in Split", cmd = nt_key("S"), rtxt = "S" },
            { name = "Open in VSplit", cmd = nt_key("s"), rtxt = "s" },
            { name = "separator" },
            { name = "New File", cmd = nt_key("a"), rtxt = "a" },
            { name = "New Folder", cmd = nt_key("A"), rtxt = "A" },
            { name = "Rename", cmd = nt_key("r"), rtxt = "r" },
            { name = "separator" },
            {
              name = "Open in Terminal",
              hl = "MenuAccent",
              rtxt = "<C-\\>",
              cmd = function()
                local p = nt_node_path()
                local dir = vim.fn.getcwd()
                if p and p ~= "" then
                  dir = vim.fn.isdirectory(p) == 1 and p or vim.fn.fnamemodify(p, ":h")
                end
                Snacks.terminal.toggle(nil, { cwd = dir })
              end,
            },
            {
              name = "Copy Path",
              rtxt = "y",
              cmd = function()
                local p = nt_node_path()
                if p and p ~= "" then
                  vim.fn.setreg("+", p)
                  vim.notify("Copied path: " .. p, vim.log.levels.INFO)
                end
              end,
            },
            { name = "Refresh", cmd = nt_key("R"), rtxt = "R" },
            { name = "separator" },
            { name = "Delete", cmd = nt_key("d"), rtxt = "d", hl = "MenuDelete" },
          }
        else
          target_menu = {
            { name = "Format Buffer", cmd = function() require("conform").format({ async = true, lsp_format = "fallback" }) end, rtxt = "<leader>cf" },
            { name = "Code Actions", cmd = vim.lsp.buf.code_action, rtxt = "<leader>ca" },
            { name = "separator" },
            {
              name = "LSP Actions",
              hl = "MenuAccent",
              items = {
                { name = "Goto Definition", cmd = function() Snacks.picker.lsp_definitions() end, rtxt = "gd" },
                { name = "Goto References", cmd = function() Snacks.picker.lsp_references() end, rtxt = "gr" },
                { name = "Goto Implementation", cmd = function() Snacks.picker.lsp_implementations() end, rtxt = "gi" },
                { name = "separator" },
                { name = "Rename Symbol", cmd = vim.lsp.buf.rename, rtxt = "<leader>cr" },
                { name = "Hover Docs", cmd = vim.lsp.buf.hover, rtxt = "K" },
              },
            },
            { name = "separator" },
            { name = is_visual and "Copy Selection" or "Copy Line", cmd = is_visual and 'normal! gv"+y' or 'normal! "+yy', rtxt = "<leader>y" },
            { name = "Open in Terminal", cmd = function() Snacks.terminal.toggle() end, rtxt = "<C-\\>", hl = "MenuAccent" },
            { name = "separator" },
            { name = is_visual and "Delete to Void" or "Delete Line", cmd = is_visual and 'normal! gv"_d' or 'normal! "_dd', rtxt = "<leader>d", hl = "MenuDelete" },
          }
        end

        local wins_before = {}
        for _, w in ipairs(vim.api.nvim_list_wins()) do
          wins_before[w] = true
        end

        -- Seed Normal.bg once when transparent so volt computes charcoal instead of #000000
        local bg_ok, bg_img = pcall(require, "config.bg_image")
        local restored_normal = false
        if bg_ok and bg_img.enabled and not _G._VoltSeeded then
          local nhl = vim.api.nvim_get_hl(0, { name = "Normal", link = false })
          if not nhl.bg then
            nhl.bg = "#1a1a1d"
            vim.api.nvim_set_hl(0, "Normal", nhl)
            restored_normal = true
          end
          _G._VoltSeeded = true
        end

        require("menu").open(target_menu, { mouse = true })

        local function patch_new_wins()
          for _, w in ipairs(vim.api.nvim_list_wins()) do
            if not wins_before[w] and vim.api.nvim_win_get_config(w).relative ~= "" then
              patch_menu_win(w)
            end
          end
        end

        patch_new_wins()
        vim.schedule(function()
          patch_new_wins()
          if restored_normal then
            if bg_img.clear_backgrounds then
              bg_img.clear_backgrounds()
            elseif bg_img.apply then
              bg_img.apply()
            end
          end
        end)
      end
    end,
    keys = {
      {
        "<RightMouse>",
        function()
          _G.OpenCustomContextMenu()
        end,
        mode = { "n", "v" },
        desc = "Open context menu",
      },
    },
  },

  -- Diagnostics & Quickfix Drawer
  {
    "folke/trouble.nvim",
    cmd = "Trouble",
    opts = {},
    keys = {
      { "<leader>xx", "<cmd>Trouble diagnostics toggle<CR>", desc = "Toggle project diagnostics" },
    },
  },

  -- Inline Markdown Rendering (also renders Snacks notification popups)
  {
    "MeanderingProgrammer/render-markdown.nvim",
    ft = { "markdown", "snacks_notif" },
    dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" },
    opts = {
      file_types = { "markdown", "snacks_notif" },
    },
    config = function(_, opts)
      vim.treesitter.language.register("markdown", "snacks_notif")
      require("render-markdown").setup(opts)
    end,
    keys = {
      { "<leader>um", "<cmd>RenderMarkdown toggle<CR>", desc = "Toggle Markdown rendering" },
    },
  },
}
