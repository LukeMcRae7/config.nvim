-- lua/plugins/code_runner.lua
--
-- Reduced to just the plugin and its commands. Everything that used to be
-- here has moved or been removed:
--
--   * require("toggleterm").setup(...)  -- REMOVED. toggleterm.lua already
--     calls setup(), so whichever loaded last silently won and the other
--     config was discarded. Only the dedicated file should call it. If you
--     want the <C-\> open_mapping back, add it there.
--
--   * mode = "toggleterm"  -- CHANGED to "term". Terminals created by
--     code_runner are foreign to the session manager in toggleterm.lua:
--     they never get setup_term_win, are not in Session.wins, and would be
--     left orphaned by close_session. "term" is at least honest about
--     being a separate window.
--
--   * <leader>rr / <leader>rf / <leader>rc  -- REMOVED. qt.lua owns the
--     <leader>r prefix. rr and rf were duplicates; rc was a real collision
--     (RunClose here, CMake configure there) resolved by load order, which
--     is not something to rely on.
--
--   * the filetype table  -- MOVED to qt.lua's `single_file`, so one table
--     drives both the keymaps and the Coderunner terminal. Extend it with
--     vim.g.qt_nvim.runners rather than editing either file.
--
--   * RunFileToggleTerm  -- REMOVED, it was :RunFile under another name.
--   * before_run_filetype  -- REMOVED, empty stub.
--
-- What is left is worth keeping only if you use :RunCode / :RunProject
-- directly, or code_runner's project-scoped configuration. If you do not,
-- delete this file: qt.lua covers single-file running on its own.

return {
    "CRAG666/code_runner.nvim",
    -- Lazy on the commands, so it costs nothing at startup and cannot race
    -- with toggleterm.lua or qt.lua during setup.
    cmd = { "RunCode", "RunFile", "RunProject", "RunClose" },
    config = function()
        require("code_runner").setup({
            mode = "term",
            focus = true,
            startinsert = false,
            term = {
                position = "bot",
                size = 15,
            },

            -- Kept in sync with qt.lua's single_file table. These are only
            -- reached via :RunCode / :RunFile; the <leader>r keys go
            -- through qt.lua and land in the Coderunner terminal instead.
            filetype = {
                c = {
                    "cd $dir &&",
                    "gcc $fileName -o $fileNameWithoutExt &&",
                    "./$fileNameWithoutExt",
                },
                cpp = {
                    "cd $dir &&",
                    "g++ -std=c++17 $fileName -o $fileNameWithoutExt &&",
                    "./$fileNameWithoutExt",
                },
                java = {
                    "cd $dir &&",
                    "javac $fileName &&",
                    "java -cp $dir $fileNameWithoutExt",
                },
                go = "cd $dir && go run $fileName",
                rust = {
                    "cd $dir &&",
                    "cargo run",
                },
                python = "python3 -u $file",
                javascript = "node $file",
                typescript = "deno run $file",
                lua = "lua $file",
                sh = "bash $file",
                zsh = "zsh $file",
                make = "make",
            },
        })
    end,
}
