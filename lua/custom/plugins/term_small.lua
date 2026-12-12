local function gh(repo)
  return 'https://github.com/' .. repo
end

vim.pack.add {
  { src = gh 'akinsho/toggleterm.nvim', version = vim.version.range '*' },
}

require('toggleterm').setup {
  size = 15,
  direction = 'horizontal',
}

vim.keymap.set('n', '<leader>st', '<cmd>ToggleTerm<cr>', { desc = '[S]mall [T]erminal toggle' })

-- vim: ts=2 sts=2 sw=2 et
