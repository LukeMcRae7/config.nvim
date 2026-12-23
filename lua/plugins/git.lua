local last_git_root = nil

local function buf_git_root(buf)
  buf = buf or 0
  if not vim.api.nvim_buf_is_valid(buf) then return nil end
  if vim.bo[buf].buftype ~= "" then return nil end
  local name = vim.api.nvim_buf_get_name(buf)
  if name == "" then return nil end
  return vim.fs.root(buf, ".git")
end

-- Always prefer the open buffer's git repository over Neovim's launch cwd.
-- Falls back to the last visited git buffer (useful when invoked from Neo-tree/terminals),
-- then to cwd.
local function git_root()
  local root = buf_git_root(0)
  if root then
    last_git_root = root
    return root
  end
  if last_git_root and vim.fn.isdirectory(last_git_root) == 1 then
    return last_git_root
  end
  return vim.fn.getcwd()
end

local function git_run(args, success_msg)
  local root = git_root()
  local out = vim.fn.system(vim.list_extend({ "git", "-C", root }, args))
  if vim.v.shell_error == 0 then
    vim.notify(success_msg .. " [" .. vim.fn.fnamemodify(root, ":t") .. "]", vim.log.levels.INFO)
    if package.loaded["gitsigns"] then
      require("gitsigns").refresh()
    end
  else
    vim.notify(vim.trim(out) ~= "" and vim.trim(out) or ("git " .. table.concat(args, " ") .. " failed"), vim.log.levels.ERROR)
  end
end

vim.api.nvim_create_autocmd("BufEnter", {
  group = vim.api.nvim_create_augroup("nvim_track_git_root", { clear = true }),
  callback = function(ev)
    local root = buf_git_root(ev.buf)
    if root then
      last_git_root = root
    end
  end,
})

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
      { "<leader>gg", function() require("neogit").open({ cwd = git_root() }) end, desc = "Open Neogit" },
      { "<leader>gc", function() require("neogit").open({ "commit", cwd = git_root() }) end, desc = "Commit changes" },
      { "<leader>gs", function() Snacks.picker.git_status({ cwd = git_root() }) end, desc = "Git status & preview" },
      { "<leader>ga", function() git_run({ "add", "." }, "Staged all changes") end, desc = "Stage all (git add .)" },
      { "<leader>gr", function() git_run({ "reset" }, "Unstaged changes") end, desc = "Unstage changes (git reset)" },
      { "<leader>gb", function() Snacks.picker.git_branches({ cwd = git_root() }) end, desc = "Browse git branches" },
      { "<leader>gD", function() Snacks.picker.git_diff({ cwd = git_root() }) end, desc = "Git diff picker" },
      { "<leader>gd", function() require("diffview").open({ "-C" .. git_root() }) end, desc = "Open Diffview / Merge tool" },
      { "<leader>gq", "<cmd>DiffviewClose<CR>", desc = "Close Diffview" },
      {
        "<leader>gh",
        function()
          local root = git_root()
          local file = vim.api.nvim_buf_get_name(0)
          local args = { "-C" .. root }
          if vim.bo.buftype == "" and file ~= "" and buf_git_root(0) == root then
            args[#args + 1] = file
          end
          require("diffview").file_history(nil, args)
        end,
        desc = "File git history",
      },
      { "<leader>gl", function() Snacks.picker.git_log({ cwd = git_root() }) end, desc = "Repo commit log" },
      {
        "<leader>gL",
        function()
          Snacks.picker.git_log_file({ cwd = git_root() })
        end,
        desc = "File commit log",
      },
      { "<leader>gt", function() Snacks.picker.git_stash({ cwd = git_root() }) end, desc = "Git stash picker" },
    },
    opts = {
      integrations = { diffview = true },
    },
  },
}
