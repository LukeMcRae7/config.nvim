# Neovim 0.12 Configuration (v2.3)

## Theme & Terminal Padding
- Unified dark surface (`#141417`) across editor, Neo-tree, floating terminal, pickers, notifications, popups, and statusline, with hairline borders (`#2e3340`).
- Automatically syncs the outer terminal background/padding via **OSC 11** on enter and restores it via **OSC 111** on exit/suspend (works in Ghostty, Kitty, WezTerm, Alacritty, and Foot).

## Keymap Overview
- `<Space>` — Leader
- `<C-s>` / `<C-Backspace>` — Save file / Delete word backwards
- `<leader>ff` / `<C-p>` / `<leader>fg` — Find files / Git files / Live grep
- `<leader>fp` / `<leader>fs` / `<leader>fl` — Projects / Restore dir session / Last session
- `<leader>bd` — Delete buffer without closing split
- `<leader>e` — Toggle Neo-tree at project root (auto-closes on file open)
- `<C-\>` / `<C-t>` / `<leader>tc` — Floating terminal / Shell & REPL picker
- `<leader>a` / `<C-e>` — Harpoon add / menu (`<C-j/k/l/;>` for 1–4, `<C-'/,/.//>` for 5–8)
- `<leader>h/j/k/l` — Directional splits
- `<A-h/j/k/l>` / `<A-Arrow>` — Move focus between windows / Resize window
- `<leader>gs` / `<leader>ga` / `<leader>gr` — Git status preview / `git add .` / `git reset` (unstage)
- `<leader>gA` / `<leader>gS` / `<leader>gx` — Stage hunk / Stage buffer / Discard hunk
- `<leader>gg` / `<leader>gc` / `<leader>gb` / `<leader>gB` — Neogit / Commit / Branches / Blame line
- `<leader>gd` / `<leader>gq` / `<leader>gD` / `<leader>gl` / `<leader>gt` — Diffview / Close / Diff picker / Log / Stash
- `<leader>rr` / `<leader>rl` / `<leader>ro` — Run task / Re-run last / Output drawer
- `<leader>cx` — Make current file executable (`chmod +x`)
- `<leader>uu` — Built-in Neovim 0.12 Undotree
- `gl` / `<leader>xx` — Line diagnostic float / Trouble diagnostics panel
- `gd` / `gD` / `gr` / `gi` / `gt` — Definition / Declaration / References / Impl / Type def
- `<RightMouse>` — Contextual right-click menu
