local function gh(repo)
  return 'https://github.com/' .. repo
end

-- [[ LSP Configuration ]]
vim.pack.add {
  gh 'folke/lazydev.nvim',
  gh 'neovim/nvim-lspconfig',
  gh 'mason-org/mason.nvim',
  gh 'mason-org/mason-lspconfig.nvim',
  gh 'WhoIsSethDaniel/mason-tool-installer.nvim',
}

-- `lazydev` configures Lua LSP for your Neovim config, runtime and plugins
require('lazydev').setup {
  library = {
    -- Load luvit types when the `vim.uv` word is found
    { path = '${3rd}/luv/library', words = { 'vim%.uv' } },
  },
}

-- Buffer-local LSP keymaps on attach (Telescope picker overrides live in telescope.lua)
vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('kickstart-lsp-attach', { clear = true }),
  callback = function(event)
    local map = function(keys, func, desc, mode)
      mode = mode or 'n'
      vim.keymap.set(mode, keys, func, { buf = event.buf, desc = 'LSP: ' .. desc })
    end

    -- Built-in in Neovim 0.11+: grn (rename), gra (code action), gO (document symbols), K (hover)
    map('grD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')

    -- Signature Help (Neovim 0.11+ also has <C-S> in insert mode by default)
    map('gS', vim.lsp.buf.signature_help, '[S]ignature Help')

    local client = vim.lsp.get_client_by_id(event.data.client_id)
    if client and client:supports_method('textDocument/inlayHint', event.buf) then
      map('<leader>th', function()
        vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = event.buf })
      end, '[T]oggle Inlay [H]ints')
    end

    if client and client:supports_method('textDocument/codeLens', event.buf) then
      map('<leader>tl', function()
        vim.lsp.codelens.enable(not vim.lsp.codelens.is_enabled { bufnr = event.buf }, { bufnr = event.buf })
      end, '[T]oggle Code [L]ens')
    end

    if client and client.name == 'clangd' then
      map('<leader>ch', '<cmd>LspClangdSwitchSourceHeader<cr>', 'Switch [C] [H]eader/Source')
    end
  end,
})

-- Forward LSP progress notifications to Neovim's native progress UI (handled by ui2)
vim.api.nvim_create_autocmd('LspProgress', {
  group = vim.api.nvim_create_augroup('kickstart-lsp-progress', { clear = true }),
  callback = function(ev)
    local value = ev.data.params.value
    if not value then
      return
    end
    vim.api.nvim_echo({ { value.message or 'done' } }, false, {
      id = 'lsp.' .. tostring(ev.data.client_id) .. '.' .. tostring(ev.data.params.token),
      kind = 'progress',
      source = 'vim.lsp',
      title = value.title,
      status = value.kind ~= 'end' and 'running' or 'success',
      percent = value.percentage,
    })
  end,
})

-- Configure Mason with custom registries (including Crashdummyy for roslyn)
require('mason').setup {
  registries = {
    'github:mason-org/mason-registry',
    'github:Crashdummyy/mason-registry',
  },
}

-- Work around asm-lsp v0.10.1's locked openssl-sys dependency failing against OpenSSL 4+
-- by pointing pkg-config at openssl-3 while Mason builds asm-lsp.
local openssl3_pkgconfig = '/usr/lib/openssl-3/pkgconfig'
if vim.fn.isdirectory(openssl3_pkgconfig) == 1 then
  require('mason-registry'):on('package:install:handle', function(handle)
    if handle.package.name ~= 'asm-lsp' then
      return
    end
    local prev = vim.uv.os_getenv 'PKG_CONFIG_PATH'
    local next_path = prev and prev ~= '' and (openssl3_pkgconfig .. ':' .. prev) or openssl3_pkgconfig
    vim.uv.os_setenv('PKG_CONFIG_PATH', next_path)
    handle:once('closed', function()
      if prev then
        vim.uv.os_setenv('PKG_CONFIG_PATH', prev)
      else
        vim.uv.os_unsetenv 'PKG_CONFIG_PATH'
      end
    end)
  end)
end

-- Translates between nvim-lspconfig server names and mason.nvim package names.
-- Keep automatic_enable = false so servers are only enabled after vim.lsp.config below.
require('mason-lspconfig').setup {
  automatic_enable = false,
}

-- Ensure required LSPs, formatters, linters, and debuggers are installed.
require('mason-tool-installer').setup {
  ensure_installed = {
    'bashls',
    'clangd',
    'codelldb',
    'delve',
    'neocmake',
    'gopls',
    'lua_ls',
    'netcoredbg',
    'basedpyright',
    'ruff',
    'debugpy',
    'stylua',
    'taplo',
    'markdownlint',
    'vale',
    'asm-lsp',
    'prettier',
    'csharpier',
    'roslyn',
    'html-lsp',
    'clang-format',
  },
}

-- Configure each language server individually using vim.lsp.config.
-- Note: blink.cmp extends global LSP capabilities internally; no manual override needed.

-- Configure basedpyright.
vim.lsp.config('basedpyright', {
  settings = {
    basedpyright = {
      analysis = {
        autoSearchPaths = true,
        useLibraryCodeForTypes = true,
        diagnosticMode = 'openFilesOnly',
        typeCheckingMode = 'standard',
        diagnosticSeverityOverrides = {
          reportUnusedImport = 'none',
          reportUnusedVariable = 'none',
        },
        inlayHints = {
          callArgumentNames = 'all',
          functionReturnTypes = true,
          variableTypes = true,
        },
      },
    },
  },
})

-- Configure ruff.
vim.lsp.config('ruff', {
  on_attach = function(client, _)
    -- Disable hover in favor of basedpyright
    client.server_capabilities.hoverProvider = false
  end,
})

