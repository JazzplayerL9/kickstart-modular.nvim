local function find_asm_executable()
  local is_win = vim.fn.has 'win32' == 1
  local ext = is_win and '.exe' or ''

  local current_bin = vim.fn.expand '%:p:r' .. ext
  if current_bin ~= ext and vim.fn.executable(current_bin) == 1 then
    return current_bin
  end

  for _, pattern in ipairs { '*.s', '*.S', '*.asm' } do
    for _, src in ipairs(vim.fn.glob(pattern, false, true)) do
      local stem = vim.fn.fnamemodify(src, ':t:r')
      local candidate = vim.fs.joinpath(vim.fn.getcwd(), stem .. ext)
      if vim.fn.executable(candidate) == 1 then
        return candidate
      end
    end
  end

  return current_bin
end

return {
  name = 'asm-run',
  builder = function()
    return {
      cmd = { find_asm_executable() },
      components = { 'default' },
    }
  end,
  condition = {
    callback = function()
      return vim.bo.filetype == 'asm' or vim.fn.glob '*.s' ~= '' or vim.fn.glob '*.S' ~= ''
    end,
  },
}
