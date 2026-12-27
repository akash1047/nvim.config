-- Entry point (split into config/ and plugins/ modules).
-- Leader keys must be set before plugins load.

vim.loader.enable() -- Cache compiled Lua for faster startup

vim.g.mapleader = ' '
vim.g.maplocalleader = ' '
vim.g.have_nerd_font = false -- Set to true if you have a Nerd Font installed

-- Core configuration
require 'config.options' -- vim.o settings and diagnostics
require 'config.keymaps' -- leader/window/buffer keymaps
require 'config.autocmds' -- yank highlight, cursor restore
require 'config.pack' -- vim.pack build hooks (treesitter, fzf-native, luasnip)

-- Plugins
require 'plugins.editor' -- guess-indent, autopairs, indent guides, mini.ai/surround/statusline
require 'plugins.ui' -- which-key, colorscheme, todo-comments
require 'plugins.git' -- gitsigns
require 'plugins.telescope' -- fuzzy finder
require 'plugins.lsp' -- language servers, Mason, fidget
require 'plugins.formatting' -- conform.nvim
require 'plugins.completion' -- blink.cmp + luasnip + friendly-snippets
require 'plugins.treesitter' -- syntax highlighting and indentation
require 'plugins.oil' -- file explorer (<leader>e, -)
require 'plugins.lint' -- nvim-lint
require 'plugins.debug' -- DAP debugging
require 'plugins.claudecode' -- Claude Code IDE integration
require 'plugins.codex' -- OpenAI Codex CLI (<leader>ao)

-- Last, so a project can override anything above
require('project').setup() -- runs the project's .nvim.lua

-- vim: ts=2 sts=2 sw=2 et
