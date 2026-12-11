# STM32 Firmware (OpenOCD + arm-none-eabi-gdb)

Builds on the C debugging setup (`c_debugging.md`): same **nvim-dap** client, same **gdb native DAP mode**, same `<leader>d…` keys. The only extra pieces are an ARM gdb and OpenOCD as the gdb server. No Mason, no cortex-debug, no Node.

| File | What it does |
|---|---|
| `lua/stm32/init.lua` | Finds the project root and the `.elf`, starts/stops OpenOCD, adds the `<leader>e…` keys |
| `after/ftplugin/c.lua` | Calls `require('stm32').attach()` for every C buffer |
| `lua/plugins/dap.lua` | `arm_gdb` adapter + the **STM32: attach to OpenOCD :3333** configuration |
| `lsp/clangd.lua` | `--query-driver` so clangd finds the arm-none-eabi headers |

## What counts as an STM32 project

A folder (or any parent) with a CubeMX **`.ioc`** file or an **`openocd.cfg`**. Outside such a folder the `<leader>e…` keys and `:OpenOCD…` commands don't exist, so normal C projects are untouched.

## Before you start

- **Tools:** `openocd`, `arm-none-eabi-gcc`, and a gdb ≥ 14 that knows ARM (see `dependencies.md`).
- **gdb:** if `arm-none-eabi-gdb` is on `PATH` it's used, otherwise plain `gdb` (Fedora's gdb already handles ARM bare-metal). Force one with `vim.g.stm32_gdb = '/path/to/gdb'` in `init.lua`.
- **Board:** a project-level `openocd.cfg` wins. Otherwise `board/st_nucleo_f4.cfg` is used (the NUCLEO-F446RE). Change the default with `vim.g.stm32_openocd_cfg = 'board/...cfg'`.
- **Build with `-g3 -O0`** (CubeMX's CMake "Debug" preset is `-O0 -g3`). `-g3` keeps macro info, which is what lets you print CMSIS registers (below).
- **compile_commands.json** for clangd: CubeMX CMake projects already set `CMAKE_EXPORT_COMPILE_COMMANDS`. For Makefile projects use `bear -- make`. If it's in `build/`, symlink it to the project root.

## Quick start

1. Build the firmware (e.g. `cmake --preset Debug && cmake --build build/Debug`).
2. Open a `.c` file in the project and press `<leader>ef`: OpenOCD flashes the `.elf`, resets the board, and keeps running as the gdb server in a small split at the bottom.
3. Set breakpoints with `<leader>db`.
4. Press `<leader>dc` and pick **STM32: attach to OpenOCD :3333**. The `.elf` is found under `build/` (asks once if there are several).
5. OpenOCD halts the MCU when gdb connects. To start from the top of `main`, type `monitor reset halt` in the REPL (`<leader>dr`), then `<leader>dc`.
6. Step / continue / stop with the usual `<leader>d…` keys. `<leader>dt` disconnects gdb; OpenOCD keeps running, so you can attach again.
7. After rebuilding, `<leader>ef` again (it restarts OpenOCD with the new image).

## Keys and commands (STM32 projects only)

| Key | Command | What it does |
|---|---|---|
| `<leader>ef` | `:OpenOCDFlash` | Flash + verify + reset, then keep serving gdb on `:3333` |
| `<leader>es` | `:OpenOCD` | Start the gdb server without flashing |
| `<leader>eq` | `:OpenOCDStop` | Stop OpenOCD (also happens on quit) |

## Registers and CMSIS

With `-g3`, gdb knows the CMSIS/HAL macros, so these work in the REPL or with `<leader>de`:

```
p/x *GPIOA          all GPIOA registers as a struct
p/x GPIOA->ODR      one register
p/x RCC->AHB1ENR
x/8wx 0x40020000    raw memory
info registers      core registers
monitor reset halt  OpenOCD commands go through "monitor"
```

The scopes panel only shows variables, not peripherals. If you later want an SVD peripheral tree, that's what **jedrzejboczar/nvim-dap-cortex-debug** adds (it needs Node + the cortex-debug adapter, so it doesn't fit the no-Mason setup by default).

## clangd and CubeMX flags

clangd reads the GCC flags from `compile_commands.json`. A few GCC-only flags confuse it. Put a `.clangd` in the project root:

```yaml
CompileFlags:
  Remove: [-fcyclomatic-complexity, -mthumb-interwork, -fstack-usage]
```

## Troubleshooting

| Problem | Fix |
|---|---|
| OpenOCD window: `LIBUSB_ERROR_ACCESS` | udev rules: `sudo cp /usr/share/openocd/contrib/60-openocd.rules /etc/udev/rules.d/ && sudo udevadm control --reload && sudo udevadm trigger`, then replug |
| OpenOCD: `Error: open failed` | Another OpenOCD or STM32CubeProgrammer has the ST-LINK. `<leader>eq`, close the other tool |
| Attach fails right away | OpenOCD isn't running (`<leader>es`). Check `:DapShowLog` and that the gdb version is ≥ 14 |
| gdb: `Remote 'g' packet reply is too long` / wrong architecture | You're on an x86-only gdb. Install `arm-none-eabi-gdb` or set `vim.g.stm32_gdb` |
| Breakpoints don't hit after rebuilding | The board still has the old image: `<leader>ef` |
| clangd: `'stdint.h' file not found` | `compile_commands.json` missing from the root, or the toolchain isn't matched by `--query-driver` in `lsp/clangd.lua` |
