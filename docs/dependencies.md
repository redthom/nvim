# External Dependencies

Everything this config needs that **lazy.nvim does not install for you**. Plugins themselves are downloaded automatically on first start. The tools below have to be installed by hand (this config doesn't use Mason).

Commands are for Fedora (`dnf`). Versions in brackets are what's known to work.

## Checklist

| Tool | Needed for | Where it must be |
|---|---|---|
| Neovim ≥ 0.12 | everything | `PATH` |
| git | lazy.nvim downloading plugins | `PATH` |
| curl, tar, unzip | treesitter parser downloads, installing the Java extensions | `PATH` |
| make, gcc | building telescope-fzf-native and treesitter parsers | `PATH` |
| tree-sitter CLI ≥ 0.26 | nvim-treesitter (`main` branch) compiling parsers | `PATH` |
| ripgrep (`rg`) | telescope live grep (`<leader>fg`) | `PATH` |
| fd | telescope find files (`<leader>ff`) | `PATH` |
| wl-clipboard (Wayland) or xclip (X11) | `clipboard = 'unnamedplus'` (yank to system clipboard) | `PATH` |
| A Nerd Font | icons (`have_nerd_font = true`) | set as your terminal font |
| lua-language-server [3.19] | Lua LSP | `PATH` |
| clangd | C/C++ LSP | `PATH` |
| gdb ≥ 14 | C debugging (native DAP mode) | `PATH` |
| arm-none-eabi-gcc + newlib | STM32 builds, clangd `--query-driver` | `PATH` |
| openocd | STM32 flashing / gdb server | `PATH` |
| JDK ≥ 21 | running jdtls, compiling/running Java | `PATH` (`java`) |
| jdtls [1.60] | Java LSP | `~/.local/share/jdtls/` |
| java-debug [0.53.1] | Java debugging and running tests | `~/.local/share/java-debug/` |
| vscode-java-test [0.47] | running JUnit tests | `~/.local/share/vscode-java-test/` |

The last three paths are hard-coded in `lua/java/init.lua`.

## Install

### System packages

```sh
sudo dnf install neovim git curl tar unzip make gcc ripgrep fd-find tree-sitter-cli \
  wl-clipboard clang-tools-extra gdb java-21-openjdk-devel \
  arm-none-eabi-gcc-cs arm-none-eabi-newlib openocd
```

- `clang-tools-extra` provides `clangd`.
- Fedora's `gdb` debugs ARM bare-metal targets too, so there's no separate `arm-none-eabi-gdb` package. If you install the Arm GNU Toolchain instead, its `arm-none-eabi-gdb` is used automatically (it must be ≥ 14). For OpenOCD USB access, see the udev note in `stm32.md`.
- Use `xclip` instead of `wl-clipboard` on X11.
- Check the Neovim version with `nvim --version`. If the packaged one is older than 0.12, use the release tarball from <https://github.com/neovim/neovim/releases>.
- If `tree-sitter-cli` isn't packaged or is older than 0.26, get the binary from <https://github.com/tree-sitter/tree-sitter/releases> and put it in `~/.local/bin/`.

### Nerd Font

Download one from <https://www.nerdfonts.com/font-downloads> (e.g. JetBrainsMono), then:

```sh
mkdir -p ~/.local/share/fonts && unzip -o JetBrainsMono.zip -d ~/.local/share/fonts/JetBrainsMono && fc-cache -f
```

Select it as your terminal's font.

### lua-language-server

```sh
V=3.19.1; mkdir -p ~/.local/share/lua-language-server && cd ~/.local/share/lua-language-server && \
  curl -fL https://github.com/LuaLS/lua-language-server/releases/download/$V/lua-language-server-$V-linux-x64.tar.gz | tar xz
mkdir -p ~/.local/bin && cat > ~/.local/bin/lua-language-server <<'EOF'
#!/usr/bin/env bash
exec "$HOME/.local/share/lua-language-server/bin/lua-language-server" "$@"
EOF
chmod +x ~/.local/bin/lua-language-server
```

Make sure `~/.local/bin` is on your `PATH`.

### jdtls

```sh
mkdir -p ~/.local/share/jdtls && cd ~/.local/share/jdtls && \
  curl -fL https://download.eclipse.org/jdtls/snapshots/jdt-language-server-latest.tar.gz | tar xz
```

For a specific release instead of the latest snapshot, pick a tarball from <https://download.eclipse.org/jdtls/milestones/>.

### java-debug

```sh
mkdir -p ~/.local/share/java-debug && curl -fLo ~/.local/share/java-debug/com.microsoft.java.debug.plugin-0.53.1.jar \
  https://repo1.maven.org/maven2/com/microsoft/java/com.microsoft.java.debug.plugin/0.53.1/com.microsoft.java.debug.plugin-0.53.1.jar
```

### vscode-java-test

The `.vsix` is a zip. jdtls loads the jars from `extension/server/`.

```sh
V=0.47.0; mkdir -p ~/.local/share/vscode-java-test && cd ~/.local/share/vscode-java-test && \
  curl -fLo t.vsix https://open-vsx.org/api/vscjava/vscode-java-test/$V/file/vscjava.vscode-java-test-$V.vsix && \
  unzip -oq t.vsix && rm t.vsix
```

### Per project: JUnit (plain Java projects only)

Maven/Gradle projects get JUnit from the build file. For a project without a build tool, put the console-standalone jar in `lib/` (see `java_debugging.md`).

### Per project: C debug builds

Compile with debug info (`-g`, and ideally `-O0`) or gdb can't map the program back to your source. See `c_debugging.md`.

## First start

1. Clone this config to `~/.config/nvim` and run `nvim`. lazy.nvim installs itself and every plugin at the versions in `lazy-lock.json`.
2. Treesitter parsers (c, go, java, lua, python, rust) compile in the background on first start.
3. Restart Neovim, then check:
   ```vim
   :checkhealth
   ```
   Look at the `lazy`, `nvim-treesitter`, `telescope` and `vim.lsp` sections.
4. Open a Java file. If any of the Java extensions are missing, you get a `... not found` warning naming the folder it looked in.
