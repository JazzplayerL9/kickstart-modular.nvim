local M = {}

local is_win = vim.fn.has 'win32' == 1

--- Return the system Python executable name for the current platform.
---@return string
function M.system_python()
  if not is_win and vim.fn.executable 'python3' == 1 then
    return 'python3'
  end
  return 'python'
end

--- Return the path to a tool inside a virtual environment directory.
---@param venv_dir string
---@param tool string
---@return string
function M.venv_bin(venv_dir, tool)
  local subdir = is_win and 'Scripts' or 'bin'
  local ext = is_win and '.exe' or ''
  return vim.fs.joinpath(venv_dir, subdir, tool .. ext)
end

--- Find an active or local virtual environment directory, if any.
---@return string|nil
function M.find_venv()
  local ok, vs = pcall(require, 'venv-selector')
  if ok and vs.venv then
    local venv = vs.venv()
    if venv and venv ~= '' and vim.fn.isdirectory(venv) == 1 then
      return venv
    end
  end

  local env_venv = vim.uv.os_getenv 'VIRTUAL_ENV'
  if env_venv and env_venv ~= '' and vim.fn.isdirectory(env_venv) == 1 then
    return env_venv
  end

  for _, name in ipairs { '.venv', 'venv' } do
    local dir = vim.fs.joinpath(vim.fn.getcwd(), name)
    if vim.fn.isdirectory(dir) == 1 and vim.fn.executable(M.venv_bin(dir, 'python')) == 1 then
      return dir
    end
  end

  return nil
end

--- Resolve the best Python executable (venv-selector, $VIRTUAL_ENV, local .venv/venv, or system).
---@return string
function M.resolve_python()
  local ok, vs = pcall(require, 'venv-selector')
  if ok and vs.python then
    local py = vs.python()
    if py and py ~= '' and vim.fn.executable(py) == 1 then
      return py
    end
  end

  local venv = M.find_venv()
  if venv then
    local py = M.venv_bin(venv, 'python')
    if vim.fn.executable(py) == 1 then
      return py
    end
  end

  return M.system_python()
end

--- Resolve a CLI tool inside the active/local venv first, then PATH.
---@param tool string
---@return string|nil
function M.resolve_tool(tool)
  local venv = M.find_venv()
  if venv then
    local bin = M.venv_bin(venv, tool)
    if vim.fn.executable(bin) == 1 then
      return bin
    end
  end

  if vim.fn.executable(tool) == 1 then
    return tool
  end

  return nil
end

return M
