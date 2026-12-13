local function pick_compiler()
  for _, c in ipairs { 'gcc', 'clang', 'cc' } do
    if vim.fn.executable(c) == 1 then
      return c
    end
  end
  return 'gcc'
end

local function uses_start_without_main()
  local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
  local has_start, has_main = false, false
  for _, line in ipairs(lines) do
    if line:match '%f[%w_]_start%f[^%w_]' then
      has_start = true
    end
    if line:match '%f[%w_]main%f[^%w_]' then
      has_main = true
    end
  end
  return has_start and not has_main
end

return {
  name = 'asm-build',
  builder = function()
    if vim.fn.glob 'Makefile' ~= '' then
      return {
        cmd = { 'make' },
        components = { 'default' },
      }
    end

    local is_win = vim.fn.has 'win32' == 1
    local ext = is_win and '.exe' or ''
    local file = vim.fn.expand '%:p'
    local bin = vim.fn.expand '%:p:r' .. ext
    local compiler = pick_compiler()

    local cmd = { compiler, '-g' }
    if compiler == 'gcc' or compiler == 'cc' then
      table.insert(cmd, '-Wa,-msyntax=intel,-mnaked-reg')
    end
    if uses_start_without_main() then
      table.insert(cmd, '-nostdlib')
    end
    table.insert(cmd, file)
    table.insert(cmd, '-o')
    table.insert(cmd, bin)

    return {
      cmd = cmd,
      components = { 'default' },
    }
  end,
  condition = {
    callback = function()
      return vim.bo.filetype == 'asm' or vim.fn.glob '*.s' ~= '' or vim.fn.glob '*.S' ~= ''
    end,
  },
}
