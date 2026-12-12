local function gh(repo)
  return 'https://github.com/' .. repo
end

-- [[ mini.nvim ]]
-- Collection of various small independent plugins/modules
vim.pack.add { gh 'nvim-mini/mini.nvim' }

-- Load mini.icons and mock nvim-web-devicons for plugins that expect it
if vim.g.have_nerd_font then
  require('mini.icons').setup()
  MiniIcons.mock_nvim_web_devicons()
end

-- Better Around/Inside textobjects
--
-- Examples:
--  - va)  - [V]isually select [A]round [)]paren
--  - yiiq - [Y]ank [I]nside [I]+1 [Q]uote
--  - ci'  - [C]hange [I]nside [']quote
local ai = require 'mini.ai'
ai.setup {
  -- Avoid conflicts with built-in incremental selection on Neovim >= 0.12
  -- See `:help treesitter-incremental-selection`
  mappings = {
    around_next = 'aa',
    inside_next = 'ii',
  },
  n_lines = 500,
  custom_textobjects = {
    f = ai.gen_spec.treesitter { a = '@function.outer', i = '@function.inner' },
    c = ai.gen_spec.treesitter { a = '@class.outer', i = '@class.inner' },
  },
}

-- Add/delete/replace surroundings (brackets, quotes, etc.)
-- Mapped to `gz*` to avoid conflicting with flash.nvim on `s`
--
-- - gzaiw) - [S]urround [A]dd [I]nner [W]ord [)]Paren
-- - gzd'   - [S]urround [D]elete [']quotes
-- - gzr)'  - [S]urround [R]eplace [)] [']
require('mini.surround').setup {
  mappings = {
    add = 'gza',
    delete = 'gzd',
    find = 'gzf',
    find_left = 'gzF',
    highlight = 'gzh',
    replace = 'gzr',
    update_n_lines = 'gzn',
  },
}

-- Go forward/backward with square brackets
-- Disable treesitter `[t`/`]t` (neotest) and comment `[c`/`]c` (gitsigns) + `[C`/`]C` (0.13 multicursor)
require('mini.bracketed').setup {
  treesitter = { suffix = '' },
  comment = { suffix = '' },
}

-- Simple and easy statusline.
local statusline = require 'mini.statusline'
statusline.setup { use_icons = vim.g.have_nerd_font }

---@diagnostic disable-next-line: duplicate-set-field
statusline.section_location = function()
  return '%2l:%-2v'
end

-- vim: ts=2 sts=2 sw=2 et
