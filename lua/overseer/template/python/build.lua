local env = require 'custom.python_env'

return {
  name = 'python-install-requirements',
  builder = function()
    local venv = env.find_venv()
    local target_venv = venv or vim.fs.joinpath(vim.fn.getcwd(), '.venv')
    local target_py = env.venv_bin(target_venv, 'python')

    local cmd = vim.fn.glob 'requirements.txt' ~= ''
        and { target_py, '-m', 'pip', 'install', '-r', 'requirements.txt' }
      or { target_py, '-m', 'pip', 'install', '-e', '.' }

    local components = { 'default' }
    if not venv then
      table.insert(components, {
        'dependencies',
        tasks = { { cmd = { env.system_python(), '-m', 'venv', '.venv' } } },
        sequential = true,
      })
    end

    return {
      cmd = cmd,
      components = components,
    }
  end,
  condition = {
    callback = function()
      return vim.fn.glob 'requirements.txt' ~= '' or vim.fn.glob 'pyproject.toml' ~= ''
    end,
  },
}
