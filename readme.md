# Luke's Neovim Config
My minimalistic Neovim configuration, built on the lazy.nvim plugin manager
## Usage
Many languages should work by default, but more can be added in **plugins/treesitter.lua**
### Navigation
Jump between windows using `<space>(h,j,k,l)` (same directions as vim)<br>
Resize current window with `Alt + (←,↓,↑,→)`<br>
Open new window to the right using `;`<br>
To return to home menu (Alpha plugin), enter `:Alpha`
> [!TIP]
> - Right click brings up a useful context menu, for those who still need a mouse ;)
> - See **config/keybinds.lua** to modify any main keybinds, including the leader key, which is `<space>` by default
### Workspaces
To allow quick switching between projects within the same terminal instance, I have implemented a ***workspaces*** plugin<br>
`<space>wo` - open workspace selector<br>
`<space>wa` - add current directory to workspaces<br>
`<space>wl` - list workspaces<br>
`<space>wr` - rename workspace<br>
`<space>wd` - remove current workspace<br>
> [!NOTE]
> Switching workspaces will open the workspace directory and close all other windows
### NvimTree
File and directory navigation is done through NvimTree, a Git integrated file explorer with type icons and high customizability<br>
`<space>e` - toggle tree<br>
`<space>fw` - open or focus tree window
### ToggleTerm & Coderunner
Run code using the built-in terminal<br>
`<space>t` - toggle terminal<br>
`<space>rr` - run code<br>
`<space>rf` - run current file
> [!IMPORTANT]
> Enter **Terminal** mode the same way you would enter insert mode, then return to normal mode before closing
### Other notable plugins
- Harpoon
- Dap debugger
- Fugitive
- Telescope
- Autopairs
