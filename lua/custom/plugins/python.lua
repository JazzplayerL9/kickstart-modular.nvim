local function gh(repo)
  return 'https://github.com/' .. repo
end

vim.pack.add {
  gh 'neovim/nvim-lspconfig',
  gh 'nvim-telescope/telescope.nvim',
  gh 'mfussenegger/nvim-dap-python',
  { src = gh 'linux-cultist/venv-selector.nvim', version = 'main' },
}

require('venv-selector').setup {}
vim.keymap.set('n', '<leader>vs', '<cmd>VenvSelect<cr>', { desc = '[V]env [S]elect' })

-- vim: ts=2 sts=2 sw=2 et
