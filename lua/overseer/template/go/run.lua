return {
  name = 'go-run',
  builder = function()
    local cmd = vim.fn.glob 'go.mod' ~= '' and { 'go', 'run', '.' } or { 'go', 'run', vim.fn.expand '%:p' }
    return {
      cmd = cmd,
      components = { 'default' },
    }
  end,
  condition = {
    callback = function()
      return vim.fn.glob 'go.mod' ~= '' or vim.bo.filetype == 'go'
    end,
  },
}
