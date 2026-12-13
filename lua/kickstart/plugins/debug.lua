local function gh(repo)
  return 'https://github.com/' .. repo
end

-- debug.lua
vim.pack.add {
  gh 'mfussenegger/nvim-dap',
  gh 'rcarriga/nvim-dap-ui',
  gh 'nvim-neotest/nvim-nio',
  gh 'mason-org/mason.nvim',
  gh 'jay-babu/mason-nvim-dap.nvim',
  gh 'leoluz/nvim-dap-go',
  gh 'mfussenegger/nvim-dap-python',
}

-- Debugging keymaps
vim.keymap.set('n', '<leader>dc', function()
  require('dap').continue()
end, { desc = 'Debug: [C]ontinue' })
vim.keymap.set('n', '<leader>di', function()
  require('dap').step_into()
end, { desc = 'Debug: Step [I]nto' })
vim.keymap.set('n', '<leader>dv', function()
  require('dap').step_over()
end, { desc = 'Debug: Step O[v]er' })
vim.keymap.set('n', '<leader>do', function()
  require('dap').step_out()
end, { desc = 'Debug: Step [O]ut' })
vim.keymap.set('n', '<leader>db', function()
  require('dap').toggle_breakpoint()
end, { desc = 'Debug: Toggle [B]reakpoint' })
vim.keymap.set('n', '<leader>du', function()
  require('dapui').toggle()
end, { desc = 'Debug: [U]I Toggle' })
vim.keymap.set('n', '<F5>', function()
  require('dap').continue()
end, { desc = 'Debug: Start/Continue' })
vim.keymap.set('n', '<F1>', function()
  require('dap').step_into()
end, { desc = 'Debug: Step Into' })
vim.keymap.set('n', '<F2>', function()
  require('dap').step_over()
end, { desc = 'Debug: Step Over' })
vim.keymap.set('n', '<F3>', function()
  require('dap').step_out()
end, { desc = 'Debug: Step Out' })

local dap = require 'dap'
local dapui = require 'dapui'

require('mason-nvim-dap').setup {
  automatic_installation = true,
  ensure_installed = { 'delve', 'codelldb', 'debugpy', 'coreclr' },
  handlers = {
    function(config)
      require('mason-nvim-dap').default_setup(config)
    end,
    codelldb = function(config)
      config.server_ready_timeout = 20 -- Increase timeout to 20 seconds
      require('mason-nvim-dap').default_setup(config)
    end,
  },
}

dapui.setup()
dap.listeners.after.event_initialized['dapui_config'] = function()
  dapui.open()
  vim.schedule(function()
    pcall(vim.cmd, 'Neotree close')
  end)
end
dap.listeners.before.event_terminated['dapui_config'] = function()
  dapui.close()
  vim.schedule(function()
    pcall(vim.cmd, 'Neotree reveal')
  end)
end
dap.listeners.before.event_exited['dapui_config'] = function()
  dapui.close()
  -- No reveal here to avoid double-triggering with terminated event
end

require('dap-go').setup {
  delve = { detached = vim.fn.has 'win32' == 0 },
}

local debugpy_bin = vim.fn.has 'win32' == 1 and '/venv/Scripts/python.exe' or '/venv/bin/python'
local debugpy_path = vim.fn.stdpath 'data' .. '/mason/packages/debugpy' .. debugpy_bin
if vim.fn.filereadable(debugpy_path) == 1 then
  require('dap-python').setup(debugpy_path)
end

-- Minimal adapter definition for embedded Rust debugging
if vim.fn.executable 'probe-rs' == 1 then
  dap.adapters['probe-rs-debug'] = {
    type = 'server',
    host = '127.0.0.1',
    port = '${port}',
    executable = {
      command = 'probe-rs',
      args = { 'dap-server', '--port', '${port}', '--single-session' },
    },
  }
  dap.adapters['probe-rs'] = dap.adapters['probe-rs-debug']
end

