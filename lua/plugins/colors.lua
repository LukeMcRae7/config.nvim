-- Minimal Harpoon 2 slot indicator (slots 1-4 shown once populated; 5-8 appear as used)
local function harpoon_slots()
  local ok, harpoon = pcall(require, "harpoon")
  if not ok then return "" end
  local list = harpoon:list()
  if not list then return "" end

  local current = vim.fs.normalize(vim.fn.fnamemodify(vim.api.nvim_buf_get_name(0), ":p"))
  local max_slot = math.max(4, list:length())
  local has_any = false
  local slots = {}

  for i = 1, max_slot do
    local item = list:get(i)
    if item and item.value and item.value ~= "" then
      has_any = true
      local item_path = vim.fs.normalize(vim.fn.fnamemodify(item.value, ":p"))
      table.insert(slots, (current ~= "" and current == item_path) and ("[" .. i .. "]") or tostring(i))
    elseif i <= 4 then
      table.insert(slots, "·")
    end
  end

  return has_any and ("󰛢 " .. table.concat(slots, " ")) or ""
end

local FLOAT_BG = "#1e1e24"
local FLOAT_BORDER_FG = "#3e4452"
local TERM_BG = "#1c1c22"
local SEL_BG = "#292931"

local function pin_bg(group, bg)
  local hl = vim.api.nvim_get_hl(0, { name = group, link = false })
  if vim.tbl_isempty(hl) then return end
  hl.bg = bg
  vim.api.nvim_set_hl(0, group, hl)
end

local function apply_ui_polish()
  local set = vim.api.nvim_set_hl

  -- Never allow a black backdrop behind floating windows
  set(0, "SnacksBackdrop", { bg = "NONE" })

  -- Uniform floating window cards (zero mismatched border halos)
  set(0, "NormalFloat", { fg = "#cfcfcf", bg = FLOAT_BG })
  set(0, "FloatBorder", { fg = FLOAT_BORDER_FG, bg = FLOAT_BG })
  set(0, "FloatTitle", { fg = "#61afef", bg = FLOAT_BG, bold = true })
  set(0, "FloatFooter", { fg = "#898994", bg = FLOAT_BG })

  -- Uniform terminal card (solid padding border matches interior exactly)
  set(0, "CustomTermBg", { fg = "#cfcfcf", bg = TERM_BG })
  set(0, "CustomTermBorder", { fg = TERM_BG, bg = TERM_BG })
  set(0, "CustomTermTitle", { fg = "#898994", bg = TERM_BG })

  -- Right-click menu card
  set(0, "MenuNormal", { fg = "#cfcfcf", bg = FLOAT_BG })
  set(0, "MenuSel", { fg = "#cfcfcf", bg = SEL_BG, bold = true })
  set(0, "MenuBorder", { fg = SEL_BG, bg = FLOAT_BG })
  set(0, "MenuDelete", { fg = "#e06c75" })
  set(0, "MenuAccent", { fg = "#61afef" })
  set(0, "MenuHint", { fg = "#5a5a63" })
  -- Snacks Notifier: lock interior, border, title, icon, and footer to FLOAT_BG
  local notifier_accents = {
    Info = "#56b6c2",
    Warn = "#e5c07b",
    Error = "#e06c75",
    Debug = "#898994",
    Trace = "#c678dd",
  }
  for level, fg in pairs(notifier_accents) do
    set(0, "SnacksNotifier" .. level, { fg = "#cfcfcf", bg = FLOAT_BG })
    set(0, "SnacksNotifierBorder" .. level, { fg = fg, bg = FLOAT_BG })
    set(0, "SnacksNotifierTitle" .. level, { fg = fg, bg = FLOAT_BG, bold = true })
    set(0, "SnacksNotifierIcon" .. level, { fg = fg, bg = FLOAT_BG })
    set(0, "SnacksNotifierFooter" .. level, { fg = "#898994", bg = FLOAT_BG })
  end
  for _, grp in ipairs({
    "SnacksNotifierHistory",
    "SnacksNotifierHistoryTitle",
    "SnacksNotifierHistoryDateTime",
  }) do
    pin_bg(grp, FLOAT_BG)
  end

  -- Snacks Picker: uniform FLOAT_BG across input/list/preview + muted borders
  for _, grp in ipairs({
    "SnacksPickerNormal",
    "SnacksPickerInput",
    "SnacksPickerList",
    "SnacksPickerPreview",
    "SnacksPickerBox",
    "SnacksPickerFooter",
    "SnacksPickerTotals",
    "SnacksPickerPreviewFooter",
    "SnacksPickerListFooter",
    "SnacksPickerInputFooter",
  }) do
    pin_bg(grp, FLOAT_BG)
  end
  for _, grp in ipairs({
    "SnacksPickerBorder",
    "SnacksPickerInputBorder",
    "SnacksPickerListBorder",
    "SnacksPickerPreviewBorder",
    "SnacksPickerBoxBorder",
  }) do
    set(0, grp, { fg = FLOAT_BORDER_FG, bg = FLOAT_BG })
  end
  for _, grp in ipairs({
    "SnacksPickerTitle",
    "SnacksPickerInputTitle",
    "SnacksPickerListTitle",
    "SnacksPickerPreviewTitle",
    "SnacksPickerBoxTitle",
  }) do
    set(0, grp, { fg = "#61afef", bg = FLOAT_BG, bold = true })
  end
  set(0, "SnacksPickerPrompt", { fg = "#61afef", bg = FLOAT_BG })
  set(0, "SnacksPickerListCursorLine", { bg = SEL_BG })
  set(0, "SnacksPickerPreviewCursorLine", { bg = SEL_BG })
