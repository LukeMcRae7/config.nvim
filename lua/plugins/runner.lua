return {
  "stevearc/overseer.nvim",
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

    -- Single-file runners (Project tools like Cargo, Go, Maven, Gradle, Make, npm auto-detect!)
    overseer.register_template({
      name = "Run Single File",
      builder = function()
        local file = vim.fn.expand("%:p")
        local out = vim.fn.expand("%:p:r")
        local ft = vim.bo.filetype
        local cmds = {
          python = { "python3", file },
          javascript = { "node", file },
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
        filetype = { "python", "javascript", "go", "rust", "c", "cpp", "java" },
      },
    })
  end,
}
