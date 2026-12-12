local function gh(repo)
  return 'https://github.com/' .. repo
end

vim.pack.add { gh 'MagicDuck/grug-far.nvim' }

require('grug-far').setup {}

vim.keymap.set('n', '<leader>sR', function()
  require('grug-far').open()
end, { desc = '[S]earch and [R]eplace (GrugFar)' })

vim.keymap.set('v', '<leader>sR', function()
  require('grug-far').with_visual_selection()
end, { desc = '[S]earch and [R]eplace (GrugFar)' })

-- vim: ts=2 sts=2 sw=2 et
