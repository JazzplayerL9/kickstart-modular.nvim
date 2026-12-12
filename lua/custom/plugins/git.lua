local function gh(repo)
  return 'https://github.com/' .. repo
end

vim.pack.add {
  gh 'nvim-lua/plenary.nvim',
  gh 'sindrets/diffview.nvim',
  gh 'nvim-telescope/telescope.nvim',
  gh 'NeogitOrg/neogit',
}

require('diffview').setup {}

require('neogit').setup {
  integrations = {
    telescope = true,
    diffview = true,
  },
}

vim.keymap.set('n', '<leader>gg', '<cmd>Neogit<cr>', { desc = '[G]it UI (Neogit)' })
vim.keymap.set('n', '<leader>gD', '<cmd>DiffviewOpen<cr>', { desc = '[G]it [D]iffview Open' })
vim.keymap.set('n', '<leader>gh', '<cmd>DiffviewFileHistory %<cr>', { desc = '[G]it file [h]istory' })
vim.keymap.set('n', '<leader>gH', '<cmd>DiffviewFileHistory<cr>', { desc = '[G]it repo [H]istory' })
vim.keymap.set('n', '<leader>gx', '<cmd>DiffviewClose<cr>', { desc = '[G]it Diffview Close' })

-- vim: ts=2 sts=2 sw=2 et
