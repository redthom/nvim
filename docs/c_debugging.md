# Debugging C in Neovim

Uses **nvim-dap** (debugger client) with **gdb's built-in DAP mode** (`gdb --interpreter=dap`, gdb ≥ 14). No separate debug adapter is needed. The setup is in `lua/plugins/dap.lua`, and the keymaps are the same as for Java (see `commands.md`).

## Before you start

- **gdb must be 14 or newer.** Check with `gdb --version`. Older versions don't have the DAP interpreter.
- **Build with debug info.** Without `-g`, breakpoints won't bind to source lines. `-O0` keeps variables from being optimized away.
  ```sh
  gcc -g -O0 -o main main.c
  ```
  With a Makefile, add `-g -O0` to `CFLAGS`.

## Quick start

1. Open the C file: `nvim main.c`
2. Put the cursor on a line and press `<leader>db` to set a breakpoint.
3. Press `<leader>dc` and pick **Launch**.
4. Enter the path to the compiled executable (it starts at the current directory), then any arguments (separated by spaces, or leave it empty).
5. The dap-ui panels open and the program runs until it hits the breakpoint. Variable values are shown inline and in the scopes panel.
6. Step with `<leader>do` / `<leader>di` / `<leader>dO`, continue with `<leader>dc`, stop with `<leader>dt`.

The program's output appears in the dap-ui console panel. Expressions typed in the REPL (`<leader>dr`) are evaluated by gdb, so C expressions like `arr[2]`, `*ptr` or `s->name` work.

## Configurations

`<leader>dc` (when no session is running) asks which one to use:

| Name | What it does |
|---|---|
| **Launch** | Starts the executable you enter, with the arguments you enter. Working directory is the current directory. |
| **Attach to process** | Asks for a process name filter, then lets you pick a running process. Also asks for its executable so gdb can load symbols. |
| **Attach to gdbserver :1234** | Connects to a `gdbserver` listening on `localhost:1234`, e.g. one started with `gdbserver :1234 ./main`. |

Attaching to a running process usually needs ptrace permission. If it fails with "Operation not permitted", either run `sudo sysctl kernel.yama.ptrace_scope=0` (until reboot) or start the program under gdbserver instead.

## Troubleshooting

| Problem | Fix |
|---|---|
| Breakpoint shows `R` (rejected) | The executable has no debug info (rebuild with `-g`), or it's out of date (rebuild after editing). |
| Variables show `<optimized out>` | Rebuild with `-O0`. |
| `<leader>dc` fails right away | Check `gdb --version` is ≥ 14, then look at `:DapShowLog`. |
| Pointers to structs only show an address | Expand them in the scopes panel (`<CR>`), or type `*ptr` in the REPL. |
