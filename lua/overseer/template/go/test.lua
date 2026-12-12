return {
  name = 'go-test',
  builder = function()
    return {
      cmd = { 'go', 'test', '-v', './...' },
      components = { 'default' },
    }
  end,
  condition = {
    callback = function()
      return vim.fn.glob 'go.mod' ~= '' or vim.bo.filetype == 'go'
    end,
  },
}
