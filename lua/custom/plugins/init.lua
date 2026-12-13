local function gh(repo)
  return 'https://github.com/' .. repo
end

vim.pack.add {
  gh 'nvim-lua/plenary.nvim',
  gh 'nvim-telescope/telescope.nvim',
  gh 'MoaidHathot/dotnet.nvim',
  gh 'stevearc/overseer.nvim',
  gh 'folke/trouble.nvim',
  gh 'folke/flash.nvim',
  gh 'nvim-treesitter/nvim-treesitter-context',
  gh 'seblyng/roslyn.nvim',
  gh 'stevearc/oil.nvim',
}

-- dotnet.nvim
require('dotnet').setup {}
vim.api.nvim_create_autocmd('FileType', {
  pattern = { 'cs', 'fsharp', 'vb' },
  callback = function(event)
    local map = function(keys, func, desc)
      vim.keymap.set('n', keys, func, { buf = event.buf, desc = '.NET: ' .. desc })
    end
    map('<leader>np', '<cmd>DotnetUI new_item<cr>', '[N]ew [P]roject/Item')
    map('<leader>na', '<cmd>DotnetUI project package add<cr>', '[A]dd Package')
    map('<leader>nx', '<cmd>DotnetUI project package remove<cr>', 'Remove Package')
    map('<leader>nr', '<cmd>DotnetUI project reference add<cr>', 'Add [R]eference')
    map('<leader>nd', '<cmd>DotnetUI project reference remove<cr>', 'Remove Reference')
  end,
})

-- overseer.nvim
require('overseer').setup {
  templates = { 'builtin', 'cargo', 'dotnet', 'rust', 'python', 'release', 'asm', 'nasm', 'cpp', 'go' },
  component_aliases = {
    ['default'] = {
      { 'on_output_parse', problem_matcher = { '$rustc', '$mscompile', '$gcc' } },
      { 'on_exit_set_status' },
      { 'on_complete_notify' },
      { 'on_output_quickfix', open_on_exit = 'failure' },
    },
  },
}

vim.keymap.set('n', '<leader>rb', function()
  local overseer = require 'overseer'
  if vim.fn.glob '*.sln' ~= '' or vim.fn.glob '*.csproj' ~= '' then
    overseer.run_task { name = 'dotnet-build', autostart = true }
  elseif vim.fn.glob 'Cargo.toml' ~= '' then
    overseer.run_task { name = 'cargo-build', autostart = true }
  elseif vim.fn.glob 'requirements.txt' ~= '' or vim.fn.glob 'pyproject.toml' ~= '' then
    overseer.run_task { name = 'python-install-requirements', autostart = true }
  elseif vim.bo.filetype == 'nasm' or vim.fn.glob '*.nasm' ~= '' then
    overseer.run_task { name = 'nasm-build', autostart = true }
  elseif vim.bo.filetype == 'asm' or vim.fn.glob '*.s' ~= '' or vim.fn.glob '*.S' ~= '' or vim.fn.glob '*.asm' ~= '' then
    overseer.run_task { name = 'asm-build', autostart = true }
  elseif vim.fn.glob 'CMakeLists.txt' ~= '' or vim.bo.filetype == 'c' or vim.bo.filetype == 'cpp' then
    overseer.run_task { name = 'cpp-build', autostart = true }
  elseif vim.fn.glob 'go.mod' ~= '' or vim.bo.filetype == 'go' then
    overseer.run_task { name = 'go-build', autostart = true }
  else
    overseer.run_task()
  end
end, { desc = 'Task: [B]uild' })

vim.keymap.set('n', '<leader>rl', function()
  local overseer = require 'overseer'
  if vim.fn.glob '*.sln' ~= '' or vim.fn.glob '*.csproj' ~= '' then
    overseer.run_task { name = 'dotnet-release', autostart = true }
  elseif vim.fn.glob 'Cargo.toml' ~= '' then
    overseer.run_task { name = 'cargo-release', autostart = true }
  elseif vim.fn.glob 'CMakeLists.txt' ~= '' or vim.bo.filetype == 'c' or vim.bo.filetype == 'cpp' then
    overseer.run_task { name = 'cpp-release', autostart = true }
  elseif vim.fn.glob 'go.mod' ~= '' or vim.bo.filetype == 'go' then
    overseer.run_task { name = 'go-release', autostart = true }
  else
    overseer.run_task()
  end
end, { desc = 'Task: Re[l]ease Build' })

vim.keymap.set('n', '<leader>rr', function()
  local overseer = require 'overseer'
  if vim.fn.glob '*.sln' ~= '' or vim.fn.glob '*.csproj' ~= '' then
    overseer.run_task { name = 'dotnet-run', autostart = true }
  elseif vim.fn.glob 'Cargo.toml' ~= '' then
    overseer.run_task { name = 'cargo-run', autostart = true }
  elseif vim.bo.filetype == 'python' then
    overseer.run_task { name = 'python-run', autostart = true }
  elseif vim.bo.filetype == 'nasm' or vim.fn.glob '*.nasm' ~= '' then
    overseer.run_task { name = 'nasm-run', autostart = true }
  elseif vim.bo.filetype == 'asm' or vim.fn.glob '*.s' ~= '' or vim.fn.glob '*.S' ~= '' or vim.fn.glob '*.asm' ~= '' then
    overseer.run_task { name = 'asm-run', autostart = true }
  elseif vim.fn.glob 'CMakeLists.txt' ~= '' or vim.bo.filetype == 'c' or vim.bo.filetype == 'cpp' then
    overseer.run_task { name = 'cpp-run', autostart = true }
  elseif vim.fn.glob 'go.mod' ~= '' or vim.bo.filetype == 'go' then
    overseer.run_task { name = 'go-run', autostart = true }
  else
    overseer.run_task()
  end
end, { desc = 'Task: [R]un' })

