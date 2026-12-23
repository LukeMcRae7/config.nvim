return {
  "folke/which-key.nvim",
  event = "VeryLazy",
  opts = {
    preset = "helix",
    delay = 300,
    win = {
      border = "rounded",
    },
    filter = function(mapping)
      return mapping.desc and mapping.desc ~= ""
    end,
    plugins = {
      marks = false,
      registers = false,
      spelling = { enabled = false },
      presets = {
        operators = false,
        motions = false,
        text_objects = false,
        windows = false,
        nav = false,
        z = false,
        g = false,
      },
    },
    spec = {
      { "<leader>b", group = "Buffers" },
      { "<leader>c", group = "Code / LSP" },
      { "<leader>f", group = "Find / Sessions" },
      { "<leader>g", group = "Git" },
      { "<leader>r", group = "Run / Tasks" },
      { "<leader>t", group = "Terminal" },
      { "<leader>u", group = "UI Toggles" },
      { "<leader>x", group = "Diagnostics" },

      -- Hide obvious / self-explanatory bindings from the popup
      { "<leader>h", hidden = true },
      { "<leader>j", hidden = true },
      { "<leader>k", hidden = true },
      { "<leader>l", hidden = true },
      { "<leader>y", hidden = true },
      { "<leader>Y", hidden = true },
      { "<leader>d", hidden = true },
      { "<leader>p", hidden = true },
      { "<leader>s", hidden = true },
      { "<leader>e", hidden = true },
      { "<leader>a", hidden = true },
      { "<leader>?", hidden = true },
      { "<leader>tt", hidden = true },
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
