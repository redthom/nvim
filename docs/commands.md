# Most-used commands

Leader is `<space>`. Local leader is `\`.

## Custom keymaps (init.lua)

| Key | Mode | What it does |
|---|---|---|
| `<space><space>x` | n | Source current file (`:source %`) — reload a config file |
| `<space>x` | n | Run current line as Lua |
| `<space>x` | v | Run selected lines as Lua |
| `<Esc>` | n | Clear search highlight |
| `gd` | n | Go to definition (LSP) |

## Telescope (`<leader>f…`)

| Key | What it does |
|---|---|
| `<leader>ff` | Find files |
| `<leader>fg` | Live grep (ripgrep) across project |
| `<leader>fb` | Switch between open buffers |
| `<leader>fh` | Search help tags |

Inside a picker: `<C-n>`/`<C-p>` move, `<CR>` open, `<C-x>` split, `<C-v>` vsplit, `<C-t>` tab, `<Esc>` close.

## LSP (built-in Neovim defaults, active for `lua_ls`, `clangd` and `jdtls`)

| Key | What it does |
|---|---|
| `K` | Hover docs |
| `grn` | Rename symbol |
| `gra` | Code action (n/v) |
| `grr` | List references |
| `gri` | Go to implementation |
| `grt` | Go to type definition |
| `gO` | Document symbols |
| `<C-s>` (insert) | Signature help |
| `<C-x><C-o>` (insert) | Omni-completion via LSP |
| `[d` / `]d` | Previous / next diagnostic |
| `<C-w>d` | Show diagnostic under cursor in a float |
| `:LspInfo` | Show attached LSP clients |
| `:LspRestart` | Restart LSP for the buffer |

## Debugger — nvim-dap (`<leader>d…`)

Java is set up via nvim-jdtls (full guide in `java_debugging.md`). C uses gdb's built-in DAP mode (guide in `c_debugging.md`).
The nvim-dap-ui panels open when a session starts and close when it ends. Variable values are shown inline next to the code (nvim-dap-virtual-text).

| Key | What it does |
|---|---|
| `<leader>db` | Toggle breakpoint on current line |
| `<leader>dc` | Start debugging / continue to next breakpoint |
| `<leader>do` | Step over |
| `<leader>di` | Step into |
| `<leader>dO` | Step out |
| `<leader>dr` | Open debug REPL |
| `<leader>dt` | Terminate the program |
| `<leader>du` | Toggle the dap-ui panels |
| `<leader>de` | Evaluate the expression under the cursor / selection in a float (n/v) |
| `:DapClearBreakpoints` | Remove all breakpoints |
| `:JdtUpdateHotcode` | Apply saved code changes to the running Java program |

## STM32 / OpenOCD (`<leader>e…`, only in projects with a `.ioc` or `openocd.cfg`)

Full guide in `stm32.md`. Debug with the normal `<leader>d…` keys and pick **STM32: attach to OpenOCD :3333**.

| Key | What it does |
|---|---|
| `<leader>ef` | Flash the `.elf`, reset, keep OpenOCD running as gdb server (`:OpenOCDFlash`) |
| `<leader>es` | Start OpenOCD without flashing (`:OpenOCD`) |
| `<leader>eq` | Stop OpenOCD (`:OpenOCDStop`) |

## Java tests — JUnit (`<leader>t…`, Java buffers only)

Setup and project layouts are in `java_debugging.md` ("Running JUnit tests").

| Key | What it does |
|---|---|
| `<leader>tc` | Run every test in the current class |
| `<leader>tm` | Run the test method under the cursor |
| `<leader>tp` | Pick a test from a list and run it |
| `<leader>ts` | Jump between a test and the class it tests |
| `<leader>tg` | Generate tests for the current class |

## Plugins / maintenance

| Command | What it does |
|---|---|
| `:Lazy` | Open lazy.nvim UI (`U` update, `S` sync, `X` clean, `q` quit) |
| `:Lazy sync` | Install/update/clean plugins to match spec |
| `:TSUpdate` | Update treesitter parsers (c, go, java, lua, python, rust) |
| `:TSInstall <lang>` | Install a new parser |
| `:checkhealth` | Diagnose setup problems |

## Handy defaults enabled by your options

- `:%s/foo/bar/` — live preview in a split (`inccommand = 'split'`)
- Yank/paste uses system clipboard (`clipboard = 'unnamedplus'`) — `y`/`p` work with other apps
- Searches are case-insensitive unless you type a capital (`ignorecase` + `smartcase`)
- `:q` on a modified buffer prompts to save instead of erroring (`confirm`)
- Yanked text flashes briefly (TextYankPost highlight)
- In git commit messages: spell-check is on (`z=` suggest, `]s` next misspelling), guide columns at 51/73