vim.keymap.set('n', '<leader>rt', function()
  local overseer = require 'overseer'
  if vim.fn.glob '*.sln' ~= '' or vim.fn.glob '*.csproj' ~= '' then
    overseer.run_task { name = 'dotnet-test', autostart = true }
  elseif vim.fn.glob 'Cargo.toml' ~= '' then
    overseer.run_task { name = 'cargo-test', autostart = true }
  elseif vim.bo.filetype == 'python' or vim.fn.glob 'pytest.ini' ~= '' or vim.fn.glob 'tests/' ~= '' then
    overseer.run_task { name = 'python-test', autostart = true }
  elseif vim.fn.glob 'CMakeLists.txt' ~= '' then
    overseer.run_task { name = 'cpp-test', autostart = true }
  elseif vim.fn.glob 'go.mod' ~= '' or vim.bo.filetype == 'go' then
    overseer.run_task { name = 'go-test', autostart = true }
  else
    overseer.run_task()
  end
end, { desc = 'Task: [T]est' })

vim.keymap.set('n', '<leader>ro', '<cmd>OverseerToggle<cr>', { desc = 'Task: [O]pen list' })
vim.keymap.set('n', '<leader>ra', '<cmd>OverseerTaskAction<cr>', { desc = 'Task: [A]ction' })
vim.keymap.set('n', '<leader>rs', '<cmd>lsp restart<cr>', { desc = 'Task: [S]tart/Restart LSP' })
vim.keymap.set('n', '<leader>rm', '<cmd>OverseerRun<cr>', { desc = 'Task: [M]anual run' })

-- trouble.nvim
require('trouble').setup {}
vim.keymap.set('n', '<leader>q', '<cmd>Trouble diagnostics toggle<cr>', { desc = 'Diagnostics (Trouble)' })
vim.keymap.set('n', '<leader>xX', '<cmd>Trouble diagnostics toggle filter.buf=0<cr>', { desc = 'Buffer Diagnostics (Trouble)' })
vim.keymap.set('n', '<leader>o', '<cmd>Trouble symbols toggle focus=false<cr>', { desc = 'Symbols (Trouble)' })
vim.keymap.set('n', '<leader>cl', '<cmd>Trouble lsp toggle focus=false win.position=right<cr>', { desc = 'LSP Definitions / references / ... (Trouble)' })
vim.keymap.set('n', '<leader>xL', '<cmd>Trouble loclist toggle<cr>', { desc = 'Location List (Trouble)' })
vim.keymap.set('n', '<leader>xQ', '<cmd>Trouble qflist toggle<cr>', { desc = 'Quickfix List (Trouble)' })

-- flash.nvim
require('flash').setup {}
vim.keymap.set({ 'n', 'x', 'o' }, 's', function()
  require('flash').jump()
end, { desc = 'Flash' })
vim.keymap.set({ 'n', 'x', 'o' }, 'S', function()
  require('flash').treesitter()
end, { desc = 'Flash Treesitter' })
vim.keymap.set('o', 'r', function()
  require('flash').remote()
end, { desc = 'Remote Flash' })
vim.keymap.set({ 'o', 'x' }, 'R', function()
  require('flash').treesitter_search()
end, { desc = 'Treesitter Search' })
vim.keymap.set('c', '<c-s>', function()
  require('flash').toggle()
end, { desc = 'Toggle Flash Search' })

-- nvim-treesitter-context
require('treesitter-context').setup {
  enable = true,
  max_lines = 3,
  min_window_height = 0,
  line_numbers = true,
  multiline_threshold = 20,
  trim_scope = 'outer',
  mode = 'cursor',
  separator = nil,
  zindex = 20,
  on_attach = nil,
}

-- roslyn.nvim
---@module 'roslyn.config'
---@type RoslynNvimConfig
require('roslyn').setup {}

-- oil.nvim (opened explicitly via `-` / `:Oil` so it doesn't hijack Neo-tree on directory open)
require('oil').setup {
  default_file_explorer = false,
}
vim.keymap.set('n', '-', '<cmd>Oil<cr>', { desc = 'Open parent directory (Oil)' })

-- Iterate over all sibling Lua files in this directory and load them.
-- `vim.fs.dir()` iteration order is unspecified; catppuccin is loaded first in `lua/plugins.lua`.
local plugins_dir = vim.fs.joinpath(vim.fn.stdpath 'config', 'lua', 'custom', 'plugins')
for file_name, type in vim.fs.dir(plugins_dir, { follow = true }) do
  if (type == 'file' or type == 'link') and file_name:match '%.lua$' and file_name ~= 'init.lua' then
    local module = file_name:gsub('%.lua$', '')
    require('custom.plugins.' .. module)
  end
end

-- vim: ts=2 sts=2 sw=2 et
