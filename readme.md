# Luke's Neovim Config
My minimalistic Neovim configuration, built on the lazy.nvim plugin manager

## Usage
Many languages should work by default, but more can be added in **plugins/treesitter.lua**

### Navigation
Jump between windows using `Alt + (h,j,k,l)` (same directions as vim)<br>
Resize current window with `Alt + (←,↓,↑,→)`<br>
Manage splits with `<space>s` + `(h,j,k,l)` to split left/down/up/right, `<space>s=` to equalize, `<space>sm` to maximize/equalize toggle, `<space>sx` to close<br>
Save the current file with `Ctrl+S` (works in normal, insert, and visual mode)<br>
To return to home menu (Alpha plugin), enter `:Alpha`

> [!TIP]
> - Right click brings up a useful context menu (including LSP code actions), for those who still need a mouse ;)
> - See **config/keybinds.lua** to modify any main keybinds, including the leader key, which is `<space>` by default

### Workspaces
To allow quick switching between projects within the same terminal instance, I have implemented a ***workspaces*** plugin<br>
`<space>wo` - open workspace selector<br>
`<space>wa` - add current directory to workspaces<br>
`<space>wl` - list workspaces<br>
`<space>wr` - rename workspace<br>
`<space>wd` - remove current workspace<br>
> [!NOTE]
> Switching workspaces will open the workspace directory, close all other windows, and seamlessly sync all active terminal sessions to the new path.

### NvimTree
File and directory navigation is done through NvimTree, a Git integrated file explorer with type icons and high customizability<br>
`<space>e` - toggle tree<br>
`<space>fw` - open or focus tree window

### LSP (C, C++, Python, Lua)
`gd` - go to definition<br>
`gD` - go to declaration<br>
`gi` - go to implementation<br>
`go` - go to type definition<br>
`gr` - find references<br>
`K` - hover docs<br>
`<F2>` - rename symbol<br>
`<F3>` - format file<br>
`<F4>` - code actions<br>
`<space>fd` / `<space>fr` - same as `gd`/`gr` but through a fuzzy Telescope list (handy when there's more than one match, e.g. overloaded C++ functions)<br>
`<space>i` - add a directory to clangd's include path (writes to `compile_flags.txt`)<br>
`<space>I` - add dir + all subdirs to clangd's include path<br>
`<space>x` - reveal node in file explorer<br>
`tt` - open terminal dynamically at NvimTree node<br>

### ToggleTerm & Session Management
Terminals operate on a custom "Session" system. Only one session layout can exist at a time (either vertical or horizontal), holding up to 3 stacked terminal windows.<br>

**Session Toggles (Opens Term 1, or closes session if active):**
`<space>th` - Open vertical session on the **Left**<br>
`<space>tl` - Open vertical session on the **Right**<br>
`<space>tk` - Open horizontal session on **Top**<br>
`<space>tj` - Open horizontal session on **Bottom**<br>

**Window Management:**
`<space>tw` - Open the next available terminal instance (1-3) in the active session<br>
`<space>t[1-3]` - Focus or open terminal window 1, 2, or 3<br>
`<space>tc` - Change environment in the active terminal (Bash, PowerShell, CMD, Python, Node)<br>
`<space>tr` - Hard reset the active terminal back to the default (Bash) environment<br>
`<space>rr` - run code<br>
`<space>rf` - run current file

> [!IMPORTANT]
> Enter **Terminal** mode the same way you would enter insert mode, then return to normal mode before closing. See the Winbar at the top of any terminal window for quick hotkey reminders!

### Other notable plugins
- Harpoon
- Dap debugger
- Fugitive
- Telescope
- Autopairs