end

_G.ApplyNvimUIPolish = apply_ui_polish

return {
  {
    "navarasu/onedark.nvim",
    lazy = false,
    priority = 1000,
    config = function()
      require("onedark").setup({
        style = "darker",
        transparent = false,
        term_colors = true,
        ending_tildes = false,
        cmp_itemkind_reverse = false,

        -- Exact v1 VSCode-inspired charcoal palette
        colors = {
          bg0 = "#1a1a1d",
          bg1 = "#1f1f24",
          bg2 = "#212127",
          bg3 = "#292931",
          bg_d = "#1a1a1d",

          fg = "#cfcfcf",
          grey = "#898994",
          light_grey = "#bbbbc9",
        },

        highlights = {
          SignColumn = { bg = "#1a1a1d" },
          LineNr = { fg = "#898994", bg = "#1a1a1d" },
          CursorLineNr = { fg = "#bbbbc9", bg = "#1a1a1d", fmt = "bold" },
          WinSeparator = { fg = "#292931", bg = "#1a1a1d" },

          -- Unified Sidebar (Neo-tree + legacy NvimTree tokens)
          NvimTreeNormal = { bg = "#1f1f24" },
          NvimTreeNormalNC = { bg = "#1f1f24" },
          NvimTreeWinSeparator = { fg = "#292931", bg = "#1a1a1d" },
          NvimTreeSignColumn = { bg = "#1f1f24" },
          NvimTreeEndOfBuffer = { fg = "#1f1f24", bg = "#1f1f24" },
          NvimTreeCursorLine = { bg = "#292931" },

          NeoTreeNormal = { bg = "#1f1f24", fg = "#cfcfcf" },
          NeoTreeNormalNC = { bg = "#1f1f24", fg = "#cfcfcf" },
          NeoTreeWinSeparator = { fg = "#292931", bg = "#1a1a1d" },
          NeoTreeSignColumn = { bg = "#1f1f24" },
          NeoTreeEndOfBuffer = { fg = "#1f1f24", bg = "#1f1f24" },
          NeoTreeCursorLine = { bg = "#292931" },

          -- Selections & Cursor
          Visual = { bg = "#26262d" },
          CursorLine = { bg = "#1f1f24" },
          Cursor = { fg = "#000000", bg = "#cfcfcf" },

          -- Subtle indent guides
          SnacksIndent = { fg = "#24242b" },
          SnacksIndentScope = { fg = "#3e4452" },

          -- Menus & Popups
          Pmenu = { bg = FLOAT_BG },
          PmenuSel = { bg = SEL_BG },

          -- Tabs & Statusline
          TabLine = { bg = "#212127", fg = "#898994" },
          TabLineFill = { bg = "#212127" },
          TabLineSel = { bg = "#19191d", fg = "#cfcfcf", fmt = "bold" },
          StatusLine = { bg = "#212127" },
          StatusLineNC = { bg = "#212127" },
        },
      })

      local group = vim.api.nvim_create_augroup("nvim_ui_polish", { clear = true })
      vim.api.nvim_create_autocmd("ColorScheme", {
        group = group,
        callback = apply_ui_polish,
      })
      vim.api.nvim_create_autocmd("User", {
        group = group,
        pattern = "VeryLazy",
        callback = function()
          apply_ui_polish()
          local ok, bg_img = pcall(require, "config.bg_image")
          if ok and bg_img.enabled then
            bg_img.clear_backgrounds()
          end
        end,
      })

      vim.cmd("colorscheme onedark")
    end,
  },

  {
    "folke/tokyonight.nvim",
    lazy = true,
  },

  {
    "nvim-lualine/lualine.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = {
      options = {
        theme = "auto",
        globalstatus = true,
        disabled_filetypes = { statusline = { "snacks_dashboard" } },
      },
      sections = {
        lualine_a = { "mode" },
        lualine_b = { "branch", "diff", "diagnostics" },
        lualine_c = { { "filename", path = 1 } },
        lualine_x = { harpoon_slots, "overseer", "filetype" },
        lualine_y = { "progress" },
        lualine_z = { "location" },
      },
    },
  },
}
