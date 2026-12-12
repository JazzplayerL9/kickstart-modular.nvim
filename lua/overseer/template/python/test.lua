local env = require 'custom.python_env'

return {
  name = 'python-test',
  builder = function()
    local pytest = env.resolve_tool 'pytest'
    local cmd = pytest and { pytest } or { env.resolve_python(), '-m', 'unittest', 'discover' }
    return {
      cmd = cmd,
      components = {
        'default',
      },
    }
  end,
  condition = {
    callback = function()
      return vim.bo.filetype == 'python'
        or vim.fn.glob 'requirements.txt' ~= ''
        or vim.fn.glob 'pyproject.toml' ~= ''
        or vim.fn.glob 'setup.py' ~= ''
        or vim.fn.glob 'tests/' ~= ''
    end,
  },
}
