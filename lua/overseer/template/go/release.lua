return {
  name = 'go-release',
  builder = function()
    return {
      cmd = { 'go', 'build', '-ldflags=-s -w', './...' },
      components = { 'default' },
    }
  end,
  condition = {
    callback = function()
      return vim.fn.glob 'go.mod' ~= '' or vim.bo.filetype == 'go'
    end,
  },
}
