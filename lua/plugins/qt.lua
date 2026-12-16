-- qt.lua -- self-contained Qt development support for Neovim under WSL.
--
-- Drop this in lua/plugins/qt.lua (lazy.nvim) or require it from init.lua.
-- It has no plugin dependencies of its own: everything it uses is core
-- Neovim, plus optional integration with toggleterm and which-key if they
-- happen to be present.
--
-- ---------------------------------------------------------------------
-- REQUIREMENTS
--   Neovim >= 0.11              (vim.lsp.config / vim.lsp.enable)
--   clangd on PATH              (Mason installs one; a Linux build under WSL)
--   The project must contain    scripts/qt.sh
--                               scripts/wslpath-cdb.py
--                               CMakePresets.json
--
-- The shell scripts are per-project files, not editor config, so they live
-- in the repo rather than in here. :QtDoctor reports what is missing.
--
-- ---------------------------------------------------------------------
-- WHAT IT DOES
--   1. Canonicalises /mnt/<drive> path casing (drvfs is case-insensitive,
--      Linux clangd is not -- a mismatch silently breaks the LSP).
--   2. Configures clangd for cross-targeting a Windows mingw build from a
--      Linux clangd.
--   3. Build/run/test/clean keys that drive scripts/qt.sh, with output in a
--      "Coderunner" terminal that doubles as the app's console. Everything
--      on the Windows side is launched through PowerShell.
--   4. Registers which-key descriptions if which-key is loaded.
--
-- Everything is scoped by marker file: a buffer only gets Qt behaviour if
-- scripts/qt.sh exists in its directory or a parent. Other projects are
-- untouched -- makeprg is set buffer-locally, keys fall through, and the
-- LSP config only differs from stock clangd in ways that are correct
-- everywhere.
--
-- ---------------------------------------------------------------------
-- CONFIGURATION
-- Set vim.g.qt_nvim before this file loads to override any of the defaults
-- in `cfg` below. For example, in init.lua:
--
--   vim.g.qt_nvim = {
--       qt_version = "6.8.2",
--       llvm_dir   = "llvm-mingw1801_64",
--       manage_lsp = false,   -- if your own lsp config owns clangd
--       runners    = { haskell = "runghc $file" },
--   }

if vim.g.loaded_qt_support then
    return {}
end
vim.g.loaded_qt_support = true

local user = type(vim.g.qt_nvim) == "table" and vim.g.qt_nvim or {}

local cfg = vim.tbl_extend("force", {
    -- Toolchain, in Linux-visible form
    qt_root = "/mnt/c/Qt",
    qt_version = "6.11.1",
    qt_kit_name = "llvm-mingw_64",
    llvm_dir = "llvm-mingw1706_64",

    -- Project detection
    marker = "scripts/qt.sh",

    -- Which halves to own. Turn off anything your own config handles.
    manage_lsp = true,
    manage_casing = true,
    manage_keys = true,
    manage_makeprg = true,

    -- Runner terminal
    runner_label = "Coderunner",
    term_size = 15,

    -- Extra or overriding single-file runners, merged over the defaults.
    -- Placeholders: $dir $file $fileName $fileNameWithoutExt
    runners = {},

    -- Key prefixes
    run_prefix = "<leader>r",
    code_prefix = "<leader>c",
}, user)

local uv = vim.uv or vim.loop
local is_wsl = vim.fn.has("wsl") == 1
local is_windows = vim.fn.has("win32") == 1

local QT_KIT = cfg.qt_root .. "/" .. cfg.qt_version .. "/" .. cfg.qt_kit_name
local LLVM_BIN = cfg.qt_root .. "/Tools/" .. cfg.llvm_dir .. "/bin"

------------------------------------------------------------------------
-- 1. Path casing
--
-- /mnt/c matches case-insensitively, so `cd` accepts any spelling and
-- fs_realpath echoes back whatever you gave it (realpath resolves symlinks
-- and "..", never case). Linux clangd is case-sensitive and matches open
-- buffers against compile_commands.json by exact string, so a wrongly
-- cased cwd produces "no compile command" on files that are plainly in the
-- database.
------------------------------------------------------------------------

