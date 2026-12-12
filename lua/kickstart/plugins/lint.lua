-- Linting

vim.pack.add { 'https://github.com/mfussenegger/nvim-lint' }

local lint = require 'lint'
lint.linters_by_ft = {
  markdown = { 'markdownlint', 'vale' },
}

local lint_augroup = vim.api.nvim_create_augroup('lint', { clear = true })
vim.api.nvim_create_autocmd({ 'FileType', 'BufWritePost' }, {
  group = lint_augroup,
  callback = function(args)
    vim.schedule(function()
      if not vim.api.nvim_buf_is_valid(args.buf) then
        return
      end
      -- Only run the linter in normal, modifiable buffers to avoid noise
      -- in read-only or floating buffers (such as Markdown LSP hover popups).
      if vim.bo[args.buf].modifiable and vim.bo[args.buf].buftype == '' then
        vim.api.nvim_buf_call(args.buf, function()
          lint.try_lint()
        end)
      end
    end)
  end,
})

-- vim: ts=2 sts=2 sw=2 et
