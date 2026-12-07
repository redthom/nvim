-- STM32 helpers: find the project, pick the .elf, run OpenOCD.
-- Started from after/ftplugin/c.lua (same pattern as lua/java/init.lua).
-- Debugging itself is in lua/plugins/dap.lua ("STM32: attach to OpenOCD :3333").
local M = {}

-- Board config used when the project has no openocd.cfg of its own.
-- Override in init.lua with: vim.g.stm32_openocd_cfg = 'board/st_nucleo_l4.cfg'
local function default_cfg()
  return vim.g.stm32_openocd_cfg or 'board/st_nucleo_f4.cfg'
end

-- A folder counts as an STM32 project if it has a CubeMX .ioc file or an openocd.cfg.
local function is_marker(name)
  return name:match('%.ioc$') ~= nil or name == 'openocd.cfg'
end

function M.root(buf)
  return vim.fs.root(buf or 0, is_marker)
end

-- arm-none-eabi-gdb if it's installed, otherwise the system gdb
-- (Fedora's gdb already debugs ARM bare-metal targets). Needs gdb >= 14 for DAP.
function M.gdb()
  if vim.g.stm32_gdb then return vim.g.stm32_gdb end
  if vim.fn.executable('arm-none-eabi-gdb') == 1 then return 'arm-none-eabi-gdb' end
  return 'gdb'
end

-- Find the firmware .elf under build/ (CubeMX CMake projects put it in build/Debug/).
-- One match: use it. Several: ask once, then remember it for this session.
local chosen_elf = {}

function M.pick_elf(root)
  root = root or M.root() or vim.fn.getcwd()
  if chosen_elf[root] and vim.uv.fs_stat(chosen_elf[root]) then
    return chosen_elf[root]
  end

  local elfs = {}
  if vim.uv.fs_stat(root .. '/build') then
    elfs = vim.fs.find(function(name) return name:match('%.elf$') ~= nil end, {
      path = root .. '/build',
      type = 'file',
      limit = math.huge,
    })
  end

  local elf
  if #elfs == 1 then
    elf = elfs[1]
  elseif #elfs > 1 then
    local lines = { 'Pick the firmware .elf:' }
    for i, p in ipairs(elfs) do
      lines[#lines + 1] = ('%d. %s'):format(i, vim.fs.relpath(root, p) or p)
    end
    elf = elfs[vim.fn.inputlist(lines)] -- nil on cancel
  else
    elf = vim.fn.input('Path to .elf: ', root .. '/', 'file')
    if elf == '' then elf = nil end
  end

  chosen_elf[root] = elf
  return elf
end

-- OpenOCD --------------------------------------------------------------

local server = { job = nil, buf = nil }

local function openocd_cmd(root, elf)
  local cmd = { 'openocd' }
  if vim.uv.fs_stat(root .. '/openocd.cfg') then
    vim.list_extend(cmd, { '-f', 'openocd.cfg' })
  else
    vim.list_extend(cmd, { '-f', default_cfg() })
  end
  if elf then
    -- Flash, verify, reset, then keep running as the gdb server (no "exit").
    vim.list_extend(cmd, { '-c', ('program {%s} verify reset'):format(elf) })
  end
  return cmd
end

function M.stop()
  if server.job then
    vim.fn.jobstop(server.job)
    vim.fn.jobwait({ server.job }, 2000) -- let it release the ST-LINK
    server.job = nil
  end
  if server.buf and vim.api.nvim_buf_is_valid(server.buf) then
    vim.api.nvim_buf_delete(server.buf, { force = true })
  end
  server.buf = nil
end

-- Start OpenOCD in a small terminal split at the bottom.
-- flash = true programs the .elf first, then keeps serving gdb on :3333.
function M.start(flash)
  if vim.fn.executable('openocd') == 0 then
    vim.notify('openocd not found on PATH (see docs/stm32.md)', vim.log.levels.ERROR)
    return
  end
  local root = M.root() or vim.fn.getcwd()
  local elf
  if flash then
    elf = M.pick_elf(root)
    if not elf then return end
  end

  M.stop() -- only one OpenOCD can hold the probe

  local win = vim.api.nvim_get_current_win()
  vim.cmd('botright 8new')
  server.buf = vim.api.nvim_get_current_buf()
  server.job = vim.fn.jobstart(openocd_cmd(root, elf), {
    cwd = root,
    term = true,
    on_exit = function(id, code)
      if server.job == id then server.job = nil end
      if code ~= 0 then
        vim.schedule(function()
          vim.notify('OpenOCD exited with code ' .. code .. ' (see its window)', vim.log.levels.WARN)
        end)
      end
    end,
  })
  vim.bo[server.buf].buflisted = false
  vim.api.nvim_set_current_win(win)
end

-- Buffer setup ---------------------------------------------------------

local commands_made = false

local function make_commands()
  if commands_made then return end
  commands_made = true
  vim.api.nvim_create_user_command('OpenOCD', function() M.start(false) end,
    { desc = 'Start OpenOCD gdb server (:3333)' })
  vim.api.nvim_create_user_command('OpenOCDFlash', function() M.start(true) end,
    { desc = 'Flash the .elf with OpenOCD, then keep it running as the gdb server' })
  vim.api.nvim_create_user_command('OpenOCDStop', M.stop, { desc = 'Stop OpenOCD' })
  vim.api.nvim_create_autocmd('VimLeavePre', {
    group = vim.api.nvim_create_augroup('stm32_openocd', { clear = true }),
    callback = M.stop,
  })
end

-- Called for every C buffer. Does nothing outside STM32 projects.
function M.attach(buf)
  buf = buf or vim.api.nvim_get_current_buf()
  if not M.root(buf) then return end

  make_commands()
  local function map(lhs, rhs, desc)
    vim.keymap.set('n', lhs, rhs, { buffer = buf, desc = desc })
  end
  map('<leader>ef', function() M.start(true) end, 'STM32 flash + start OpenOCD')
  map('<leader>es', function() M.start(false) end, 'STM32 start OpenOCD (no flash)')
  map('<leader>eq', M.stop, 'STM32 stop OpenOCD')
end

return M