-- Configure rust_analyzer.
vim.lsp.config('rust_analyzer', {
  settings = {
    ['rust-analyzer'] = {
      files = {
        -- Neovim disables workspace/didChangeWatchedFiles on Linux by default; use server watcher there.
        watcher = vim.fn.has 'win32' == 1 and 'client' or 'server',
        excludeDirs = { '.git', '.cargo', '.direnv', 'target', 'node_modules' },
      },
      lru = {
        capacity = 1024, -- Increase cache size for larger projects
      },
      check = {
        command = 'clippy',
        allTargets = false,
      },
      cargo = {
        allFeatures = true,
        allTargets = false,
        loadOutDirsFromCheck = true,
        targetDir = true,
        buildScripts = {
          enable = true,
        },
      },
      procMacro = {
        enable = true,
        ignored = {
          ['async-trait'] = { 'async_trait' },
          ['async-recursion'] = { 'async_recursion' },
        },
      },
      hover = {
        actions = {
          enable = true,
        },
      },
      inlayHints = {
        bindingModeHints = {
          enable = true,
        },
        chainingHints = {
          enable = true,
        },
        closingBraceHints = {
          enable = true,
          minLines = 25,
        },
        closureReturnTypeHints = {
          enable = 'always',
        },
        lifetimeElisionHints = {
          enable = 'skip_trivial',
        },
        parameterHints = {
          enable = true,
        },
        reborrowHints = {
          enable = 'always',
        },
        typeHints = {
          enable = true,
        },
      },
      diagnostics = {
        enable = true,
        experimental = {
          enable = true,
        },
      },
    },
  },
})

-- Configure lua_ls.
vim.lsp.config('lua_ls', {
  settings = {
    Lua = {
      completion = {
        callSnippet = 'Replace',
      },
      diagnostics = {
        globals = { 'vim' },
      },
    },
  },
})

-- Configure asm_lsp to include nasm filetype.
vim.lsp.config('asm_lsp', {
  filetypes = { 'asm', 'nasm' },
})

-- Ensure a global asm-lsp GAS (Intel syntax) config exists on fresh Linux/Windows setups.
do
  local is_win = vim.fn.has 'win32' == 1
  local config_root = is_win and vim.uv.os_getenv 'APPDATA'
    or (vim.uv.os_getenv 'XDG_CONFIG_HOME' or vim.fs.joinpath(vim.uv.os_homedir() or '', '.config'))
  if config_root and config_root ~= '' then
    local asm_lsp_dir = vim.fs.joinpath(config_root, 'asm-lsp')
    local asm_lsp_cfg = vim.fs.joinpath(asm_lsp_dir, '.asm-lsp.toml')
    if vim.fn.filereadable(asm_lsp_cfg) == 0 then
      local compiler = vim.fn.executable 'gcc' == 1 and 'gcc'
        or (vim.fn.executable 'clang' == 1 and 'clang' or 'gcc')
      local flags = compiler == 'gcc' and '["-Wa,-msyntax=intel,-mnaked-reg"]'
        or '["-mllvm", "--x86-asm-syntax=intel"]'
      vim.fn.mkdir(asm_lsp_dir, 'p')
      vim.fn.writefile({
        '[default_config]',
        'version = "0.10.1"',
        'assembler = "gas"',
        'instruction_set = "x86-64"',
        '',
        '[default_config.opts]',
        ('compiler = "%s"'):format(compiler),
        ('compile_flags_txt = %s'):format(flags),
        'diagnostics = true',
        'default_diagnostics = true',
      }, asm_lsp_cfg)
    end
  end
end

-- Configure Roslyn (started by roslyn.nvim, which reads vim.lsp.config['roslyn'])
vim.lsp.config('roslyn', {
  settings = {
    ['csharp|inlay_hints'] = {
      csharp_enable_inlay_hints_for_implicit_object_creation = true,
      csharp_enable_inlay_hints_for_implicit_variable_types = true,
      csharp_enable_inlay_hints_for_lambda_parameter_types = true,
      csharp_enable_inlay_hints_for_types = true,
      dotnet_enable_inlay_hints_for_indexer_parameters = true,
      dotnet_enable_inlay_hints_for_literal_parameters = true,
      dotnet_enable_inlay_hints_for_object_creation_parameters = true,
      dotnet_enable_inlay_hints_for_other_parameters = true,
      dotnet_enable_inlay_hints_for_parameters = true,
      dotnet_suppress_inlay_hints_for_parameters_that_differ_only_by_suffix = true,
      dotnet_suppress_inlay_hints_for_parameters_that_match_argument_name = true,
      dotnet_suppress_inlay_hints_for_parameters_that_match_method_intent = true,
    },
    ['csharp|code_lens'] = {
      dotnet_enable_references_code_lens = true,
      dotnet_enable_tests_code_lens = true,
    },
    ['csharp|background_analysis'] = {
      dotnet_analyzer_diagnostics_scope = 'openFiles',
      dotnet_compiler_diagnostics_scope = 'openFiles',
    },
  },
})

-- Configure clangd.
vim.lsp.config('clangd', {
  cmd = {
    'clangd',
    '--background-index',
    '--clang-tidy',
    '--header-insertion=iwyu',
    '--completion-style=detailed',
    '--function-arg-placeholders=1',
  },
})

-- Enable the servers.
local servers = {
  'bashls',
  'clangd',
  'neocmake',
  'gopls',
  'lua_ls',
  'basedpyright',
  'ruff',
  'rust_analyzer',
  'taplo',
  'asm_lsp',
  'html',
}

vim.lsp.enable(servers)

-- vim: ts=2 sts=2 sw=2 et