local function pick_executable(candidates)
  local seen, unique = {}, {}
  for _, path in ipairs(candidates) do
    if path and path ~= '' and not seen[path] then
      seen[path] = true
      table.insert(unique, path)
    end
  end

  if #unique == 1 then
    return unique[1]
  end

  if #unique > 1 then
    return coroutine.create(function(dap_run_co)
      vim.ui.select(unique, { prompt = 'Select executable to debug:' }, function(choice)
        coroutine.resume(dap_run_co, choice or dap.ABORT)
      end)
    end)
  end

  local sep = vim.fn.has 'win32' == 1 and '\\' or '/'
  return vim.fn.input('Path to executable: ', vim.fn.getcwd() .. sep, 'file')
end

local function find_executable()
  local is_win = vim.fn.has 'win32' == 1
  local sep = is_win and '\\' or '/'
  local ext = is_win and '.exe' or ''

  -- Try Assembly (GAS / NASM)
  if vim.bo.filetype == 'asm' or vim.bo.filetype == 'nasm' then
    local candidates = {}
    local current_bin = vim.fn.expand '%:p:r' .. ext
    if vim.fn.executable(current_bin) == 1 then
      table.insert(candidates, current_bin)
    end
    for _, pat in ipairs { '*.s', '*.S', '*.asm', '*.nasm' } do
      for _, asm in ipairs(vim.fn.glob(pat, false, true)) do
        local bin = vim.fs.joinpath(vim.fn.getcwd(), vim.fn.fnamemodify(asm, ':t:r') .. ext)
        if vim.fn.executable(bin) == 1 then
          table.insert(candidates, bin)
        end
      end
    end
    if #candidates > 0 then
      return pick_executable(candidates)
    end
  end

  -- Try Rust (Cargo)
  if vim.fs.root(0, 'Cargo.toml') or vim.fn.glob 'Cargo.toml' ~= '' then
    local target_dir = 'target'
    local bin_names = {}
    local ok, metadata = pcall(function()
      local res = vim.system({ 'cargo', 'metadata', '--format-version', '1', '--no-deps' }):wait()
      if res.code ~= 0 or not res.stdout then
        return nil
      end
      return vim.json.decode(res.stdout)
    end)

    if ok and metadata then
      if metadata.target_directory then
        target_dir = metadata.target_directory
      end
      for _, pkg in ipairs(metadata.packages or {}) do
        for _, target in ipairs(pkg.targets or {}) do
          if vim.tbl_contains(target.kind or {}, 'bin') and target.name then
            table.insert(bin_names, target.name)
          end
        end
      end
    end

    if #bin_names == 0 then
      bin_names = { vim.fn.fnamemodify(vim.fn.getcwd(), ':t') }
    end

    local candidates = {}
    for _, bin in ipairs(bin_names) do
      local direct = target_dir .. sep .. 'debug' .. sep .. bin .. ext
      if vim.fn.filereadable(direct) == 1 then
        table.insert(candidates, direct)
      end
      for _, cross in ipairs(vim.fn.glob(target_dir .. sep .. '*' .. sep .. 'debug' .. sep .. bin .. ext, false, true)) do
        if vim.fn.filereadable(cross) == 1 then
          table.insert(candidates, cross)
        end
      end
    end
    if #candidates > 0 then
      return pick_executable(candidates)
    end
  end

  -- Try .NET
  local csprojs = vim.fs.find(function(name, path)
    return name:match '%.csproj$' ~= nil and not path:match '[/\\]obj$' and not path:match '[/\\]bin$'
  end, { path = vim.fn.getcwd(), type = 'file', limit = math.huge })

  if #csprojs > 0 then
    local candidates = {}
    for _, csproj in ipairs(csprojs) do
      local proj_dir = vim.fs.dirname(csproj)
      local proj_name = vim.fn.fnamemodify(csproj, ':t:r')
      local bin_dir = proj_dir .. sep .. 'bin' .. sep .. 'Debug' .. sep
      for _, fw in ipairs(vim.fn.glob(bin_dir .. '*', false, true)) do
        if vim.fn.isdirectory(fw) == 1 then
          local executable = fw .. sep .. proj_name .. ext
          if not is_win and vim.fn.filereadable(executable) == 0 then
            executable = executable .. '.dll'
          end
          if vim.fn.filereadable(executable) == 1 then
            table.insert(candidates, executable)
          end
        end
      end
    end
    if #candidates > 0 then
      return pick_executable(candidates)
    end
  end

  -- Try C/C++ (CMake or single file)
  if vim.bo.filetype == 'c' or vim.bo.filetype == 'cpp' or vim.fn.glob 'CMakeLists.txt' ~= '' then
    local candidates = {}
    local function is_c_executable(name, full_path)
      if is_win then
        return name:lower():match '%.exe$' ~= nil
      end
      if vim.fn.executable(full_path) ~= 1 then
        return false
      end
      local non_exe_patterns = {
        '%.so$',
        '%.so%.',
        '%.a$',
        '%.o$',
        '%.cmake$',
        '%.sh$',
        '%.py$',
        '%.txt$',
        '%.json$',
        '%.ninja$',
      }
      for _, pat in ipairs(non_exe_patterns) do
        if name:match(pat) then
          return false
        end
      end
      return true
    end

    local build_dirs = {
      vim.fs.joinpath('build', 'Debug'),
      vim.fs.joinpath('build', 'debug'),
      'build',
      vim.fs.joinpath('build', 'bin', 'Debug'),
      vim.fs.joinpath('build', 'bin'),
    }
    for _, dir in ipairs(build_dirs) do
      if vim.fn.isdirectory(dir) == 1 then
        for name, ftype in vim.fs.dir(dir) do
          if ftype == 'file' or ftype == 'link' then
            local full = vim.fs.joinpath(vim.fn.getcwd(), dir, name)
            if is_c_executable(name, full) then
              table.insert(candidates, full)
            end
          end
        end
      end
    end

    if vim.bo.filetype == 'c' or vim.bo.filetype == 'cpp' then
      local current_bin = vim.fn.expand '%:p:r' .. ext
      if vim.fn.executable(current_bin) == 1 then
        table.insert(candidates, current_bin)
      end
    end

    if #candidates > 0 then
      return pick_executable(candidates)
    end
  end

  -- Default fallback to manual selection
  return pick_executable {}
