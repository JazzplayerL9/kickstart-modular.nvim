return {
  name = 'cpp-test',
  builder = function()
    return {
      cmd = { 'ctest', '--test-dir', 'build', '-C', 'Debug', '--output-on-failure' },
      components = { 'default' },
    }
  end,
  condition = {
    callback = function()
      return vim.fn.glob 'CMakeLists.txt' ~= ''
    end,
  },
}
