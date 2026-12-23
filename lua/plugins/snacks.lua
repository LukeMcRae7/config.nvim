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
  local default_name = vim.fn.fnamemodify(vim.o.shell or "sh", ":t")
  local raw = is_win and {
    { label = "PowerShell 7 (pwsh)", cmd = "pwsh" },
    { label = "Windows PowerShell", cmd = "powershell" },
    { label = "Git Bash", cmd = "bash" },
    { label = "WSL", cmd = "wsl" },
    { label = "Command Prompt (cmd)", cmd = "cmd" },
    { label = "Python REPL", cmd = "python" },
    { label = "Node.js REPL", cmd = "node" },
  } or {
    { label = "Default Shell (" .. default_name .. ")", cmd = vim.o.shell },
    { label = "Zsh", cmd = "zsh" },
    { label = "Bash", cmd = "bash" },
    { label = "Fish", cmd = "fish" },
    { label = "Python REPL", cmd = "python3" },
    { label = "Node.js REPL", cmd = "node" },
  }

  local seen = {}
  local available = {}
  for _, item in ipairs(raw) do
    local bin = item.cmd and vim.fn.fnamemodify(item.cmd, ":t") or nil
    if bin and not seen[bin] and vim.fn.executable(item.cmd) == 1 then
      seen[bin] = true
      available[#available + 1] = item
    end
  end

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
          border = "rounded",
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
    opts = {
      -- One workspace per repo regardless of git branch
      branch = false,
    },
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
        sources = {
          projects = {
            dev = { "~/Projects", "~/dev", "~/projects" },
            max_depth = 3,
            patterns = { ".git", "Makefile", "CMakeLists.txt", "Cargo.toml", "go.mod", "pom.xml", "build.gradle", "package.json" },
            confirm = "load_session",
          },
        },
      },
      terminal = {
        enabled = true,
        win = {
          backdrop = false,
          position = "float",
          border = "rounded",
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

      -- Ensure no built-in picker layout preset leaks a dark backdrop
      local ok_layouts, layouts = pcall(require, "snacks.picker.config.layouts")
      if ok_layouts and type(layouts) == "table" then
        for _, preset in pairs(layouts) do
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
      { "<leader>fp", function() Snacks.picker.projects() end, desc = "Switch project (loads session)" },

      -- Sessions (persistence.nvim)
      { "<leader>fs", function() require("persistence").load() end, desc = "Restore directory session" },
      { "<leader>fS", function() require("persistence").select() end, desc = "Select saved session" },
      { "<leader>fl", function() require("persistence").load({ last = true }) end, desc = "Load last session" },
      { "<leader>fd", function() require("persistence").stop() end, desc = "Stop saving this session" },

      -- Buffers
      { "<leader>bd", function() Snacks.bufdelete() end, desc = "Delete buffer (keep layout)" },

      -- Floating Terminal & Cross-Platform Shell Selector
      { "<C-\\>", function() Snacks.terminal.toggle() end, mode = { "n", "t" }, desc = "Toggle floating terminal" },
      { "<C-t>", function() Snacks.terminal.toggle() end, mode = { "n", "t" }, desc = "Toggle floating terminal" },
      { "<leader>tt", function() Snacks.terminal.toggle() end, desc = "Toggle floating terminal" },
      { "<leader>tc", open_shell_picker, desc = "Choose shell / REPL" },
    },
  },
}
