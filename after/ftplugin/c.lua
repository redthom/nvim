-- formatting --
local set = vim.opt_local

set.shiftwidth = 4
set.number = true
set.relativenumber = true

-- STM32: OpenOCD keymaps/commands, only inside a CubeMX/OpenOCD project --
require('stm32').attach()
