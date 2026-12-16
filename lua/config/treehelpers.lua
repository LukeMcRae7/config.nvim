local M = {}

-- Single source of truth for menu accent colors. Add/change a rule here and
-- it applies everywhere a menu is styled (top-level menus AND any nested
-- submenu), instead of having to edit matching if/elseif chains in multiple
-- files.
local MENU_ACCENTS = {
    { match = "Delete", hl = "MenuDelete" },
    { match = "Trash", hl = "MenuDelete" },
    { match = "Lsp Actions", hl = "MenuAccent" },
    { match = "Open in terminal", hl = "MenuAccent" },
}

local function accent_for(name)
    if not name then return nil end
    for _, rule in ipairs(MENU_ACCENTS) do
        if name:find(rule.match, 1, true) then
            return rule.hl
        end
    end
    return nil -- strips nvzone/menu's built-in zebra-striping
end

-- Recursively re-styles a menu (top-level items AND nested submenus) with
-- our own highlight groups instead of nvzone/menu's un-themed defaults.
--
-- nvzone/menu submenus (e.g. the "Lsp Actions" entry in its bundled
-- `menus.default`) are declared as `items = "lsp"` -- a STRING that the
-- plugin resolves to its OWN `menus.lsp` module lazily, the moment you open
-- that submenu. Resolving + re-styling it ourselves here, and poisoning
-- Lua's module cache with the styled version (below), means it stays
-- styled no matter how nvzone/menu ends up resolving that name internally.
--
-- `menu` may be a string (e.g. "default", "lsp", "nvimtree" -- resolved via
-- require("menus.<name>"), same convention menu.open() itself uses) or an
-- already-built items table.
function M.style_menu(menu)
    local cache_key = nil

    if type(menu) == "string" then
        cache_key = "menus." .. menu
        local ok, resolved = pcall(require, cache_key)
        if not ok or type(resolved) ~= "table" then
            return menu -- couldn't resolve it ourselves; let the plugin handle it as-is
        end
        menu = resolved
    end

    menu = vim.deepcopy(menu)

    for _, item in ipairs(menu) do
        if item.name then
            item.hl = accent_for(item.name)
        end
        if item.items then
            item.items = M.style_menu(item.items)
        end
    end

    -- Patch Lua's module cache so that if nvzone/menu resolves this same
    -- menu name internally (e.g. when opening a nested submenu by name
    -- rather than using the table we hand it), it gets our styled version
    -- too, instead of falling back to the plugin's unstyled defaults.
    if cache_key then
        package.loaded[cache_key] = menu
    end

    return menu
end

