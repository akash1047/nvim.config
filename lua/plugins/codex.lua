-- OpenAI Codex CLI in a floating terminal (needs `npm i -g @openai/codex`, or autoinstall).

vim.pack.add { 'https://github.com/johnseth97/codex.nvim' }

require('codex').setup {
  border = 'rounded',
  width = 0.8,
  height = 0.8,
  autoinstall = true,
}

vim.keymap.set('n', '<leader>ao', '<cmd>CodexToggle<CR>', { desc = '[A]I C[o]dex toggle' })
