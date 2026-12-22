return {
  "folke/which-key.nvim",
  event = "VeryLazy",
  opts = {
    preset = "helix",
    delay = 300,
    spec = {
      { "<leader>c", group = "Code / LSP" },
      { "<leader>f", group = "Find (Snacks)" },
      { "<leader>g", group = "Git" },
      { "<leader>r", group = "Run / Tasks" },
      { "<leader>t", group = "Terminal" },
      { "<leader>u", group = "UI Toggles" },
      { "<leader>x", group = "Diagnostics" },
      { "Q", desc = "Start Multicursor (0.13)" },
      { "zq", desc = "Add cursor at next match" },
    },
  },
  keys = {
    {
      "<leader>?",
      function()
        require("which-key").show({ global = false })
      end,
      desc = "Buffer local keymaps",
    },
  },
}
