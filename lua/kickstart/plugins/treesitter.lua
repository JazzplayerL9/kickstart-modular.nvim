local function gh(repo)
  return 'https://github.com/' .. repo
end

-- [[ Configure Treesitter ]]
-- Used to highlight, edit, and navigate code
-- See `:help nvim-treesitter-intro`
vim.pack.add {
  { src = gh 'nvim-treesitter/nvim-treesitter', version = 'main' },
  { src = gh 'nvim-treesitter/nvim-treesitter-textobjects', version = 'main' },
}

require('nvim-treesitter').setup()
require('nvim-treesitter-textobjects').setup {
  move = {
    set_jumps = true,
  },
}

-- Ensure parsers are installed
local parsers = {
  'asm',
  'bash',
  'c',
  'cmake',
  'cpp',
  'c_sharp',
  'diff',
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
  'yaml',
}
require('nvim-treesitter').install(parsers)

---@param buf integer
---@param language string
local function treesitter_try_attach(buf, language)
  if not vim.api.nvim_buf_is_valid(buf) then
    return
  end

  -- Check if a parser exists and load it
  if not vim.treesitter.language.add(language) then
    return
  end

  -- Enable syntax highlighting and other treesitter features
  vim.treesitter.start(buf, language)

  -- Enable treesitter based folds
  vim.api.nvim_buf_call(buf, function()
    vim.wo.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
    vim.wo.foldmethod = 'expr'
  end)

  -- Enable treesitter indentation only when an indent query exists,
  -- otherwise fall back to Vim's built-in indentation
  local has_indent_query = vim.treesitter.query.get(language, 'indents') ~= nil
  if has_indent_query then
    vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
  end

  -- Buffer-local treesitter movement (keeps built-in [[/]] working in help, checkhealth, and terminal)
  if vim.bo[buf].buftype == '' then
    local move = require 'nvim-treesitter-textobjects.move'
    local move_maps = {
      { ']m', move.goto_next_start, '@function.outer', 'Next function start' },
      { ']]', move.goto_next_start, '@class.outer', 'Next class start' },
      { ']M', move.goto_next_end, '@function.outer', 'Next function end' },
      { '][', move.goto_next_end, '@class.outer', 'Next class end' },
      { '[m', move.goto_previous_start, '@function.outer', 'Previous function start' },
      { '[[', move.goto_previous_start, '@class.outer', 'Previous function start' },
      { '[M', move.goto_previous_end, '@function.outer', 'Previous function end' },
      { '[]', move.goto_previous_end, '@class.outer', 'Previous class end' },
    }
    -- Fix description for `[[`
    move_maps[6][4] = 'Previous class start'
    for _, spec in ipairs(move_maps) do
      vim.keymap.set({ 'n', 'x', 'o' }, spec[1], function()
        spec[2](spec[3], 'textobjects')
      end, { buf = buf, desc = spec[4] })
    end
  end
end

local available_parsers = require('nvim-treesitter').get_available()
vim.api.nvim_create_autocmd('FileType', {
  callback = function(args)
    local buf, filetype = args.buf, args.match

    local language = vim.treesitter.language.get_lang(filetype)
    if not language then
      return
    end

    local installed_parsers = require('nvim-treesitter').get_installed 'parsers'

    if vim.tbl_contains(installed_parsers, language) then
      treesitter_try_attach(buf, language)
    elseif vim.tbl_contains(available_parsers, language) then
      -- Auto-install parser if available and attach once installed
      require('nvim-treesitter').install(language):await(function()
        treesitter_try_attach(buf, language)
      end)
    else
      -- Try attaching in case the parser exists outside nvim-treesitter
      treesitter_try_attach(buf, language)
    end
  end,
})

-- vim: ts=2 sts=2 sw=2 et
