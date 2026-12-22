# Neovim 0.13 Configuration (v2.1)

## Background Image
- **Windows Terminal + WSL:** Add these keys to your WSL profile in Windows Terminal's `settings.json` (`Ctrl+,` → Open JSON file):
  ```json
  "backgroundImage": "C:\\Users\\user\\AppData\\Local\\nvim\\bg.png",
  "backgroundImageOpacity": 0.08,
  "backgroundImageStretchMode": "uniformToFill"
  ```
- **Kitty / WezTerm:** Place your wallpaper at `~/.config/nvim/bg.png`.
- Toggle background transparency/image on/off at any time with `<leader>ub`.

## Keymap Overview
- `<Space>` — Leader
- `<leader>ff` / `<C-p>` / `<leader>fg` — Find files / Git files / Live grep
- `<leader>e` — Toggle Neo-tree at project root (auto-closes on file open)
- `<C-\>` / `<leader>tc` — Floating terminal / Cross-platform shell & REPL picker
- `<leader>a` / `<C-e>` — Harpoon add / menu (`<C-j/k/l/;>` for 1–4, `<C-m/,/.//>` for 5–8)
- `<leader>h/j/k/l` & `<A-Arrow>` — Directional splits & window focus navigation
- `<leader>gg` / `<leader>gb` / `<leader>gd` — Neogit / Git branches / Diffview merge tool
- `<leader>rr` / `<leader>rl` / `<leader>ro` — Run task / Re-run last / Output drawer
- `<leader>uu` — Built-in Neovim 0.13 Undotree
- `<leader>ub` — Toggle background image / transparency
- `gl` / `<leader>xx` — Line diagnostic float / Trouble diagnostics panel
- `Q` / `zq` — Built-in Neovim 0.13 Multicursors
- `<RightMouse>` — Contextual right-click menu
