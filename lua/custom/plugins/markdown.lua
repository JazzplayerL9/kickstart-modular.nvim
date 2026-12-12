local function gh(repo)
  return 'https://github.com/' .. repo
end

vim.pack.add { gh 'MeanderingProgrammer/render-markdown.nvim' }

require('render-markdown').setup {
  completions = {
    blink = { enabled = true },
  },
  latex = { enabled = false },
}

vim.keymap.set('n', '<leader>tm', '<cmd>RenderMarkdown toggle<cr>', { desc = '[T]oggle [M]arkdown render' })

-- vim: ts=2 sts=2 sw=2 et
