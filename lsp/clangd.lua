-- Merged on top of nvim-lspconfig's clangd defaults.
-- --query-driver lets clangd ask arm-none-eabi-gcc for its built-in include
-- paths and target (newlib headers, __ARM_ARCH, ...). Without it every STM32
-- project shows errors like "'stdint.h' file not found".
---@type vim.lsp.Config
return {
  cmd = {
    'clangd',
    '--query-driver=/usr/bin/arm-none-eabi-*,**/arm-none-eabi-*',
  },
}
