return {
  "stevearc/overseer.nvim",
  cmd = { "OverseerRun", "OverseerToggle", "OverseerQuickAction", "OverseerOpen", "OverseerClose" },
  keys = {
    { "<leader>rr", "<cmd>OverseerRun<CR>", desc = "Run file or project task" },
    { "<leader>rl", "<cmd>OverseerQuickAction restart<CR>", desc = "Re-run last task" },
    { "<leader>ro", "<cmd>OverseerToggle<CR>", desc = "Toggle runner output drawer" },
  },
  config = function()
    local overseer = require("overseer")
    overseer.setup({
      task_list = {
        direction = "bottom",
        min_height = 12,
        bindings = { ["q"] = "Close" },
      },
    })

    -- Single-file runners (project tools like Cargo, Go, Maven, Gradle, Make, npm auto-detect)
    -- Compiled binaries go to Neovim's cache dir so repos stay clean and extensionless files are never overwritten.
    overseer.register_template({
      name = "Run Single File",
      builder = function()
        local file = vim.fn.expand("%:p")
        local ft = vim.bo.filetype
        local cache_dir = vim.fn.stdpath("cache") .. "/runner"
        vim.fn.mkdir(cache_dir, "p")
        local out = cache_dir .. "/" .. vim.fn.fnamemodify(file, ":t:r") .. "_" .. vim.fn.sha256(file):sub(1, 8)
        local cmds = {
          python = { "python3", file },
          javascript = { "node", file },
          typescript = { "node", "--experimental-strip-types", file },
          lua = { "lua", file },
          sh = { "bash", file },
          bash = { "bash", file },
          go = { "go", "run", file },
          rust = { "sh", "-c", string.format("rustc %q -o %q && %q", file, out, out) },
          c = { "sh", "-c", string.format("gcc -Wall -Wextra %q -o %q && %q", file, out, out) },
          cpp = { "sh", "-c", string.format("g++ -std=c++20 -Wall -Wextra %q -o %q && %q", file, out, out) },
          java = { "java", file }, -- Single-file source launch (Java 11+)
        }
        return {
          cmd = cmds[ft] or { "echo", "Unsupported single-file type: " .. ft },
          components = { { "open_output", on_start = "always" }, "default" },
        }
      end,
      condition = {
        filetype = { "python", "javascript", "typescript", "lua", "sh", "bash", "go", "rust", "c", "cpp", "java" },
      },
    })
  end,
}
