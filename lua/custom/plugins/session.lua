local function gh(repo)
  return 'https://github.com/' .. repo
end

vim.pack.add { gh 'folke/persistence.nvim' }

require('persistence').setup {}

vim.keymap.set('n', '<leader>ps', function()
  require('persistence').load()
end, { desc = '[P]ersistence: Restore [S]ession' })

vim.keymap.set('n', '<leader>pS', function()
  require('persistence').select()
end, { desc = '[P]ersistence: [S]elect Session' })

vim.keymap.set('n', '<leader>pl', function()
  require('persistence').load { last = true }
end, { desc = '[P]ersistence: Restore [L]ast Session' })

vim.keymap.set('n', '<leader>pd', function()
  require('persistence').stop()
end, { desc = "[P]ersistence: [D]on't Save Session" })

-- vim: ts=2 sts=2 sw=2 et
