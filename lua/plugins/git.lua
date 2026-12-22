return {
  {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPre", "BufNewFile" },
    opts = {
      on_attach = function(bufnr)
        local gs = require("gitsigns")
        local map = function(mode, l, r, desc)
          vim.keymap.set(mode, l, r, { buffer = bufnr, desc = desc })
        end
        map("n", "]h", function() gs.nav_hunk("next") end, "Next git hunk")
        map("n", "[h", function() gs.nav_hunk("prev") end, "Prev git hunk")
        map("n", "<leader>gp", gs.preview_hunk, "Preview git hunk")
        map("n", "<leader>gr", gs.reset_hunk, "Reset git hunk")
      end,
    },
  },
  {
    "NeogitOrg/neogit",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "sindrets/diffview.nvim",
    },
    cmd = "Neogit",
    keys = {
      { "<leader>gg", "<cmd>Neogit<CR>", desc = "Open Neogit repo & branch view" },
      { "<leader>gb", function() Snacks.picker.git_branches() end, desc = "Browse git branches" },
      { "<leader>gd", "<cmd>DiffviewOpen<CR>", desc = "Open Diffview / Merge tool" },
      { "<leader>gh", "<cmd>DiffviewFileHistory %<CR>", desc = "Current file git history" },
    },
    opts = {
      integrations = { diffview = true },
    },
  },
}
