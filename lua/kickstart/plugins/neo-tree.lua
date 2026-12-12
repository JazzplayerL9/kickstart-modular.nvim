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

require('window-picker').setup {
  filter_rules = {
    include_current_win = false,
    autoselect_one = true,
    bo = {
      filetype = { 'neo-tree', 'neo-tree-popup', 'notify' },
      buftype = { 'terminal', 'quickfix' },
    },
  },
  -- Fallback if every window was filtered out
  filter_func = function(window_ids, filters)
    local default_filter = require('window-picker.filters.default-window-filter'):new()
    default_filter:set_config(filters)
    local filtered = default_filter:filter_windows(window_ids)

    if #filtered == 0 then
      return { vim.api.nvim_get_current_win() }
    end

    return filtered
  end,
}

require('nvim-file-operations').setup()
vim.lsp.config('*', {
  capabilities = require('nvim-file-operations.config').default_capabilities(),
})

vim.keymap.set('n', '\\', '<Cmd>Neotree reveal<CR>', { desc = 'NeoTree reveal', silent = true })

require('neo-tree').setup {
  filesystem = {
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
        ['<cr>'] = function(state)
          local node = state.tree:get_node()
          if node.type == 'file' then
            local winid = require('window-picker').pick_window()
            if winid then
              vim.api.nvim_set_current_win(winid)
              require('neo-tree.sources.filesystem.commands').open(state)
            end
          else
            require('neo-tree.sources.filesystem.commands').open(state)
          end
        end,
        ['s'] = 'split_with_window_picker',
        ['v'] = 'vsplit_with_window_picker',
      },
    },
  },
}

-- vim: ts=2 sts=2 sw=2 et
