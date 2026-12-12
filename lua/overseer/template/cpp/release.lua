local function pick_compiler(is_cpp)
  local compilers = is_cpp and { 'clang++', 'g++', 'c++' } or { 'clang', 'gcc', 'cc' }
  for _, c in ipairs(compilers) do
    if vim.fn.executable(c) == 1 then
      return c
    end
  end
  return compilers[1]
end

return {
  name = 'cpp-release',
  builder = function()
    if vim.fn.glob 'CMakeLists.txt' ~= '' then
      local configure_cmd = {
        'cmake',
        '-S',
        '.',
        '-B',
        'build-release',
        '-DCMAKE_BUILD_TYPE=Release',
        '-DCMAKE_EXPORT_COMPILE_COMMANDS=ON',
      }
      if vim.fn.has 'win32' == 0 and vim.fn.executable 'ninja' == 1 then
        table.insert(configure_cmd, '-G')
        table.insert(configure_cmd, 'Ninja')
      end
      local components = { 'default' }
      if vim.fn.filereadable(vim.fs.joinpath('build-release', 'CMakeCache.txt')) == 0 then
        table.insert(components, {
          'dependencies',
          tasks = { { cmd = configure_cmd } },
          sequential = true,
        })
      end
      return {
        cmd = { 'cmake', '--build', 'build-release', '--config', 'Release' },
        components = components,
      }
    elseif vim.fn.glob 'Makefile' ~= '' then
      return {
        cmd = { 'make' },
        components = { 'default' },
      }
    else
      local is_cpp = vim.bo.filetype == 'cpp'
      local ext = vim.fn.has 'win32' == 1 and '.exe' or ''
      local file = vim.fn.expand '%:p'
      local bin = vim.fn.expand '%:p:r' .. ext
      return {
        cmd = { pick_compiler(is_cpp), '-O2', '-Wall', '-Wextra', file, '-o', bin },
        components = { 'default' },
      }
    end
  end,
  condition = {
    callback = function()
      return vim.fn.glob 'CMakeLists.txt' ~= '' or vim.bo.filetype == 'c' or vim.bo.filetype == 'cpp'
    end,
  },
}
