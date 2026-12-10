return {
  {
    'akinsho/toggleterm.nvim',
    version = '*',
    opts = {
      size = 15,
      direction = 'horizontal',
    },
    keys = {
      { '<leader>st', '<cmd>ToggleTerm<cr>', desc = '[S]mall [T]erminal toggle' },
    },
  },
}
