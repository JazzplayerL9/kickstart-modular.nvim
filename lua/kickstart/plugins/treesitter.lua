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
        'asm',
        'bash',
        'c',
        'cmake',
        'cpp',
        'c_sharp',
        'go',
        'gomod',
        'gosum',
        'html',
        'json',
        'lua',
        'luadoc',
        'markdown',
        'markdown_inline',
        'nasm',
        'ninja',
        'python',
        'query',
        'razor',
        'rust',
        'toml',
        'vim',
        'vimdoc',
      }

      -- Enable Treesitter features (Highlight, Folds, Indent) via autocmd
      -- This is the "new release" native-first approach for Neovim 0.11+
      vim.api.nvim_create_autocmd('FileType', {
        callback = function(event)
          local lang = vim.treesitter.language.get_lang(vim.bo[event.buf].filetype)
          if lang then
            -- Native highlighting (0.11+)
            local ok = pcall(vim.treesitter.start, event.buf)

            -- Native folding
            vim.wo.foldexpr = vim.treesitter.foldexpr
            vim.wo.foldmethod = 'expr'

            -- Indentation
            vim.bo.indentexpr = require('nvim-treesitter').indentexpr

            -- Buffer-local treesitter movement (keeps built-in [[/]] working in help, checkhealth, and terminal)
            if ok and vim.bo[event.buf].buftype == '' then
              local move = require 'nvim-treesitter-textobjects.move'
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
                end, { buf = event.buf, desc = spec[4] })
              end
            end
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
        move = {
          set_jumps = true,
        },
      }
    end,
  },
}
-- vim: ts=2 sts=2 sw=2 et
