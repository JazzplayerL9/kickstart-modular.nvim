-- Cross-platform live buffer auto-reload for external edits (e.g. AI agents alongside Neovim).

local is_win = vim.fn.has 'win32' == 1

---@class WatchDirEntry
---@field handle uv.uv_fs_event_t
---@field bufs table<integer, string>
---@field timers table<integer, uv.uv_timer_t>

---@type table<string, WatchDirEntry>
local watchers = {}
---@type table<integer, string>
local buf_to_dir = {}

---@param name string
---@return string
local function norm_key(name)
  return is_win and name:lower() or name
end

---@return boolean
local function can_checktime()
  return vim.fn.mode() ~= 'c' and vim.fn.getcmdwintype() == ''
end

---@param timer? uv.uv_timer_t
local function close_timer(timer)
  if timer and not timer:is_closing() then
    timer:stop()
    timer:close()
  end
end

---@param bufnr integer
local function schedule_checktime(bufnr)
  local dir = buf_to_dir[bufnr]
  local entry = dir and watchers[dir]
  if not entry then
    return
  end

  close_timer(entry.timers[bufnr])

  local timer = vim.uv.new_timer()
  if not timer then
    return
  end
  entry.timers[bufnr] = timer

  timer:start(
    100,
    0,
    vim.schedule_wrap(function()
      close_timer(timer)
      if entry.timers[bufnr] == timer then
        entry.timers[bufnr] = nil
      end
      if not vim.api.nvim_buf_is_valid(bufnr) then
        return
      end
      if vim.bo[bufnr].buftype ~= '' or vim.bo[bufnr].modified or not can_checktime() then
        return
      end
      pcall(vim.cmd, 'silent! checktime ' .. bufnr)
    end)
  )
end

---@param bufnr integer
local function detach(bufnr)
  local dir = buf_to_dir[bufnr]
  if not dir then
    return
  end
  buf_to_dir[bufnr] = nil

  local entry = watchers[dir]
  if not entry then
    return
  end

  entry.bufs[bufnr] = nil
  close_timer(entry.timers[bufnr])
  entry.timers[bufnr] = nil

  if next(entry.bufs) == nil then
    if entry.handle and not entry.handle:is_closing() then
      entry.handle:stop()
      entry.handle:close()
    end
    watchers[dir] = nil
  end
end

---@param bufnr integer
local function attach(bufnr)
  if not vim.api.nvim_buf_is_valid(bufnr) or vim.bo[bufnr].buftype ~= '' then
    detach(bufnr)
    return
  end

  local path = vim.api.nvim_buf_get_name(bufnr)
  if path == '' or path:match '^%a%a+://' then
    detach(bufnr)
    return
  end

  path = vim.fs.normalize(path)
  local dir = vim.fs.dirname(path)
  local base = vim.fs.basename(path)
  if not dir or dir == '' or not base or base == '' or vim.fn.isdirectory(dir) ~= 1 then
    detach(bufnr)
    return
  end

  if buf_to_dir[bufnr] and buf_to_dir[bufnr] ~= dir then
    detach(bufnr)
  end

  local entry = watchers[dir]
  if not entry then
    local handle = vim.uv.new_fs_event()
    if not handle then
      return
    end
    entry = {
      handle = handle,
      bufs = {},
      timers = {},
    }
    local ok = handle:start(dir, {}, function(err, filename)
      if err then
        return
      end
      local target_key = filename and norm_key(vim.fs.basename(filename)) or nil
      for b, expected_key in pairs(entry.bufs) do
        if not target_key or target_key == expected_key then
          schedule_checktime(b)
        end
      end
    end)
    if not ok then
      if not handle:is_closing() then
        handle:close()
      end
      return
    end
    watchers[dir] = entry
  end

  entry.bufs[bufnr] = norm_key(base)
  buf_to_dir[bufnr] = dir
end

local group = vim.api.nvim_create_augroup('custom-autoreload', { clear = true })

-- Event-based fallback checks (plus CursorHold/FocusGained/terminal transitions)
vim.api.nvim_create_autocmd({ 'FocusGained', 'TermClose', 'TermLeave', 'BufEnter', 'CursorHold', 'CursorHoldI' }, {
  group = group,
  callback = function()
    if can_checktime() then
      pcall(vim.cmd, 'silent! checktime')
    end
  end,
})

-- Notify briefly when an open buffer is reloaded from disk
vim.api.nvim_create_autocmd('FileChangedShellPost', {
  group = group,
  callback = function(args)
    local name = vim.fn.fnamemodify(args.file, ':t')
    if name ~= '' then
      vim.notify('Reloaded ' .. name, vim.log.levels.INFO)
    end
  end,
})

-- Attach/detach per-buffer directory watchers
vim.api.nvim_create_autocmd({ 'BufReadPost', 'BufNewFile', 'BufFilePost' }, {
  group = group,
  callback = function(args)
    attach(args.buf)
  end,
})

vim.api.nvim_create_autocmd({ 'BufDelete', 'BufWipeout' }, {
  group = group,
  callback = function(args)
    detach(args.buf)
  end,
})

vim.api.nvim_create_autocmd('VimLeavePre', {
  group = group,
  callback = function()
    for bufnr in pairs(buf_to_dir) do
      detach(bufnr)
    end
  end,
})

-- Attach to any normal file buffers already loaded when this module runs
for _, bufnr in ipairs(vim.api.nvim_list_bufs()) do
  if vim.api.nvim_buf_is_loaded(bufnr) then
    attach(bufnr)
  end
end

-- vim: ts=2 sts=2 sw=2 et
