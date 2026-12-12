local function gh(repo)
  return 'https://github.com/' .. repo
end

-- [[ Autocomplete Engine ]]
vim.pack.add {
  { src = gh 'saghen/blink.cmp', version = vim.version.range '1.*' },
  gh 'rafamadriz/friendly-snippets',
}

---@module 'blink.cmp'
---@type blink.cmp.Config
require('blink.cmp').setup {
  keymap = {
    -- 'default' (recommended) for mappings similar to built-in completions
    --   <c-y> to accept ([y]es) the completion.
    --   <tab>/<s-tab>: move to right/left of snippet expansion
    --   <c-space>: Open menu or open docs if already open
    --   <c-n>/<c-p> or <up>/<down>: Select next/previous item
    --   <c-e>: Hide menu
    --   <c-k>: Toggle signature help
    preset = 'default',
  },

  appearance = {
    nerd_font_variant = 'mono',
  },

  completion = {
    documentation = { auto_show = true, auto_show_delay_ms = 500 },
  },

  sources = {
    default = { 'lsp', 'path', 'snippets', 'lazydev' },
    providers = {
      lazydev = { name = 'LazyDev', module = 'lazydev.integrations.blink', score_offset = 100 },
    },
  },

  -- Use Neovim's native snippet engine
  snippets = { preset = 'default' },

  -- Use the Rust fuzzy matcher (downloads prebuilt binary automatically)
  fuzzy = { implementation = 'prefer_rust_with_warning' },

  -- Show signature help window while typing arguments for a function
  signature = { enabled = true },
}

-- vim: ts=2 sts=2 sw=2 et
