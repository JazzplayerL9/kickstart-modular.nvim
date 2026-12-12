return {
  name = 'go-build',
  builder = function()
    return {
      cmd = { 'go', 'build', './...' },
      components = { 'default' },
    }
  end,
  condition = {
    callback = function()
      return vim.fn.glob 'go.mod' ~= '' or vim.bo.filetype == 'go'
    end,
  },
}
