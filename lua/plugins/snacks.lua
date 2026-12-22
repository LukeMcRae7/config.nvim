local term_winhighlight = table.concat({
  "Normal:CustomTermBg",
  "NormalNC:CustomTermBg",
  "NormalFloat:CustomTermBg",
  "FloatBorder:CustomTermBorder",
  "FloatTitle:CustomTermTitle",
  "EndOfBuffer:CustomTermBg",
  "SignColumn:CustomTermBg",
  "WinBar:CustomTermBg",
  "WinBarNC:CustomTermBg",
}, ",")

local function open_shell_picker()
  local is_win = vim.fn.has("win32") == 1
  local candidates = is_win and {
    { label = "PowerShell 7 (pwsh)", cmd = "pwsh" },
    { label = "Windows PowerShell", cmd = "powershell" },
    { label = "Git Bash", cmd = "bash" },
    { label = "WSL", cmd = "wsl" },
    { label = "Command Prompt (cmd)", cmd = "cmd" },
    { label = "Python REPL", cmd = "python" },
    { label = "Node.js REPL", cmd = "node" },
  } or {
    { label = "Default Shell (" .. (vim.o.shell or "sh") .. ")", cmd = vim.o.shell },
    { label = "Zsh", cmd = "zsh" },
    { label = "Bash", cmd = "bash" },
    { label = "Fish", cmd = "fish" },
    { label = "Python REPL", cmd = "python3" },
    { label = "Node.js REPL", cmd = "node" },
  }

  local available = vim.tbl_filter(function(item)
    return item.cmd and vim.fn.executable(item.cmd) == 1
  end, candidates)

  vim.ui.select(available, {
    prompt = "Select Shell / REPL:",
    format_item = function(item)
      return item.label
    end,
  }, function(choice)
    if choice then
      Snacks.terminal.toggle(choice.cmd, {
        win = {
          backdrop = false,
          position = "float",
          border = "solid", -- Change to "rounded" if you prefer an inset hairline
          wo = { winhighlight = term_winhighlight },
        },
        env = { NVIM_SHELL_ID = choice.cmd },
      })
    end
  end)
end

return {
  {
    "folke/persistence.nvim",
    event = "BufReadPre",
    opts = {},
  },
  {
    "folke/snacks.nvim",
    priority = 900,
    lazy = false,
    opts = {
      dashboard = {
        enabled = true,
        preset = {
          keys = {
            { icon = " ", key = "f", desc = "Find File", action = ":lua Snacks.dashboard.pick('files')" },
            { icon = " ", key = "g", desc = "Find Text", action = ":lua Snacks.dashboard.pick('live_grep')" },
            { icon = " ", key = "r", desc = "Recent Files", action = ":lua Snacks.dashboard.pick('oldfiles')" },
            { icon = " ", key = "s", desc = "Resume Last Session", section = "session" },
            { icon = " ", key = "c", desc = "Config", action = ":lua Snacks.dashboard.pick('files', {cwd = vim.fn.stdpath('config')})" },
            { icon = "󰒲 ", key = "l", desc = "Lazy", action = ":Lazy" },
            { icon = " ", key = "q", desc = "Quit", action = ":qa" },
          },
        },
        sections = {
          { section = "header" },
          { section = "keys", gap = 1, padding = 1 },
          { icon = " ", title = "Recent Projects", section = "projects", indent = 2, padding = 1 },
          { section = "startup" },
        },
      },
      picker = {
        enabled = true,
        ui_select = true,
        layout = {
          cycle = true,
          backdrop = false,
          preset = function()
            return vim.o.columns >= 120 and "default" or "vertical"
          end,
        },
        win = {
          input = { backdrop = false },
          list = { backdrop = false },
          preview = { backdrop = false },
        },
      },
      terminal = {
        enabled = true,
        win = {
          backdrop = false,
          position = "float",
          border = "solid", -- Razor-sharp #1c1c22 card with no wireframe overhang
          width = 0.85,
          height = 0.80,
          wo = { winhighlight = term_winhighlight },
        },
      },
      notifier = {
        enabled = true,
        style = "fancy",
      },
      indent = {
        enabled = true,
        indent = { hl = "SnacksIndent" },
        scope = { hl = "SnacksIndentScope" },
      },
      styles = {
        float = { backdrop = false },
        terminal = { backdrop = false },
        notification = {
          backdrop = false,
          wo = {
            wrap = true,
            conceallevel = 2,
          },
        },
      },
      words = { enabled = true },
      bufdelete = { enabled = true },
    },
    config = function(_, opts)
      local snacks = require("snacks")
      snacks.setup(opts)

      -- Guarantee backdrop is disabled on every built-in picker layout preset
      if snacks.picker and snacks.picker.config and snacks.picker.config.layouts then
        for _, preset in pairs(snacks.picker.config.layouts) do
          if type(preset) == "table" then
            preset.backdrop = false
            if type(preset.layout) == "table" then
              preset.layout.backdrop = false
            end
          end
        end
      end

      if _G.ApplyNvimUIPolish then
        _G.ApplyNvimUIPolish()
      end
    end,
    keys = {
      -- Fuzzy Finding
      { "<leader>ff", function() Snacks.picker.files() end, desc = "Find project files" },
      { "<C-p>", function() Snacks.picker.git_files() end, desc = "Find git files" },
      { "<leader>fg", function() Snacks.picker.grep() end, desc = "Live grep project" },
      { "<leader>fw", function() Snacks.picker.grep_word() end, mode = { "n", "x" }, desc = "Grep word/selection" },
      { "<leader>fb", function() Snacks.picker.buffers() end, desc = "Open buffers" },
      { "<leader>fr", function() Snacks.picker.recent() end, desc = "Recent files" },
      { "<leader>fk", function() Snacks.picker.keymaps() end, desc = "Search keymaps" },
      { "<leader>fs", function() require("persistence").load() end, desc = "Restore last session" },

      -- Floating Terminal & Cross-Platform Shell Selector
      { "<C-\\>", function() Snacks.terminal.toggle() end, mode = { "n", "t" }, desc = "Toggle floating terminal" },
      { "<leader>tt", function() Snacks.terminal.toggle() end, desc = "Toggle floating terminal" },
      { "<leader>tc", open_shell_picker, desc = "Choose shell / REPL" },
    },
  },
}
