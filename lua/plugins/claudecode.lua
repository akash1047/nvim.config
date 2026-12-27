-- Claude Code IDE integration: MCP WebSocket server lets Claude open files,
-- read selections, push diffs, and query diagnostics.

vim.pack.add { 'https://github.com/coder/claudecode.nvim' }

require('claudecode').setup {
  terminal = {
    provider = 'native',
    split_side = 'right',
    split_width_percentage = 0.35,
    auto_close = true,
  },
  track_selection = true,
  git_repo_cwd = true,
}

-- Keymaps
vim.keymap.set('n', '<leader>ac', '<cmd>ClaudeCode<CR>', { desc = '[A]I [C]laude toggle' })
vim.keymap.set('n', '<leader>af', '<cmd>ClaudeCodeFocus<CR>', { desc = '[A]I [F]ocus' })
vim.keymap.set('n', '<leader>ar', '<cmd>ClaudeCode --resume<CR>', { desc = '[A]I [R]esume' })
vim.keymap.set('n', '<leader>am', '<cmd>ClaudeCodeSelectModel<CR>', { desc = '[A]I [M]odel select' })
vim.keymap.set('n', '<leader>ab', '<cmd>ClaudeCodeAdd %<CR>', { desc = '[A]I add [B]uffer' })
vim.keymap.set('v', '<leader>as', '<cmd>ClaudeCodeSend<CR>', { desc = '[A]I [S]end selection' })
vim.keymap.set('n', '<leader>aa', '<cmd>ClaudeCodeDiffAccept<CR>', { desc = '[A]I [A]ccept diff' })
vim.keymap.set('n', '<leader>ad', '<cmd>ClaudeCodeDiffDeny<CR>', { desc = '[A]I [D]eny diff' })