end

dap.configurations.rust = {
  {
    name = 'Debug with codelldb',
    type = 'codelldb',
    request = 'launch',
    program = find_executable,
    cwd = '${workspaceFolder}',
    stopOnEntry = false,
    terminal = 'integrated',
    sourceLanguages = { 'rust' },
  },
}

if vim.fn.executable 'probe-rs' == 1 then
  table.insert(dap.configurations.rust, {
    name = 'Debug with probe-rs',
    type = 'probe-rs',
    request = 'launch',
    chip = function()
      return vim.fn.input 'Chip: '
    end,
    program = find_executable,
    cwd = '${workspaceFolder}',
    stopOnEntry = false,
  })
end

dap.configurations.cpp = {
  {
    name = 'Launch file',
    type = 'codelldb',
    request = 'launch',
    program = find_executable,
    cwd = '${workspaceFolder}',
    stopOnEntry = false,
  },
}
dap.configurations.c = dap.configurations.cpp

dap.configurations.cs = {
  {
    type = 'coreclr',
    name = 'launch - netcoredbg',
    request = 'launch',
    program = find_executable,
  },
}

dap.configurations.nasm = {
  {
    name = 'Launch file',
    type = 'codelldb',
    request = 'launch',
    program = find_executable,
    cwd = '${workspaceFolder}',
    stopOnEntry = true,
  },
}
dap.configurations.asm = dap.configurations.nasm

-- vim: ts=2 sts=2 sw=2 et
