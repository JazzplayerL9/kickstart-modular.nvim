-- Load plugin modules in order.

-- Colorscheme first so highlights are available to all plugins
require 'custom.plugins.catppuccin'

-- Core kickstart plugins (mini loads first so mini.icons mocks nvim-web-devicons)
require 'kickstart.plugins.mini'
require 'kickstart.plugins.guess-indent'
require 'kickstart.plugins.gitsigns'
require 'kickstart.plugins.which-key'
require 'kickstart.plugins.todo-comments'
require 'kickstart.plugins.telescope'
require 'kickstart.plugins.lspconfig'
require 'kickstart.plugins.conform'
require 'kickstart.plugins.blink-cmp'
require 'kickstart.plugins.treesitter'

-- Additional kickstart plugins
require 'kickstart.plugins.debug'
require 'kickstart.plugins.indent_line'
require 'kickstart.plugins.lint'
require 'kickstart.plugins.autopairs'
require 'kickstart.plugins.neo-tree'

-- Custom plugins (`lua/custom/plugins/init.lua` and all sibling `*.lua` files)
require 'custom.plugins'

-- vim: ts=2 sts=2 sw=2 et
