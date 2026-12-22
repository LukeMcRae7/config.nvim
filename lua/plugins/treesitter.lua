return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  lazy = false,
  build = ":TSUpdate",
  config = function()
    local langs = {
      "c", "cpp", "java", "python", "go", "rust",
      "javascript", "typescript", "tsx", "json",
      "markdown", "markdown_inline", "lua", "vim", "vimdoc", "bash",
    }
    -- Safe guard handles both legacy master and rewritten main branches on fresh clones
    local ok_ts, ts = pcall(require, "nvim-treesitter")
    if ok_ts and type(ts.install) == "function" then
      ts.install(langs)
    else
      local ok_cfg, configs = pcall(require, "nvim-treesitter.configs")
      if ok_cfg then
        configs.setup({ ensure_installed = langs, highlight = { enable = true } })
      end
    end
    vim.api.nvim_create_autocmd("FileType", {
      pattern = langs,
      callback = function()
        pcall(vim.treesitter.start)
      end,
    })
  end,
}
