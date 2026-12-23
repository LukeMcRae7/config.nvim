-- Lazy Harpoon 2 slot indicator (does not trigger eager plugin load at startup)
local function harpoon_slots()
  local harpoon = package.loaded["harpoon"]
  if not harpoon then return "" end
  local ok, list = pcall(function() return harpoon:list() end)
  if not ok or not list then return "" end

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

-- Lazy Overseer status indicator (avoids eager overseer load at startup)
local function overseer_status()
  if not package.loaded["overseer"] then return "" end
  local ok_tl, task_list = pcall(require, "overseer.task_list")
  local ok_c, constants = pcall(require, "overseer.constants")
  if not (ok_tl and ok_c) then return "" end
  local S = constants.STATUS
  local counts = { [S.RUNNING] = 0, [S.FAILURE] = 0, [S.SUCCESS] = 0 }
  for _, task in ipairs(task_list.list_tasks()) do
    if counts[task.status] ~= nil then
      counts[task.status] = counts[task.status] + 1
    end
  end
  local parts = {}
  if counts[S.RUNNING] > 0 then parts[#parts + 1] = "󰑮 " .. counts[S.RUNNING] end
  if counts[S.FAILURE] > 0 then parts[#parts + 1] = "󰅚 " .. counts[S.FAILURE] end
  if counts[S.SUCCESS] > 0 then parts[#parts + 1] = "󰄬 " .. counts[S.SUCCESS] end
  return table.concat(parts, " ")
end

-- Unified dark surface palette: every pane, sidebar, float, menu, and terminal shares BG
local BG = "#141417"
local SEL_BG = "#212128"
local BORDER_FG = "#2e3340"
local FG = "#cfcfcf"
local GREY = "#7d8290"
local LIGHT_GREY = "#b6bac7"
local DIM_FG = "#505461"
local BLUE = "#61afef"
local CYAN = "#56b6c2"
local YELLOW = "#e5c07b"
local RED = "#e06c75"
local PURPLE = "#c678dd"

-- Sync the host terminal's background (including Ghostty window padding) to BG
-- while Neovim is open, and restore the terminal's theme background on exit.
local function send_osc(seq)
  if #vim.api.nvim_list_uis() == 0 then return end
  if vim.api.nvim_ui_send then
    vim.api.nvim_ui_send(seq)
  else
    io.stdout:write(seq)
  end
end

local function sync_terminal_bg()
  send_osc(string.format("\027]11;%s\007", BG))
end

local function reset_terminal_bg()
  send_osc("\027]111\007")
end

local function apply_ui_polish()
  local set = vim.api.nvim_set_hl

  -- Never allow a black backdrop behind floating windows
  set(0, "SnacksBackdrop", { bg = "NONE" })

  -- Base editor canvas (single unified BG, no vertical column line)
  set(0, "Normal", { fg = FG, bg = BG })
  set(0, "NormalNC", { fg = FG, bg = BG })
  set(0, "SignColumn", { fg = FG, bg = BG })
  set(0, "FoldColumn", { fg = DIM_FG, bg = BG })
  set(0, "LineNr", { fg = DIM_FG, bg = BG })
  set(0, "CursorLineNr", { fg = LIGHT_GREY, bg = BG, bold = true })
  set(0, "EndOfBuffer", { fg = BG, bg = BG })
  set(0, "ColorColumn", { bg = BG })
  set(0, "CursorLine", { bg = SEL_BG })
  set(0, "Visual", { bg = "#252936" })
  set(0, "WinSeparator", { fg = BORDER_FG, bg = BG })
  set(0, "VertSplit", { fg = BORDER_FG, bg = BG })

  -- Statusline, winbar & tabline (unified BG with crisp hairline separator)
  set(0, "StatusLine", { fg = FG, bg = BG })
  set(0, "StatusLineNC", { fg = GREY, bg = BG })
  set(0, "WinBar", { fg = FG, bg = BG })
  set(0, "WinBarNC", { fg = GREY, bg = BG })
  set(0, "TabLine", { fg = GREY, bg = BG })
  set(0, "TabLineFill", { bg = BG })
  set(0, "TabLineSel", { fg = FG, bg = SEL_BG, bold = true })

  -- Uniform floating window cards with hairline rounded borders
  set(0, "NormalFloat", { fg = FG, bg = BG })
  set(0, "FloatBorder", { fg = BORDER_FG, bg = BG })
  set(0, "FloatTitle", { fg = BLUE, bg = BG, bold = true })
  set(0, "FloatFooter", { fg = GREY, bg = BG })
  set(0, "LspInfoBorder", { fg = BORDER_FG, bg = BG })

  -- Completion & popup menus
  set(0, "Pmenu", { fg = FG, bg = BG })
  set(0, "PmenuSel", { fg = FG, bg = SEL_BG, bold = true })
  set(0, "PmenuSbar", { bg = BG })
  set(0, "PmenuThumb", { bg = BORDER_FG })
  set(0, "PmenuBorder", { fg = BORDER_FG, bg = BG })

  -- blink.cmp menu & docs
  set(0, "BlinkCmpMenu", { fg = FG, bg = BG })
  set(0, "BlinkCmpMenuBorder", { fg = BORDER_FG, bg = BG })
  set(0, "BlinkCmpMenuSelection", { fg = FG, bg = SEL_BG, bold = true })
  set(0, "BlinkCmpDoc", { fg = FG, bg = BG })
  set(0, "BlinkCmpDocBorder", { fg = BORDER_FG, bg = BG })
  set(0, "BlinkCmpDocSeparator", { fg = BORDER_FG, bg = BG })

  -- Floating terminal (matches editor BG with crisp rounded border)
  set(0, "CustomTermBg", { fg = FG, bg = BG })
  set(0, "CustomTermBorder", { fg = BORDER_FG, bg = BG })
  set(0, "CustomTermTitle", { fg = BLUE, bg = BG, bold = true })

  -- Right-click menu card (nvzone/menu + volt)
  set(0, "MenuNormal", { fg = FG, bg = BG })
  set(0, "MenuSel", { fg = FG, bg = SEL_BG, bold = true })
  set(0, "MenuBorder", { fg = BORDER_FG, bg = BG })
  set(0, "MenuDelete", { fg = RED, bg = BG })
  set(0, "MenuAccent", { fg = BLUE, bg = BG })
  set(0, "MenuHint", { fg = DIM_FG, bg = BG })
  set(0, "ExBlack3Bg", { fg = FG, bg = SEL_BG, bold = true })

  -- Which-key card
  set(0, "WhichKeyNormal", { fg = FG, bg = BG })
  set(0, "WhichKeyBorder", { fg = BORDER_FG, bg = BG })
  set(0, "WhichKeyTitle", { fg = BLUE, bg = BG, bold = true })

  -- Neo-tree file tree (same BG as editor, separated by clean hairline border)
  set(0, "NeoTreeNormal", { fg = FG, bg = BG })
  set(0, "NeoTreeNormalNC", { fg = FG, bg = BG })
  set(0, "NeoTreeWinSeparator", { fg = BORDER_FG, bg = BG })
  set(0, "NeoTreeSignColumn", { bg = BG })
  set(0, "NeoTreeEndOfBuffer", { fg = BG, bg = BG })
  set(0, "NeoTreeCursorLine", { bg = SEL_BG })
  set(0, "NeoTreeFloatNormal", { fg = FG, bg = BG })
  set(0, "NeoTreeFloatBorder", { fg = BORDER_FG, bg = BG })
  set(0, "NeoTreeTitleBar", { fg = BLUE, bg = BG, bold = true })
  set(0, "NeoTreeTabInactive", { fg = GREY, bg = BG })
  set(0, "NeoTreeTabActive", { fg = FG, bg = SEL_BG, bold = true })
  set(0, "NeoTreeTabSeparatorInactive", { fg = BORDER_FG, bg = BG })
  set(0, "NeoTreeTabSeparatorActive", { fg = BORDER_FG, bg = BG })

  -- Snacks Notifier (same BG, subtle level-colored rounded border)
  local notifier_accents = {
    Info = CYAN,
    Warn = YELLOW,
    Error = RED,
    Debug = GREY,
    Trace = PURPLE,
  }
  for level, fg in pairs(notifier_accents) do
    set(0, "SnacksNotifier" .. level, { fg = FG, bg = BG })
    set(0, "SnacksNotifierIcon" .. level, { fg = fg, bg = BG })
    set(0, "SnacksNotifierBorder" .. level, { fg = fg, bg = BG })
    set(0, "SnacksNotifierTitle" .. level, { fg = fg, bg = BG, bold = true })
    set(0, "SnacksNotifierFooter" .. level, { fg = GREY, bg = BG })
  end
  set(0, "SnacksNotifierHistory", { fg = FG, bg = BG })
  set(0, "SnacksNotifierHistoryTitle", { fg = BLUE, bg = BG, bold = true })
  set(0, "SnacksNotifierHistoryDateTime", { fg = CYAN, bg = BG })

  -- Snacks Picker (uniform BG across every pane + crisp borders)
  for _, grp in ipairs({
    "SnacksPicker",
    "SnacksPickerInput",
    "SnacksPickerList",
    "SnacksPickerPreview",
    "SnacksPickerBox",
  }) do
    set(0, grp, { fg = FG, bg = BG })
  end
  for _, grp in ipairs({
    "SnacksPickerBorder",
    "SnacksPickerInputBorder",
    "SnacksPickerListBorder",
    "SnacksPickerPreviewBorder",
    "SnacksPickerBoxBorder",
  }) do
    set(0, grp, { fg = BORDER_FG, bg = BG })
  end
  for _, grp in ipairs({
    "SnacksPickerTitle",
    "SnacksPickerInputTitle",
    "SnacksPickerListTitle",
    "SnacksPickerPreviewTitle",
    "SnacksPickerBoxTitle",
  }) do
    set(0, grp, { fg = BLUE, bg = BG, bold = true })
  end
  for _, grp in ipairs({
    "SnacksPickerFooter",
    "SnacksPickerTotals",
    "SnacksPickerPreviewFooter",
    "SnacksPickerListFooter",
    "SnacksPickerInputFooter",
    "SnacksPickerBoxFooter",
  }) do
    set(0, grp, { fg = GREY, bg = BG })
  end
  set(0, "SnacksPickerPrompt", { fg = BLUE, bg = BG })
  set(0, "SnacksPickerListCursorLine", { bg = SEL_BG })
  set(0, "SnacksPickerPreviewCursorLine", { bg = SEL_BG })

  -- Subtle indent guides
  set(0, "SnacksIndent", { fg = "#1e2028" })
  set(0, "SnacksIndentScope", { fg = BORDER_FG })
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

        -- Unified darker charcoal palette
        colors = {
          bg0 = BG,
          bg1 = BG,
          bg2 = BG,
          bg3 = SEL_BG,
          bg_d = BG,

          fg = FG,
          grey = GREY,
          light_grey = LIGHT_GREY,
        },

        highlights = {
          SignColumn = { bg = BG },
          LineNr = { fg = DIM_FG, bg = BG },
          CursorLineNr = { fg = LIGHT_GREY, bg = BG, fmt = "bold" },
          WinSeparator = { fg = BORDER_FG, bg = BG },
          CursorLine = { bg = SEL_BG },
          Cursor = { fg = BG, bg = FG },
          Visual = { bg = "#252936" },
        },
      })

      local group = vim.api.nvim_create_augroup("nvim_ui_polish", { clear = true })
      vim.api.nvim_create_autocmd("ColorScheme", {
        group = group,
        callback = function()
          apply_ui_polish()
          sync_terminal_bg()
        end,
      })
      vim.api.nvim_create_autocmd("User", {
        group = group,
        pattern = "VeryLazy",
        callback = apply_ui_polish,
      })
      vim.api.nvim_create_autocmd({ "UIEnter", "VimResume" }, {
        group = group,
        callback = sync_terminal_bg,
      })
      vim.api.nvim_create_autocmd({ "VimLeavePre", "VimSuspend" }, {
        group = group,
        callback = reset_terminal_bg,
      })

      vim.cmd.colorscheme("onedark")
    end,
  },

  {
    "nvim-lualine/lualine.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = function()
      return {
        options = {
          theme = function()
            local theme = require("lualine.utils.loader").load_theme("auto")
            for _, mode in pairs(theme) do
              if mode.b then
                mode.b.bg = BG
                mode.b.fg = GREY
              end
              if mode.c then
                mode.c.bg = BG
                mode.c.fg = FG
              end
            end
            return theme
          end,
          component_separators = { left = "│", right = "│" },
          section_separators = { left = "", right = "" },
          globalstatus = true,
          disabled_filetypes = { statusline = { "snacks_dashboard" } },
        },
        sections = {
          lualine_a = { "mode" },
          lualine_b = { "branch", "diff", "diagnostics" },
          lualine_c = { { "filename", path = 1 } },
          lualine_x = { harpoon_slots, overseer_status, "filetype" },
          lualine_y = { "progress" },
          lualine_z = { "location" },
        },
      }
    end,
  },
}
