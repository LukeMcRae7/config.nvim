local M = {}

M.enabled = true
M.image_path = vim.fn.stdpath("config") .. "/bg.png"

-- Transparent groups reveal your terminal's background image while keeping
-- floating cards, Neo-tree, and lualine crisp and solid.
-- Remove "CursorLine" below if you want the subtle horizontal cursor bar back.
local transparent_groups = {
  "Normal",
  "NormalNC",
  "SignColumn",
  "LineNr",
  "CursorLineNr",
  "FoldColumn",
  "EndOfBuffer",
  "WinSeparator",
  "NeoTreeWinSeparator",
  "ColorColumn",
  "CursorLine",
  "SnacksBackdrop",
}

local function clear_backgrounds()
  for _, group in ipairs(transparent_groups) do
    local hl = vim.api.nvim_get_hl(0, { name = group, link = false })
    hl.bg = nil
    vim.api.nvim_set_hl(0, group, hl)
  end
end

M.clear_backgrounds = clear_backgrounds

local function set_terminal_bg(active)
  local has_image = vim.fn.filereadable(M.image_path) == 1
  if vim.env.KITTY_WINDOW_ID then
    if active and has_image then
      vim.fn.jobstart({ "kitten", "@", "set-background-image", "--layout=scaled", M.image_path }, { detach = true })
    else
      vim.fn.jobstart({ "kitten", "@", "set-background-image", "none" }, { detach = true })
    end
  elseif vim.env.TERM_PROGRAM == "WezTerm" then
    local val = (active and has_image) and vim.base64.encode(M.image_path) or ""
    io.stdout:write(string.format("\027]1337;SetUserVar=NVIM_BG=%s\007", val))
  end
end

function M.apply()
  if M.enabled then
    clear_backgrounds()
    set_terminal_bg(true)
  else
    set_terminal_bg(false)
    pcall(function()
      vim.cmd("colorscheme onedark")
    end)
  end
end

function M.toggle()
  M.enabled = not M.enabled
  M.apply()
  vim.notify("Background transparency/image: " .. (M.enabled and "ON" or "OFF"), vim.log.levels.INFO)
end

function M.setup()
  vim.api.nvim_create_autocmd("ColorScheme", {
    callback = function()
      if M.enabled then
        clear_backgrounds()
      end
    end,
  })
  vim.keymap.set("n", "<leader>ub", M.toggle, { desc = "Toggle background image/transparency" })
  vim.schedule(M.apply)
end

return M
