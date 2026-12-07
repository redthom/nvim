-- Language adapters are registered elsewhere:
--   Java: nvim-jdtls (lua/plugins/jdtls.lua, after/ftplugin/java.lua)
--   C:    gdb's native DAP interpreter (config below, needs gdb >= 14)
--   STM32: same, with arm-none-eabi-gdb + OpenOCD (lua/stm32/init.lua)
return {
  'mfussenegger/nvim-dap',
  dependencies = {
    { 'rcarriga/nvim-dap-ui', dependencies = { 'nvim-neotest/nvim-nio' } },
    'theHamsta/nvim-dap-virtual-text',
  },
  -- Lazy-load: the plugin is only loaded the first time one of these keys is pressed
  keys = {
    { '<leader>db', function() require('dap').toggle_breakpoint() end, desc = 'DAP toggle breakpoint' },
    { '<leader>dc', function() require('dap').continue() end,          desc = 'DAP continue / start' },
    { '<leader>do', function() require('dap').step_over() end,         desc = 'DAP step over' },
    { '<leader>di', function() require('dap').step_into() end,         desc = 'DAP step into' },
    { '<leader>dO', function() require('dap').step_out() end,          desc = 'DAP step out' },
    { '<leader>dr', function() require('dap').repl.open() end,         desc = 'DAP open REPL' },
    { '<leader>dt', function() require('dap').terminate() end,         desc = 'DAP terminate' },
    { '<leader>du', function() require('dapui').toggle() end,          desc = 'DAP toggle UI' },
    { '<leader>de', function() require('dapui').eval() end, mode = { 'n', 'v' }, desc = 'DAP eval expression' },
  },
  config = function()
    local dap = require('dap')
    local dapui = require('dapui')

    dapui.setup()
    require('nvim-dap-virtual-text').setup({})

    -- Open the UI automatically when a session starts, close it when it ends
    dap.listeners.after.event_initialized['dapui_config'] = function() dapui.open() end
    dap.listeners.before.event_terminated['dapui_config'] = function() dapui.close() end
    dap.listeners.before.event_exited['dapui_config'] = function() dapui.close() end

    dap.adapters.gdb = {
      type = 'executable',
      command = 'gdb',
      args = { '--interpreter=dap', '--eval-command', 'set print pretty on' },
    }

    -- STM32: same native DAP mode, but with the ARM gdb (see lua/stm32/init.lua)
    dap.adapters.arm_gdb = function(callback)
      callback({
        type = 'executable',
        command = require('stm32').gdb(),
        args = { '--interpreter=dap', '--eval-command', 'set print pretty on' },
      })
    end

    local function pick_program()
      return vim.fn.input('Path to executable: ', vim.fn.getcwd() .. '/', 'file')
    end

    dap.configurations.c = {
      {
        name = 'Launch',
        type = 'gdb',
        request = 'launch',
        program = pick_program,
        args = function()
          return vim.split(vim.fn.input('Arguments: '), ' ', { trimempty = true })
        end,
        cwd = '${workspaceFolder}',
        stopAtBeginningOfMainSubprogram = false,
      },
      {
        name = 'Attach to process',
        type = 'gdb',
        request = 'attach',
        program = pick_program,
        pid = function()
          return require('dap.utils').pick_process({ filter = vim.fn.input('Process name filter: ') })
        end,
        cwd = '${workspaceFolder}',
      },
      {
        name = 'Attach to gdbserver :1234',
        type = 'gdb',
        request = 'attach',
        target = 'localhost:1234',
        program = pick_program,
        cwd = '${workspaceFolder}',
      },
      {
        -- Start OpenOCD first (<leader>ef flashes + serves, <leader>es only serves)
        name = 'STM32: attach to OpenOCD :3333',
        type = 'arm_gdb',
        request = 'attach',
        target = 'localhost:3333',
        program = function() return require('stm32').pick_elf() end,
        cwd = '${workspaceFolder}',
      },
    }
  end,
}
