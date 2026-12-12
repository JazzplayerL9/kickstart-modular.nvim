local function gh(repo)
  return 'https://github.com/' .. repo
end

vim.pack.add {
  gh 'nvim-neotest/nvim-nio',
  gh 'nvim-lua/plenary.nvim',
  gh 'antoinemadec/FixCursorHold.nvim',
  { src = gh 'nvim-treesitter/nvim-treesitter', version = 'main' },
  gh 'rouge8/neotest-rust',
  gh 'Issafalcon/neotest-dotnet',
  gh 'nvim-neotest/neotest-python',
  gh 'fredrikaverpil/neotest-golang',
  gh 'nvim-neotest/neotest',
}

require('neotest').setup {
  adapters = {
    require 'neotest-rust',
    require 'neotest-dotnet',
    require 'neotest-python' {
      dap = { adapter_name = 'debugpy' },
    },
    require 'neotest-golang',
  },
}

vim.keymap.set('n', '<leader>tr', function()
  require('neotest').run.run()
end, { desc = '[T]est [R]un nearest' })
vim.keymap.set('n', '<leader>tf', function()
  require('neotest').run.run(vim.fn.expand '%')
end, { desc = '[T]est [F]ile' })
vim.keymap.set('n', '<leader>ts', function()
  require('neotest').summary.toggle()
end, { desc = '[T]est [S]ummary' })
vim.keymap.set('n', '<leader>to', function()
  require('neotest').output_panel.toggle()
end, { desc = '[T]est [O]utput' })
vim.keymap.set('n', '[t', function()
  require('neotest').jump.prev { status = 'failed' }
end, { desc = 'Jump to [P]revious failed test' })
vim.keymap.set('n', ']t', function()
  require('neotest').jump.next { status = 'failed' }
end, { desc = 'Jump to [N]ext failed test' })

-- vim: ts=2 sts=2 sw=2 et
