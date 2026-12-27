-- File manager (oil.nvim) — edit filesystem like a buffer
-- <leader>e  open oil  |  -  open parent dir

vim.pack.add { 'https://github.com/stevearc/oil.nvim' }

require('oil').setup {
  view_options = { show_hidden = true },
  float = { padding = 2 },
}

vim.keymap.set('n', '<leader>e', '<Cmd>Oil<CR>', { desc = 'Open [E]xplorer' })
vim.keymap.set('n', '-', '<Cmd>Oil<CR>', { desc = 'Open parent dir' })
