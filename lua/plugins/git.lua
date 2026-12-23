local function git_run(args, success_msg)
  local root = vim.fs.root(0, ".git") or vim.fn.getcwd()
  local out = vim.fn.system(vim.list_extend({ "git", "-C", root }, args))
  if vim.v.shell_error == 0 then
    vim.notify(success_msg, vim.log.levels.INFO)
    if package.loaded["gitsigns"] then
      require("gitsigns").refresh()
    end
  else
    vim.notify(vim.trim(out) ~= "" and vim.trim(out) or ("git " .. table.concat(args, " ") .. " failed"), vim.log.levels.ERROR)
  end
end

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
        map("n", "]h", function()
          if vim.wo.diff then
            vim.cmd.normal({ "]c", bang = true })
          else
            gs.nav_hunk("next")
          end
        end, "Next git hunk")
        map("n", "[h", function()
          if vim.wo.diff then
            vim.cmd.normal({ "[c", bang = true })
          else
            gs.nav_hunk("prev")
          end
        end, "Prev git hunk")
        map("n", "<leader>gp", gs.preview_hunk, "Preview git hunk")
        map("n", "<leader>gA", gs.stage_hunk, "Stage current hunk")
        map("n", "<leader>gS", gs.stage_buffer, "Stage current buffer")
        map("n", "<leader>gx", gs.reset_hunk, "Discard/reset hunk")
        map("n", "<leader>gB", gs.blame_line, "Blame current line")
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
      { "<leader>gg", "<cmd>Neogit<CR>", desc = "Open Neogit" },
      { "<leader>gc", "<cmd>Neogit commit<CR>", desc = "Commit changes" },
      { "<leader>gs", function() Snacks.picker.git_status() end, desc = "Git status & preview" },
      { "<leader>ga", function() git_run({ "add", "." }, "Staged all changes (git add .)") end, desc = "Stage all (git add .)" },
      { "<leader>gr", function() git_run({ "reset" }, "Unstaged changes (git reset)") end, desc = "Unstage changes (git reset)" },
      { "<leader>gb", function() Snacks.picker.git_branches() end, desc = "Browse git branches" },
      { "<leader>gD", function() Snacks.picker.git_diff() end, desc = "Git diff picker" },
      { "<leader>gd", "<cmd>DiffviewOpen<CR>", desc = "Open Diffview / Merge tool" },
      { "<leader>gq", "<cmd>DiffviewClose<CR>", desc = "Close Diffview" },
      { "<leader>gh", "<cmd>DiffviewFileHistory %<CR>", desc = "File git history" },
      { "<leader>gl", function() Snacks.picker.git_log() end, desc = "Repo commit log" },
      { "<leader>gL", function() Snacks.picker.git_log_file() end, desc = "File commit log" },
      { "<leader>gt", function() Snacks.picker.git_stash() end, desc = "Git stash picker" },
    },
    opts = {
      integrations = { diffview = true },
    },
  },
}
