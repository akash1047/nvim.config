# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

A personal Neovim config (>= 0.12, uses built-in `vim.pack`) split into modules. No build or test suite.

## Commands

- Format check: `stylua --check .` — config in `.stylua.toml` (2 spaces, single quotes, no call parens, 160 cols). Format with `stylua .`.
- Headless load check: `nvim --headless +qa` (errors print on stderr); `:checkhealth config` runs `lua/config/health.lua`.
- Plugins: `:lua vim.pack.update(nil, { offline = true })` inspects state; `:lua vim.pack.update()` fetches updates (`:write` applies, `:quit` cancels).
- LSP servers/tools: `:Mason`.

## Architecture

`init.lua` sets leaders (before anything else), then `require`s modules in a fixed order:

1. `lua/config/*` — options, keymaps, autocmds, and `pack.lua` (a `PackChanged` autocmd running build steps: `make` for telescope-fzf-native, `make install_jsregexp` for LuaSnip, `TSUpdate` for nvim-treesitter). `pack.lua` must load before plugins so the hook exists when they're first installed.
2. `lua/plugins/*` — one file per concern. Each file calls `vim.pack.add { 'https://github.com/...' }` and then `setup`s the plugin itself; there is no lazy-loading spec table. To add a plugin, create/extend a file and add its `require` to `init.lua`.
3. `lua/project.lua` — runs last. Finds the nearest `.nvim.lua` at or above the cwd and runs it if trusted (`vim.secure.read`), at startup and on `DirChanged`. It replaces `'exrc'` and turns that option off.

Notes that span files:
- Per-project settings: `.nvim.lua` calls `require('project').extend(name, items)` or `.set(name, value)`; config code reads them with `.get(name, default, dir)` at the time of use, not at startup. Current settings: `skip_dirs` (`plugins/telescope.lua`).
- LSP (`plugins/lsp.lua`): the `servers` table drives everything — each entry is passed to `vim.lsp.config`/`vim.lsp.enable` and its keys are also fed to mason-tool-installer as `ensure_installed`. Formatting for Lua is stylua via `plugins/formatting.lua` (conform; format-on-save only for filetypes listed in `enabled_filetypes`); `lua_ls` formatting is disabled.
- `plugins/debug.lua` (nvim-dap, `<leader>d*` keymaps) is enabled in `init.lua`. Adapters come from mason-nvim-dap's `ensure_installed` (currently `js` for Node/NestJS); nvim-dap reads `.vscode/launch.json` automatically.
- `plugins/claudecode.lua` wires coder/claudecode.nvim (`<leader>a*` keymaps).
- `nvim-pack-lock.json` is the plugin lockfile.
