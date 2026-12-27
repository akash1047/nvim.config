-- Asynchronous linting with nvim-lint
-- Install linters via :Mason, then add them below

vim.pack.add { 'https://github.com/mfussenegger/nvim-lint' }

local lint = require 'lint'
lint.linters_by_ft = {
  -- Add linters per filetype (install via Mason first):
  -- markdown = { 'markdownlint' },
  -- python   = { 'ruff' },
  -- javascript = { 'eslint_d' },
  -- sh       = { 'shellcheck' },
}

vim.api.nvim_create_autocmd({ 'BufEnter', 'BufWritePost', 'InsertLeave' }, {
  group = vim.api.nvim_create_augroup('nvim-lint', { clear = true }),
  callback = function()
    if vim.bo.modifiable then lint.try_lint() end
  end,
})
