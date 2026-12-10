return {
  { -- Highlight, edit, and navigate code
    'nvim-treesitter/nvim-treesitter',
    branch = 'main',
    lazy = false,
    build = ':TSUpdate',
    config = function()
      -- [[ Configure Treesitter ]] See `:help nvim-treesitter`

      -- Standard parser management
      require('nvim-treesitter').setup()

      require('nvim-treesitter').install {
        'bash',
        'c',
        'html',
        'lua',
        'luadoc',
        'markdown',
        'markdown_inline',
        'query',
        'vim',
        'vimdoc',
        'rust',
        'toml',
        'c_sharp',
        'python',
        'ninja',
        'nasm',
        'json',
      }

      -- Enable Treesitter features (Highlight, Folds, Indent) via autocmd
      -- This is the "new release" native-first approach for Neovim 0.11+
      vim.api.nvim_create_autocmd('FileType', {
        callback = function()
          local lang = vim.treesitter.language.get_lang(vim.bo.filetype)
          if lang then
            -- Native highlighting (0.11+)
            pcall(vim.treesitter.start)

            -- Native folding
            vim.wo.foldexpr = vim.treesitter.foldexpr
            vim.wo.foldmethod = 'expr'

            -- Indentation
            vim.bo.indentexpr = require('nvim-treesitter').indentexpr
          end
        end,
      })
    end,
    dependencies = {
      'nvim-treesitter/nvim-treesitter-textobjects',
    },
  },
  {
    'nvim-treesitter/nvim-treesitter-textobjects',
    branch = 'main',
    config = function()
      require('nvim-treesitter-textobjects').setup {
        select = {
          lookahead = true,
        },
        move = {
          set_jumps = true,
        },
      }

      local select = require 'nvim-treesitter-textobjects.select'
      local move = require 'nvim-treesitter-textobjects.move'

      local select_maps = {
        ['af'] = { '@function.outer', 'Select outer function' },
        ['if'] = { '@function.inner', 'Select inner function' },
        ['ac'] = { '@class.outer', 'Select outer class' },
        ['ic'] = { '@class.inner', 'Select inner class' },
      }
      for lhs, spec in pairs(select_maps) do
        vim.keymap.set({ 'x', 'o' }, lhs, function()
          select.select_textobject(spec[1], 'textobjects')
        end, { desc = spec[2] })
      end

      local move_maps = {
        { ']m', move.goto_next_start, '@function.outer', 'Next function start' },
        { ']]', move.goto_next_start, '@class.outer', 'Next class start' },
        { ']M', move.goto_next_end, '@function.outer', 'Next function end' },
        { '][', move.goto_next_end, '@class.outer', 'Next class end' },
        { '[m', move.goto_previous_start, '@function.outer', 'Previous function start' },
        { '[[', move.goto_previous_start, '@class.outer', 'Previous class start' },
        { '[M', move.goto_previous_end, '@function.outer', 'Previous function end' },
        { '[]', move.goto_previous_end, '@class.outer', 'Previous class end' },
      }
      for _, spec in ipairs(move_maps) do
        vim.keymap.set({ 'n', 'x', 'o' }, spec[1], function()
          spec[2](spec[3], 'textobjects')
        end, { desc = spec[4] })
      end
    end,
  },
}
-- vim: ts=2 sts=2 sw=2 et
