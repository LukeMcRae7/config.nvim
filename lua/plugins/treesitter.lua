return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  event = { "BufReadPost", "BufNewFile" },
  build = ":TSUpdate",
  config = function()
    local langs = {
      "c", "cpp", "java", "python", "go", "rust",
      "javascript", "typescript", "tsx", "json",
      "markdown", "markdown_inline", "lua", "vim", "vimdoc", "bash",
    }

    local ok_ts, ts = pcall(require, "nvim-treesitter")
    if ok_ts and type(ts.install) == "function" then
      local installed = {}
      if type(ts.get_installed) == "function" then
        for _, lang in ipairs(ts.get_installed()) do
          installed[lang] = true
        end
      end
      local missing = vim.tbl_filter(function(lang)
        return not installed[lang]
      end, langs)
      if #missing > 0 then
        ts.install(missing)
      end
    else
      local ok_cfg, configs = pcall(require, "nvim-treesitter.configs")
      if ok_cfg then
        configs.setup({ ensure_installed = langs, highlight = { enable = true } })
      end
    end

    vim.api.nvim_create_autocmd("FileType", {
      group = vim.api.nvim_create_augroup("nvim_treesitter_start", { clear = true }),
      pattern = langs,
      callback = function(ev)
        pcall(vim.treesitter.start, ev.buf)
      end,
    })

    -- Start highlighting on the buffer that triggered lazy-loading
    if vim.bo.filetype ~= "" and vim.tbl_contains(langs, vim.bo.filetype) then
      pcall(vim.treesitter.start, 0)
    end
  end,
}