--- Rewrite a path to the casing that is actually on disk.
--- Walks one component at a time; exact matches beat case-insensitive ones,
--- so genuinely case-sensitive directories still resolve correctly.
--- No-ops off WSL and off /mnt/<drive>/, where it costs nothing.
local function true_case(path)
    if not path or path == "" then
        return path
    end
    if not is_wsl or not path:match("^/mnt/%a/") then
        return path
    end

    local resolved = "/mnt"
    for part in path:sub(#"/mnt" + 1):gmatch("[^/]+") do
        local dir = uv.fs_scandir(resolved)
        local match = nil
        if dir then
            local lowered = part:lower()
            while true do
                local name = uv.fs_scandir_next(dir)
                if not name then
                    break
                end
                if name == part then
                    match = name
                    break
                end
                if not match and name:lower() == lowered then
                    match = name
                end
            end
        end
        -- Components that do not exist pass through unchanged: callers may
        -- be building a path that is not on disk yet.
        resolved = resolved .. "/" .. (match or part)
    end
    return resolved
end

local fixing_cwd = false

local function fix_cwd()
    if fixing_cwd then
        return
    end
    local cwd = vim.fn.getcwd()
    local real = true_case(cwd)
    if real and real ~= cwd then
        fixing_cwd = true
        local ok = pcall(vim.cmd, "cd " .. vim.fn.fnameescape(real))
        fixing_cwd = false
        if ok then
            vim.notify(
                ("cwd case corrected\n  was: %s\n  now: %s"):format(cwd, real),
                vim.log.levels.WARN
            )
        end
    end
end

if cfg.manage_casing and is_wsl then
    vim.api.nvim_create_autocmd("VimEnter", { callback = fix_cwd })
    vim.api.nvim_create_autocmd("DirChanged", { pattern = "global", callback = fix_cwd })
    vim.api.nvim_create_user_command("QtFixCwd", fix_cwd, {
        desc = "Re-cd to the on-disk casing of the current directory",
    })
end

------------------------------------------------------------------------
-- 2. Project detection
------------------------------------------------------------------------

local function buf_dir()
    local name = vim.api.nvim_buf_get_name(0)
    if name == "" or vim.bo.buftype ~= "" then
        return vim.fn.getcwd()
    end
    return vim.fs.dirname(name)
end

--- Nearest ancestor containing the marker file, or nil.
--- Deliberately uncached: a handful of stat calls is cheap, and adding the
--- script to a project takes effect immediately.
local function qt_root(start)
    start = start or buf_dir()
    if not start or start == "" then
        return nil
    end
    if vim.fn.filereadable(start .. "/" .. cfg.marker) == 1 then
        return start
    end
    for dir in vim.fs.parents(start) do
        if vim.fn.filereadable(dir .. "/" .. cfg.marker) == 1 then
            return dir
        end
    end
    return nil
end

------------------------------------------------------------------------
-- 3. clangd
--
-- Under WSL this must be a Linux clangd cross-targeting mingw. A Windows
-- clangd.exe would speak in C:\ URIs this Neovim cannot open, and
-- rewriting them mid-stream would mean recomputing every LSP
-- Content-Length header.
------------------------------------------------------------------------

local function clangd_exe()
    if not is_wsl then
        for _, c in ipairs({
            LLVM_BIN .. "/clangd" .. (is_windows and ".exe" or ""),
            cfg.qt_root .. "/Tools/QtCreator/bin/clang/bin/clangd"
            .. (is_windows and ".exe" or ""),
        }) do
            if vim.fn.executable(c) == 1 then
                return c
            end
        end
    end
    return "clangd"
end

if cfg.manage_lsp then
    local clangd_cmd = {
        clangd_exe(),
        "--background-index",
        "--clang-tidy",
        "--completion-style=detailed",
        "--header-insertion=iwyu",
        "--function-arg-placeholders",
        "--pch-storage=memory",
        "--all-scopes-completion",
        "-j=4",
    }

    -- --query-driver is deliberately absent under WSL: clangd would have to
    -- execute a PE binary, and interop would let it, yielding include paths
    -- in C:\ form that Linux clangd cannot read. `qt.sh clangd-config`
    -- resolves that information ahead of time instead.
    if not is_wsl and vim.fn.isdirectory(LLVM_BIN) == 1 then
        table.insert(clangd_cmd, "--query-driver=" .. LLVM_BIN .. "/clang*")
    end

    vim.lsp.config("clangd", {
        cmd = clangd_cmd,
        filetypes = { "c", "cpp", "objc", "objcpp", "cuda" },
        -- CMakePresets.json ahead of compile_commands.json so the project
        -- root wins over a database in a build subdirectory.
        root_markers = {
            ".clangd",
            "CMakePresets.json",
            "compile_commands.json",
            "CMakeLists.txt",
            ".git",
        },
        init_options = {
            -- Used for files with no entry at all: a scratch header, or a
            -- directory that has never been built.
            fallbackFlags = { "-std=c++17" },
            clangdFileStatus = true,
            usePlaceholders = true,
            completeUnimported = true,
        },
    })

    -- Harmless if mason-lspconfig also enables it; enabling twice is a
    -- no-op. Needed when nothing else does.
    pcall(vim.lsp.enable, "clangd")
end

local function get_clangd()
    return vim.lsp.get_clients({ bufnr = 0, name = "clangd" })[1]
end

--- .cpp <-> .h. The single most useful Qt binding: every widget class is a
--- header/source pair.
local function switch_source_header()
    local client = get_clangd()
    if not client then
        vim.notify("No clangd client attached to this buffer", vim.log.levels.WARN)
        return
    end
    client:request("textDocument/switchSourceHeader", { uri = vim.uri_from_bufnr(0) }, function(err, result)
        if err then
            vim.notify("switchSourceHeader: " .. tostring(err.message), vim.log.levels.ERROR)
            return
        end
        if not result then
            vim.notify("No corresponding source/header file", vim.log.levels.WARN)
            return
        end
        vim.cmd.edit(vim.uri_to_fname(result))
    end, 0)
end

--- Answers the question you actually have when includes go red: does
--- clangd have a compile command for THIS file, or is it guessing?
--- Checking that a database exists on disk is not the same question.
local function clangd_status()
    local client = get_clangd()
    if not client then
        vim.notify("No clangd client attached to this buffer", vim.log.levels.WARN)
        return
    end

    local root = client.config.root_dir or vim.fn.getcwd()
    local lines = {
        "clangd: " .. (client.config.cmd[1] or "?"),
        "root:   " .. root,
    }

    local yaml = vim.fn.expand("~/.config/clangd/config.yaml")
    lines[#lines + 1] = "config: "
        .. (vim.fn.filereadable(yaml) == 1 and yaml or "none (run :QtClangdConfig)")

    local db_path = root .. "/compile_commands.json"
    if vim.fn.filereadable(db_path) ~= 1 then
        lines[#lines + 1] = "db:     NOT FOUND at " .. db_path
        lines[#lines + 1] = "        run :QtConfigure to generate and translate it"
        vim.notify(table.concat(lines, "\n"), vim.log.levels.WARN)
        return
    end

    local ok, db = pcall(vim.json.decode, table.concat(vim.fn.readfile(db_path), "\n"))
    if not ok or type(db) ~= "table" then
        lines[#lines + 1] = "db:     " .. db_path .. " (unparseable)"
        vim.notify(table.concat(lines, "\n"), vim.log.levels.ERROR)
        return
    end

    lines[#lines + 1] = ("db:     %s (%d entries)"):format(db_path, #db)

    local has_target = false
    for _, e in ipairs(db) do
        local text = e.command or table.concat(e.arguments or {}, " ")
        if type(text) == "string" and text:find("--target=", 1, true) then
            has_target = true
            break
        end
    end
    if not has_target then
        lines[#lines + 1] = "target: MISSING from compile commands (run :QtCdb)"
    end

    local file = vim.api.nvim_buf_get_name(0)
    local dir = vim.fs.dirname(file)
    local in_db, siblings = false, 0
    for _, e in ipairs(db) do
        if type(e.file) == "string" then
            if e.file == file then
                in_db = true
            end
            if vim.fs.dirname(e.file) == dir then
                siblings = siblings + 1
            end
        end
    end

    local level = vim.log.levels.INFO
    if in_db then
        lines[#lines + 1] = "entry:  this file IS in the database"
    else
        -- Expected for headers: the database only ever holds .cpp entries.
        -- clangd infers header flags from a same-named source file, then
        -- from other files in the same directory.
        lines[#lines + 1] = "entry:  not in the database (normal for a header)"
        lines[#lines + 1] = ("        %d entries in this directory to infer from"):format(siblings)
        if siblings == 0 then
            lines[#lines + 1] = "        NOTHING to infer from -- clangd is using fallback"
            lines[#lines + 1] = "        flags. Give this header a .cpp and list both in"
            lines[#lines + 1] = "        the CMake target."
            level = vim.log.levels.WARN
        end
    end

    vim.notify(table.concat(lines, "\n"), level)
end

------------------------------------------------------------------------
-- 4. Runner terminal
--
-- Prefers the host config's session hook if one exists, so the runner
-- joins the same terminal session as everything else. Falls back to a
-- self-managed split otherwise.
------------------------------------------------------------------------

local runner = { win = nil, job = nil }

local function winbar_escape(s)
    return (tostring(s):gsub("%%", "%%%%"))
end

local function truncate(s, n)
    s = tostring(s)
    if #s <= n then
        return s
    end
    return "…" .. s:sub(#s - n + 2)
end

-- The rerun binding, spelled for display. Derived from the configured
-- prefix rather than hardcoded, so it stays honest if the prefix changes.
local rerun_key = (cfg.run_prefix .. "r"):gsub("<leader>", "<spc>")

local function style_runner_win(win, display, interactive)
    vim.wo[win].number = false
    vim.wo[win].relativenumber = false
    vim.wo[win].signcolumn = "no"
    vim.wo[win].foldcolumn = "0"
    vim.wo[win].spell = false
    vim.wo[win].winbar = string.format(
        "%%#Keyword# 󰆍 TERM %s %%#Normal#| %%#String#%s %%#Normal#| %s%%#String#󰑓 Rerun %%#Comment#%s%%#Normal#",
        winbar_escape(cfg.runner_label),
        winbar_escape(truncate(display or "", 40)),
        interactive and "%#String#󰗧 stdin live%#Normal# | " or "",
        rerun_key
    )
end

local function open_own_runner(cmd, cwd, display, interactive)
    local reuse = runner.win and vim.api.nvim_win_is_valid(runner.win)
    if reuse then
        vim.api.nvim_set_current_win(runner.win)
        vim.cmd("enew")
    else
        vim.cmd("botright " .. cfg.term_size .. "split | enew")
        runner.win = vim.api.nvim_get_current_win()
    end

    local opts = { cwd = cwd }
    if vim.fn.has("nvim-0.11") == 1 then
        opts.term = true
        runner.job = vim.fn.jobstart({ "bash", "-lc", cmd }, opts)
    else
        runner.job = vim.fn.termopen({ "bash", "-lc", cmd }, opts)
    end

    vim.bo.bufhidden = "wipe"
    style_runner_win(runner.win, display, interactive)
    if interactive then
        vim.cmd("startinsert")
    end
end

--- `interactive` makes the terminal a live console for the process: it
--- enters terminal mode so stdin reaches the app and its output streams
--- in. Use it for anything that runs the executable, not for builds.
local function run_in_terminal(cmd, cwd, display, interactive)
    if type(_G.ToggleTerm_Run) == "function" then
        _G.ToggleTerm_Run(cmd, { cwd = cwd, display = display, interactive = interactive })
        return
    end
    open_own_runner(cmd, cwd, display, interactive)
end

------------------------------------------------------------------------
-- 5. Build / run
------------------------------------------------------------------------

-- Subcommands that end up launching the executable, so the terminal must
-- behave as its console.
-- Subcommands that end up launching the executable, so the terminal must
-- behave as its console. `test` is deliberately absent: ctest output is a
-- report to scroll through, not something you type into.
local RUNS_APP = { run = true, br = true }

local last = nil

local function qt(sub)
    local root = qt_root()
    if not root then
        return false
    end
    local preset = vim.b.qt_preset or vim.g.qt_preset
    local cmd = "./" .. cfg.marker .. " " .. sub
    if preset then
        cmd = "PRESET=" .. vim.fn.shellescape(preset) .. " " .. cmd
    end
    local display = "qt.sh " .. sub
    local interactive = RUNS_APP[sub] or false
    last = { cmd = cmd, cwd = root, display = display, interactive = interactive }
    run_in_terminal(cmd, root, display, interactive)
    return true
end

local function qt_or_warn(sub)
    if not qt(sub) then
        vim.notify(
            "Not in a Qt project (no " .. cfg.marker .. " in any parent directory)",
            vim.log.levels.WARN
        )
    end
end

-- Single-file runners, for scratch work outside a Qt project.
-- Deliberately the plain system compiler, not the llvm-mingw cross
-- toolchain: a scratch .cpp under WSL should build a Linux binary that
-- runs, not a PE that does not.
local single_file = vim.tbl_extend("force", {
    -- Plain system compilers, deliberately not the llvm-mingw cross
    -- toolchain: a scratch .cpp under WSL should build a Linux binary that
    -- runs, not a PE that does not.
    c = "cd $dir && gcc $fileName -o $fileNameWithoutExt && $dir/$fileNameWithoutExt",
    cpp = "cd $dir && g++ -std=c++17 $fileName -o $fileNameWithoutExt && $dir/$fileNameWithoutExt",
    java = "cd $dir && javac $fileName && java -cp $dir $fileNameWithoutExt",
    go = "cd $dir && go run $fileName",
    rust = "cd $dir && cargo run",
    python = "python3 -u $file",
    javascript = "node $file",
    typescript = "deno run $file",
    lua = "lua $file",
    sh = "bash $file",
    zsh = "zsh $file",
    make = "make",
}, cfg.runners or {})

--- $fileNameWithoutExt must be substituted before $fileName, since the
--- latter is a prefix of the former. Replacements are functions, not
--- strings, so a % in a path is not read as a gsub escape.
local function build_file_command()
    local tmpl = single_file[vim.bo.filetype]
    if not tmpl or vim.fn.expand("%:p") == "" then
        return nil
    end
    local dir, stem = vim.fn.expand("%:p:h"), vim.fn.expand("%:t:r")
    local base, full = vim.fn.expand("%:t"), vim.fn.expand("%:p")
    local cmd = tmpl:gsub("%$fileNameWithoutExt", function() return stem end)
    cmd = cmd:gsub("%$fileName", function() return base end)
    cmd = cmd:gsub("%$file", function() return full end)
    cmd = cmd:gsub("%$dir", function() return dir end)
    return cmd
end

local function run_file()
    local cmd = build_file_command()
    if not cmd then
        vim.notify("No runner for filetype '" .. vim.bo.filetype .. "'", vim.log.levels.WARN)
        return
    end
    local dir = vim.fn.expand("%:p:h")
    last = { cmd = cmd, cwd = dir, display = vim.fn.expand("%:t"), interactive = true }
    run_in_terminal(cmd, dir, last.display, true)
end

local function build_to_quickfix()
    if not qt_root() then
        vim.cmd("make") -- untouched default outside a Qt project
        return
    end
    vim.cmd("silent make")
    local qf = vim.fn.getqflist({ size = 0 })
    if qf.size and qf.size > 0 then
        vim.cmd("copen")
    else
        vim.cmd("cclose")
        vim.notify("Build OK", vim.log.levels.INFO)
    end
end

local function clean_with_confirm()
    if not qt_root() then
        vim.notify("Not in a Qt project", vim.log.levels.WARN)
        return
    end
    local choice = vim.fn.confirm(
        "Delete the build directory? The next build will be a full rebuild.",
        "&No\n&Yes",
        1
    )
    if choice == 2 then
        qt("clean")
    end
end

------------------------------------------------------------------------
-- 6. Commands
------------------------------------------------------------------------

local commands = {
    QtConfigure = { "configure", "cmake --preset via qt.sh" },
    QtBuild = { "build", "cmake --build via qt.sh" },
    QtRun = { "run", "Launch the exe with Qt DLLs on PATH" },
    QtBuildRun = { "br", "Build then run" },
    QtTest = { "test", "Build, then ctest (--output-on-failure)" },
    QtClean = { "clean", "Delete the build directory" },
    QtDeploy = { "deploy", "windeployqt into the build directory" },
    QtDoctor = { "doctor", "Check the toolchain and project scaffolding" },
    QtCdb = { "cdb", "Regenerate compile_commands.json" },
    QtClangdConfig = { "clangd-config", "Regenerate ~/.config/clangd/config.yaml" },
}

for name, spec in pairs(commands) do
    vim.api.nvim_create_user_command(name, function()
        qt_or_warn(spec[1])
    end, { desc = spec[2] })
end

vim.api.nvim_create_user_command("QtPreset", function(opts)
    if opts.args == "" then
        vim.notify("PRESET = " .. (vim.g.qt_preset or "llvm-debug (qt.sh default)"))
    else
        vim.g.qt_preset = opts.args
        vim.notify("PRESET = " .. opts.args)
    end
end, { nargs = "?", desc = "Get/set the CMake preset used by qt.sh" })

vim.api.nvim_create_user_command("QtStatus", clangd_status, {
    desc = "clangd status for the current buffer",
})

------------------------------------------------------------------------
-- 7. makeprg
--
-- Buffer-local, and only for buffers inside a Qt project, so :make in
-- unrelated C/C++ projects keeps whatever it had.
------------------------------------------------------------------------

if cfg.manage_makeprg then
    vim.api.nvim_create_autocmd("FileType", {
        pattern = { "c", "cpp", "objc", "objcpp" },
        callback = function(ev)
            local name = vim.api.nvim_buf_get_name(ev.buf)
            if name == "" then
                return
            end
            local root = qt_root(vim.fs.dirname(name))
            if not root then
                return
            end
            -- qt.sh rewrites C:\... into /mnt/c/... on the way through, so
            -- these are plain clang diagnostics by the time quickfix sees them.
            vim.bo[ev.buf].makeprg = (root .. "/" .. cfg.marker .. " build"):gsub(" ", "\\ ")
            vim.bo[ev.buf].errorformat = table.concat({
                "%f:%l:%c: %trror: %m",
                "%f:%l:%c: %tarning: %m",
                "%f:%l:%c: %tote: %m",
                "%f:%l: %trror: %m",
                "%f:%l: %tarning: %m",
            }, ",")
        end,
    })
end

------------------------------------------------------------------------
-- 8. Keymaps
------------------------------------------------------------------------

if cfg.manage_keys then
    local r, c = cfg.run_prefix, cfg.code_prefix
    local function map(lhs, rhs, desc)
        vim.keymap.set("n", lhs, rhs, { desc = desc })
    end

    map(r .. "r", function()
        -- From inside the runner window there is no file to work from, so
        -- repeat whatever ran last. This is the winbar's "Rerun" hint.
        if vim.bo.buftype == "terminal" and last then
            run_in_terminal(last.cmd, last.cwd, last.display, last.interactive)
        elseif not qt("br") then
            run_file()
        end
    end, "Build + run (or rerun)")

    map(r .. "f", run_file, "Run current file")
    map(r .. "b", build_to_quickfix, "Build → quickfix")
    map(r .. "c", function() qt_or_warn("configure") end, "CMake configure")
    map(r .. "d", function() qt_or_warn("deploy") end, "Deploy (windeployqt)")
    map(r .. "t", function() qt_or_warn("test") end, "Build + ctest")
    map(r .. "x", clean_with_confirm, "Clean build directory")

    map(c .. "h", switch_source_header, "Switch source/header (clangd)")
    map(c .. "s", clangd_status, "clangd status")
    map(c .. "r", "<cmd>LspRestart clangd<cr>", "Restart clangd")

    -- which-key descriptions, if it is loaded. Purely cosmetic.
    local ok, wk = pcall(require, "which-key")
    if ok and wk.add then
        pcall(wk.add, {
            { r, group = "Run / Build" },
            { c, group = "Code / LSP" },
            { r .. "r", desc = "Build + run (or rerun)" },
            { r .. "f", desc = "Run current file" },
            { r .. "b", desc = "Build → quickfix" },
            { r .. "c", desc = "CMake configure" },
            { r .. "t", desc = "Build + ctest" },
            { r .. "d", desc = "Deploy (windeployqt)" },
            { r .. "x", desc = "Clean build directory" },
            { c .. "h", desc = "Switch source/header (clangd)" },
            { c .. "s", desc = "clangd status" },
            { c .. "r", desc = "Restart clangd" },
        })
    end
end

-- Exposed for host configs that want to reuse these.
_G.QtSupport = {
    true_case = true_case,
    qt_root = qt_root,
    run = qt,
    status = clangd_status,
    switch_source_header = switch_source_header,
}

-- Empty lazy.nvim spec: this file wires things up, it does not install a
-- plugin. Everything above runs at spec-collection time, which is early
-- enough for vim.lsp.config to be seen by mason-lspconfig's auto-enable.
return {}