-- nvzone/menu is built on a separate rendering library, nvzone/volt. Every
-- floating window volt draws -- the top-level menu AND any nested submenu
-- alike -- is tagged with filetype "VoltWindow", which gives us a reliable
-- hook regardless of how deep a submenu is nested.
--
-- volt manages its own small, fixed set of highlight groups (confirmed from
-- its source, lua/volt/highlights.lua) that it derives from your active
-- colorscheme's Normal/Comment/Function/diff colors and then applies with
-- vim.api.nvim_set_hl(0, name, val) -- UNCONDITIONALLY, even if you already
-- defined that group yourself (there's an open, unmerged upstream fix for
-- this: nvzone/volt PR #14). Those are the groups actually painting the
-- menu chrome, dividers, and keybind-hint text -- not anything named
-- "Menu*" that we control. The groups it owns are:
--   ExDarkBg, ExDarkBorder, ExBlack2Bg, ExBlack2Border,
--   ExBlack3Bg, ExBlack3Border, ExRed, ExYellow, ExBlue, ExGreen,
--   CommentFg, ExLightGrey
-- (CommentFg is derived straight from your Comment highlight's fg, so it's
-- the most likely source of the keybind-hint color; ExLightGrey/ExBlack2Bg/
-- ExBlack3Bg are the likely candidates for divider lines and row shading.)
--
-- Rather than trying to out-guess exactly which of those governs which
-- visual element, we redirect the whole known set -- via window-local
-- `winhighlight`, which always wins over a global definition regardless of
-- when/how volt (re)sets it -- onto our own groups. That's the only way to
-- guarantee consistency without patching the plugin itself.
local chrome_registered = false
function M.ensure_menu_chrome()
    if chrome_registered then return end
    chrome_registered = true

    local remap = {
        "Normal:MenuNormal",
        "NormalFloat:MenuNormal",
        "FloatBorder:MenuBorder",
        "CursorLine:MenuSel",
        "ExDarkBg:MenuNormal",
        "ExDarkBorder:MenuBorder",
        "ExBlack2Bg:MenuSel",
        "ExBlack2Border:MenuBorder",
        "ExBlack3Bg:MenuNormal",
        "ExBlack3Border:MenuBorder",
        "ExRed:MenuDelete",
        "ExBlue:MenuAccent",
        "CommentFg:MenuHint",
        "ExLightGrey:MenuHint",
    }

    vim.api.nvim_create_autocmd("FileType", {
        pattern = "VoltWindow",
        callback = function(args)
            vim.schedule(function()
                local win = vim.fn.bufwinid(args.buf)
                if win == -1 then return end
                vim.wo[win].winhighlight = table.concat(remap, ",")
            end)
        end,
    })
end
M.ensure_menu_chrome()

function M.node_dir(node)
    if node.type == "directory" then
        return node.absolute_path
    end
    return vim.fn.fnamemodify(node.absolute_path, ":h")
end

function M.add_compile_flags(dirs)
    if not dirs or #dirs == 0 then
        vim.notify("No directories to add", vim.log.levels.WARN)
        return
    end

    local flags_file = vim.fn.getcwd() .. "/compile_flags.txt"
    local f, err = io.open(flags_file, "a")
    if not f then
        vim.notify("Could not open " .. flags_file .. ": " .. tostring(err), vim.log.levels.ERROR)
        return
    end
    for _, dir in ipairs(dirs) do
        f:write("-I" .. dir .. "\n")
    end
    f:close()

    vim.notify(
        ("Added %d include path%s to compile_flags.txt"):format(#dirs, #dirs == 1 and "" or "s"),
        vim.log.levels.INFO
    )

    vim.schedule(function()
        pcall(vim.cmd, "LspRestart")
    end)
end

function M.dirs_recursive(dir)
    local out = vim.fn.systemlist({ "find", dir, "-type", "d" })
    if vim.v.shell_error ~= 0 or type(out) ~= "table" or #out == 0 then
        return { dir }
    end
    return out
end

function M.open_terminal_at(dir)
    -- FIXED: Use the custom ToggleTerm session manager so it follows the "bottom" default
    if _G.ToggleTerm_OpenDir then
        _G.ToggleTerm_OpenDir(dir)
        return
    end

    -- Fallback in case toggleterm isn't loaded properly
    local ok, terms = pcall(require, "toggleterm.terminal")
    if not ok then
        vim.notify("toggleterm is not available", vim.log.levels.ERROR)
        return
    end

    local existing = terms.get_all()[1]
    if existing then
        if not existing:is_open() then
            existing:open()
        end
        existing:change_dir(dir)
        existing:focus()
        return
    end

    terms.Terminal:new({ dir = dir }):toggle()
end

function M.reveal_in_explorer(node)
    local path = node and node.absolute_path or vim.fn.getcwd()
    local is_dir = node and node.type == "directory" or vim.fn.isdirectory(path) == 1

    if vim.fn.has("wsl") == 1 then
        local win_path = vim.fn.system({ "wslpath", "-w", path }):gsub("[\n\r]", "")
        if is_dir then
            vim.fn.jobstart({ "explorer.exe", win_path }, { detach = true })
        else
            vim.fn.jobstart({ "explorer.exe", "/select," .. win_path }, { detach = true })
        end
    elseif vim.fn.has("win32") == 1 then
        if is_dir then
            vim.fn.jobstart({ "explorer.exe", path }, { detach = true })
        else
            vim.fn.jobstart({ "explorer.exe", "/select," .. path }, { detach = true })
        end
    elseif vim.fn.has("mac") == 1 then
        if is_dir then
            vim.fn.jobstart({ "open", path }, { detach = true })
        else
            vim.fn.jobstart({ "open", "-R", path }, { detach = true })
        end
    else
        if not is_dir then path = vim.fn.fnamemodify(path, ":h") end
        vim.fn.jobstart({ "xdg-open", path }, { detach = true })
    end
end

function M.nvimtree_menu(node)
    local dir = M.node_dir(node)

    local ok, base = pcall(require, "menus.nvimtree")
    if not ok or type(base) ~= "table" then
        vim.notify("Could not extend the NvimTree menu, showing the default one", vim.log.levels.WARN)
        return "nvimtree"
    end

    local menu = vim.deepcopy(base)

    for _, item in ipairs(menu) do
        if item.name and item.name:find("Open in terminal", 1, true) then
            item.cmd = function()
                M.open_terminal_at(dir)
            end
            item.rtxt = "tt"
            break
        end
    end

    local new_items = {
        {
            name = "  Add to include path",
            cmd = function()
                M.add_compile_flags({ dir })
            end,
            rtxt = "<leader>i",
        },
        {
            name = "  Add all subdirs",
            cmd = function()
                M.add_compile_flags(M.dirs_recursive(dir))
            end,
            rtxt = "<leader>I",
        },
    }

    if node.type == "directory" then
        table.insert(new_items, {
            name = "  Reveal in file explorer",
            cmd = function()
                M.reveal_in_explorer(node)
            end,
            rtxt = "<leader>x",
        })
    end

    table.insert(new_items, { name = "separator" })

    local cut_idx
    for i, item in ipairs(menu) do
        if item.name and item.name:find("Cut", 1, true) then
            cut_idx = i
            break
        end
    end
    cut_idx = cut_idx or (#menu + 1)

    for i = #new_items, 1, -1 do
        table.insert(menu, cut_idx, new_items[i])
    end

    return M.style_menu(menu)
end

return M
