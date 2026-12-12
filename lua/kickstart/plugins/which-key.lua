local function gh(repo)
  return 'https://github.com/' .. repo
end

-- Useful plugin to show you pending keybinds.
vim.pack.add { gh 'folke/which-key.nvim' }
require('which-key').setup {
  -- Delay between pressing a key and opening which-key (milliseconds)
  -- This setting is independent of vim.o.timeoutlen
  delay = 0,
  icons = { mappings = vim.g.have_nerd_font },
  -- Document existing key chains
  spec = {
    { '<leader>s', group = '[S]earch', mode = { 'n', 'v' } },
    { '<leader>t', group = '[T]oggle/Test' },
    { '<leader>r', group = '[R]un/Task' },
    { '<leader>c', group = '[C]ode / Crates' },
    { '<leader>d', group = '[D]ebug' },
    { '<leader>g', group = '[G]it' },
    { '<leader>h', group = 'Git [H]unk', mode = { 'n', 'v' } },
    { '<leader>x', group = '[X] Diagnostics/Lists' },
    { '<leader>z', group = '[Z] Fold' },
    { '<leader>n', group = '[N] .NET' },
    { '<leader>v', group = '[V]env' },
    { '<leader>p', group = '[P]ersistence / Session' },
    { 'gr', group = 'LSP Actions', mode = { 'n' } },
  },
}

-- vim: ts=2 sts=2 sw=2 et
