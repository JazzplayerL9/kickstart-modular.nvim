local function gh(repo)
  return 'https://github.com/' .. repo
end

-- [[ Formatting ]]
vim.pack.add { gh 'stevearc/conform.nvim' }
require('conform').setup {
  notify_on_error = false,
  format_on_save = function(bufnr)
    -- Only format C/C++ on save when the project provides a clang-format config.
    local ft = vim.bo[bufnr].filetype
    if ft == 'c' or ft == 'cpp' then
      if not vim.fs.root(bufnr, { '.clang-format', '_clang-format' }) then
        return nil
      end
    end
    return { timeout_ms = 1000 }
  end,
  default_format_opts = {
    lsp_format = 'fallback',
  },
  formatters_by_ft = {
    lua = { 'stylua' },
    python = { 'ruff_organize_imports', 'ruff_format' },
    rust = { 'rustfmt' },
    cs = { 'csharpier' },
    c = { 'clang-format' },
    cpp = { 'clang-format' },
    go = { 'gofmt' },
    json = { 'prettier' },
    jsonc = { 'prettier' },
  },
}

vim.keymap.set({ 'n', 'v' }, '<leader>f', function()
  require('conform').format { async = true }
end, { desc = '[F]ormat buffer' })

-- vim: ts=2 sts=2 sw=2 et
