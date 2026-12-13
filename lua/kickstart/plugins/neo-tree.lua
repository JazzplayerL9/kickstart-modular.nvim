local function gh(repo)
  return 'https://github.com/' .. repo
end

-- Neo-tree is a Neovim plugin to browse the file system
-- https://github.com/nvim-neo-tree/neo-tree.nvim
-- Note: icons are provided by mini.icons (mocking nvim-web-devicons) in mini.lua.
vim.pack.add {
  { src = gh 'nvim-neo-tree/neo-tree.nvim', version = vim.version.range '*' },
  gh 'nvim-lua/plenary.nvim',
  gh 'MunifTanjim/nui.nvim',
  { src = gh 's1n7ax/nvim-window-picker', version = vim.version.range '2.*' },
  gh 'Crysthamus/nvim-file-operations',
}

local picker_filter_rules = {
  include_current_win = false,
  autoselect_one = true,
  bo = {
    filetype = {
      'neo-tree',
      'neo-tree-popup',
      'notify',
      'trouble',
      'Trouble',
      'OverseerList',
      'grug-far',
      'DiffviewFiles',
      'dapui_scopes',
      'dapui_breakpoints',
      'dapui_stacks',
      'dapui_watches',
      'dapui_console',
      'dap-repl',
    },
    buftype = { 'terminal', 'quickfix' },
  },
}

require('window-picker').setup {
  filter_rules = picker_filter_rules,
}

require('nvim-file-operations').setup()
vim.lsp.config('*', {
  capabilities = require('nvim-file-operations.config').default_capabilities(),
})

vim.keymap.set('n', '\\', '<Cmd>Neotree reveal<CR>', { desc = 'NeoTree reveal', silent = true })

local function open_in_main_window(state)
  local node = state.tree:get_node()
  if not node or node.type ~= 'file' then
    require('neo-tree.sources.filesystem.commands').open(state)
    return
  end

  local default_filter = require('window-picker.filters.default-window-filter'):new()
  default_filter:set_config(picker_filter_rules)
  local candidates = default_filter:filter_windows(vim.api.nvim_tabpage_list_wins(0))

  if #candidates == 0 then
    -- No normal editor window exists yet; let neo-tree open a new split next to the sidebar.
    require('neo-tree.sources.filesystem.commands').open(state)
    return
  end

  local winid = require('window-picker').pick_window()
  if winid and vim.api.nvim_win_is_valid(winid) and vim.bo[vim.api.nvim_win_get_buf(winid)].filetype ~= 'neo-tree' then
    vim.api.nvim_set_current_win(winid)
    vim.cmd.edit(vim.fn.fnameescape(node.path))
    require('neo-tree.events').fire_event(require('neo-tree.events').FILE_OPENED, node.path)
  end
end

require('neo-tree').setup {
  open_files_do_not_replace_types = {
    'terminal',
    'Trouble',
    'trouble',
    'qf',
    'edgy',
    'OverseerList',
    'grug-far',
    'DiffviewFiles',
    'dap-repl',
    'dapui_scopes',
    'dapui_breakpoints',
    'dapui_stacks',
    'dapui_watches',
    'dapui_console',
  },
  filesystem = {
    use_libuv_file_watcher = true,
    filtered_items = {
      visible = true,
      hide_dotfiles = false,
      hide_gitignored = false,
      hide_by_name = {
        -- '.DS_Store',
        -- 'thumbs.db',
      },
    },
    window = {
      mappings = {
        ['\\'] = 'close_window',
        ['<cr>'] = open_in_main_window,
        ['<2-LeftMouse>'] = open_in_main_window,
        ['s'] = 'split_with_window_picker',
        ['v'] = 'vsplit_with_window_picker',
      },
    },
  },
}

-- vim: ts=2 sts=2 sw=2 et
