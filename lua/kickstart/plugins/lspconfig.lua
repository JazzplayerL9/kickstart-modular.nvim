-- LSP Plugins
return {
  {
    -- `lazydev` configures Lua LSP for your Neovim config, runtime and plugins
    -- used for completion, annotations and signatures of Neovim apis
    'folke/lazydev.nvim',
    ft = 'lua',
    opts = {
      library = {
        -- Load luvit types when the `vim.uv` word is found
        { path = '${3rd}/luv/library', words = { 'vim%.uv' } },
      },
    },
  },
  {
    -- Main LSP Configuration
    'neovim/nvim-lspconfig',
    dependencies = {
      -- Automatically install LSPs and related tools to stdpath for Neovim
      {
        'mason-org/mason.nvim',
        opts = {
          registries = {
            'github:mason-org/mason-registry',
            'github:Crashdummyy/mason-registry',
          },
        },
      },
      'mason-org/mason-lspconfig.nvim',

      -- `mason-tool-installer` ensures the tools we need are installed.
      'WhoIsSethDaniel/mason-tool-installer.nvim',

      -- Allows extra capabilities provided by blink.cmp
      'saghen/blink.cmp',
    },
    config = function()
      -- This function gets run when an LSP attaches to a particular buffer.
      -- It's used to set up keymaps and other buffer-local settings.
      vim.api.nvim_create_autocmd('LspAttach', {
        group = vim.api.nvim_create_augroup('kickstart-lsp-attach', { clear = true }),
        callback = function(event)
          local map = function(keys, func, desc, mode)
            mode = mode or 'n'
            vim.keymap.set(mode, keys, func, { buf = event.buf, desc = 'LSP: ' .. desc })
          end

          -- The following are now mapped by default in Neovim 0.11+:
          -- grn: rename
          -- gra: code action
          -- grr: references
          -- gri: implementation
          -- gO: document symbols
          -- K: hover

          -- We can still override them with Telescope if we prefer that UI:
          map('grr', require('telescope.builtin').lsp_references, '[G]oto [R]eferences')
          map('gri', require('telescope.builtin').lsp_implementations, '[G]oto [I]mplementation')

          map('grd', require('telescope.builtin').lsp_definitions, '[G]oto [D]efinition')

          map('grD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')
          map('gW', require('telescope.builtin').lsp_dynamic_workspace_symbols, 'Workspace Symbols')
          map('grt', require('telescope.builtin').lsp_type_definitions, '[G]oto [T]ype Definition')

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

      -- Diagnostic Config
      vim.diagnostic.config {
        severity_sort = true,
        float = { border = 'rounded', source = 'if_many' },
        underline = { severity = vim.diagnostic.severity.ERROR },
        signs = vim.g.have_nerd_font and {
          text = {
            [vim.diagnostic.severity.ERROR] = '󰅚 ',
            [vim.diagnostic.severity.WARN] = '󰀪 ',
            [vim.diagnostic.severity.INFO] = '󰋽 ',
            [vim.diagnostic.severity.HINT] = '󰌶 ',
          },
        } or {},

        virtual_text = {
          -- This is the key setting. It tells Neovim to show virtual text
          -- for any diagnostic that is a WARNING or more severe (i.e., ERROR).
          severity = { min = vim.diagnostic.severity.WARN },
          source = true, -- Always show the source of the diagnostic
          spacing = 4, -- Add some space for readability
        },
      }

      -- Toggle diagnostics
      vim.keymap.set('n', '<leader>td', function()
        vim.diagnostic.enable(not vim.diagnostic.is_enabled())
      end, { desc = '[T]oggle [D]iagnostics' })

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

      -- Set up mason-tool-installer to ensure required LSPs and tools are installed.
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
        },
      }

      -- 💡 --- NEW LSP SETUP LOGIC --- 💡
      -- This section is updated for the new mason-lspconfig standard.

      -- 1. Set up mason-lspconfig (mason.nvim is configured via lazy opts above).
      require('mason-lspconfig').setup()

      -- 3. Configure blink.cmp capabilities globally for all servers.
      local capabilities = require('blink.cmp').get_lsp_capabilities()
      vim.lsp.config('*', { capabilities = capabilities })

      -- 4. Configure each language server individually using vim.lsp.config.
      --    This is the new, recommended way to add custom settings.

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

      -- Configure rust_analyzer with more comprehensive settings.
      vim.lsp.config('rust_analyzer', {
        settings = {
          ['rust-analyzer'] = {
            files = {
              watcher = 'client', -- Use Neovim's file watcher (more efficient)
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
        filetypes = { 'asm', 'nasm', 's', 'S' },
      })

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

      -- 4. Enable the servers.
      --    This is REQUIRED in Neovim 0.11+ to actually start the clients.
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
      }

      vim.lsp.enable(servers)

      -- You can add configurations for other servers here, for example:
      -- vim.lsp.config('pyright', { ...pyright settings... })
      -- vim.lsp.config('gopls', { ...gopls settings... })
    end,
  },
}
-- vim: ts=2 sts=2 sw=2 et
