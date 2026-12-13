-- Enable faster startup by caching compiled Lua modules
vim.loader.enable()

-- Ensure user tool bin directories are on PATH (e.g. when launched from a GUI/desktop entry)
do
  local is_win = vim.fn.has 'win32' == 1
  local sep = is_win and ';' or ':'
  local home = vim.uv.os_homedir() or ''
  local cargo_home = vim.uv.os_getenv 'CARGO_HOME' or vim.fs.joinpath(home, '.cargo')
  local extra_dirs = { vim.fs.joinpath(cargo_home, 'bin') }
  if not is_win then
    table.insert(extra_dirs, vim.fs.joinpath(home, '.local', 'bin'))
  end
  local path = vim.env.PATH or ''
  for _, dir in ipairs(extra_dirs) do
    if vim.fn.isdirectory(dir) == 1 and not (sep .. path .. sep):find(sep .. dir .. sep, 1, true) then
      path = path == '' and dir or (path .. sep .. dir)
    end
  end
  vim.env.PATH = path
end

-- Set <space> as the leader key
-- See `:help mapleader`
--  NOTE: Must happen before plugins are loaded (otherwise wrong leader will be used)
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- Disable unused providers
vim.g.loaded_ruby_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_node_provider = 0
vim.g.loaded_python3_provider = 0

-- Set to true if you have a Nerd Font installed and selected in the terminal
vim.g.have_nerd_font = true

-- [[ Setting options ]]
require 'options'

-- [[ Basic Keymaps ]]
require 'keymaps'

-- [[ Set up vim.pack ]]
require 'pack'

-- [[ Configure and install plugins ]]
require 'plugins'

-- Ensure .asm files are treated as nasm for better highlighting/LSP
vim.filetype.add {
  extension = {
    asm = 'nasm',
  },
}

vim.o.exrc = true

-- The line beneath this is called `modeline`. See `:help modeline`
-- vim: ts=2 sts=2 sw=2 et
