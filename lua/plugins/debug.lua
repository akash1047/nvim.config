-- DAP: Debug Adapter Protocol
-- Adapters are installed via mason-nvim-dap `ensure_installed` below (js, delve for Go, codelldb for Rust/C++)
-- .vscode/launch.json is read automatically by nvim-dap

vim.pack.add {
  'https://github.com/mfussenegger/nvim-dap',
  'https://github.com/rcarriga/nvim-dap-ui',
  'https://github.com/nvim-neotest/nvim-nio',
  'https://github.com/mason-org/mason.nvim',
  'https://github.com/jay-babu/mason-nvim-dap.nvim',
}

local dap = require 'dap'
local dapui = require 'dapui'

-- Keymaps
vim.keymap.set('n', '<leader>dc', dap.continue, { desc = '[D]ebug Start/[C]ontinue' })
vim.keymap.set('n', '<leader>di', dap.step_into, { desc = '[D]ebug Step [I]nto' })
vim.keymap.set('n', '<leader>do', dap.step_over, { desc = '[D]ebug Step [O]ver' })
vim.keymap.set('n', '<leader>dO', dap.step_out, { desc = '[D]ebug Step [O]ut' })
vim.keymap.set('n', '<leader>dt', dap.terminate, { desc = '[D]ebug [T]erminate' })
vim.keymap.set('n', '<leader>db', dap.toggle_breakpoint, { desc = '[D]ebug [B]reakpoint toggle' })
vim.keymap.set('n', '<leader>dB', function() dap.set_breakpoint(vim.fn.input 'Breakpoint condition: ') end, { desc = '[D]ebug [B]reakpoint condition' })
vim.keymap.set('n', '<leader>du', dapui.toggle, { desc = '[D]ebug Toggle [U]I' })
vim.keymap.set({ 'n', 'v' }, '<leader>de', function() dapui.eval(nil, { enter = true }) end, { desc = '[D]ebug [E]val under cursor' })
vim.keymap.set('n', '<leader>dr', dap.run_to_cursor, { desc = '[D]ebug [R]un to cursor' })

require('mason-nvim-dap').setup {
  automatic_installation = true,
  handlers = {},
  ensure_installed = {
    'js', -- Node / NestJS (js-debug-adapter)
    -- 'delve',    -- Go
    -- 'codelldb', -- Rust / C++
  },
}

-- launch.json configs are only offered for filetypes mapped here (default is the type name itself)
require('dap.ext.vscode').type_to_filetypes['pwa-node'] = { 'javascript', 'typescript', 'javascriptreact', 'typescriptreact' }

-- mason-nvim-dap has no handler for js-debug-adapter, so register pwa-node by hand
dap.adapters['pwa-node'] = {
  type = 'server',
  host = 'localhost',
  port = '${port}',
  executable = { command = 'js-debug-adapter', args = { '${port}' } },
}

-- Attach to any Node process started with --inspect (e.g. `nest start --debug --watch`)
for _, ft in ipairs { 'javascript', 'typescript' } do
  dap.configurations[ft] = {
    { type = 'pwa-node', request = 'attach', name = 'Attach Node (9229)', port = 9229, restart = true, sourceMaps = true, cwd = '${workspaceFolder}' },
  }
end

-- C / C++ through GDB's built-in DAP support (GDB 14+). Build with -g first.
dap.adapters.gdb = { type = 'executable', command = 'gdb', args = { '--interpreter=dap' } }
for _, ft in ipairs { 'c', 'cpp' } do
  dap.configurations[ft] = {
    {
      type = 'gdb',
      request = 'launch',
      name = 'Launch program (GDB)',
      program = function()
        local path = vim.fn.input('Program: ', vim.fn.getcwd() .. '/build/', 'file')
        return path ~= '' and path or dap.ABORT
      end,
      cwd = '${workspaceFolder}',
    },
  }
end

dapui.setup {
  icons = { expanded = '▾', collapsed = '▸', current_frame = '*' },
  ---@diagnostic disable-next-line: missing-fields
  controls = {
    icons = {
      pause = '⏸',
      play = '▶',
      step_into = '⏎',
      step_over = '⏭',
      step_out = '⏮',
      step_back = 'b',
      run_last = '▶▶',
      terminate = '⏹',
      disconnect = '⏏',
    },
  },
}

dap.listeners.after.event_initialized['dapui_config'] = dapui.open
dap.listeners.before.event_terminated['dapui_config'] = dapui.close
dap.listeners.before.event_exited['dapui_config'] = dapui.close
