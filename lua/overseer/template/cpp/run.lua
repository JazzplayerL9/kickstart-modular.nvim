local function is_c_executable(name, full_path, is_win)
  if is_win then
    return name:lower():match '%.exe$' ~= nil
  end
  if vim.fn.executable(full_path) ~= 1 then
    return false
  end
  local non_exe_patterns = {
    '%.so$',
    '%.so%.',
    '%.a$',
    '%.o$',
    '%.cmake$',
    '%.sh$',
    '%.py$',
    '%.txt$',
    '%.json$',
    '%.ninja$',
  }
  for _, pat in ipairs(non_exe_patterns) do
    if name:match(pat) then
      return false
    end
  end
  return true
end

local function find_c_executable()
  local is_win = vim.fn.has 'win32' == 1
  local ext = is_win and '.exe' or ''
  local build_dirs = {
    vim.fs.joinpath('build', 'Debug'),
    vim.fs.joinpath('build', 'debug'),
    'build',
    vim.fs.joinpath('build', 'bin', 'Debug'),
    vim.fs.joinpath('build', 'bin'),
  }
  for _, dir in ipairs(build_dirs) do
    if vim.fn.isdirectory(dir) == 1 then
      for name, ftype in vim.fs.dir(dir) do
        if ftype == 'file' or ftype == 'link' then
          local full = vim.fs.joinpath(vim.fn.getcwd(), dir, name)
          if is_c_executable(name, full, is_win) then
            return full
          end
        end
      end
    end
  end
  return vim.fn.expand '%:p:r' .. ext
end

return {
  name = 'cpp-run',
  builder = function()
    return {
      cmd = { find_c_executable() },
      components = { 'default' },
    }
  end,
  condition = {
    callback = function()
      return vim.fn.glob 'CMakeLists.txt' ~= '' or vim.bo.filetype == 'c' or vim.bo.filetype == 'cpp'
    end,
  },
}
