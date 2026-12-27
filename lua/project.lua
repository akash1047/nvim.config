-- Project config: runs the `.nvim.lua` of the project you are working in.
--
-- The nearest `.nvim.lua` at or above the current directory marks the project root ($HOME itself is not searched).
-- It is plain Lua, and runs once per session: at startup or on the first `:cd` into the project. Example:
--
--   local project = require 'project'
--   project.extend('skip_dirs', { 'generated' }) -- add to the global list
--   project.set('skip_dirs', { 'generated' }) -- or replace it
--
-- Settings made with `extend` and `set` apply only inside that project. Anything else the file does
-- (options, keymaps, ...) is normal Lua and stays until Neovim exits.
--
-- Only trusted files run (see `:help trust`). To trust one: open it, run `:trust`, then `:ProjectReload`.
-- Do the same after every edit, because trust is tied to the file's contents.

local M = {}

---@class ProjectSettings
---@field set table<string, any>
---@field extend table<string, any[]>

---@type table<string, ProjectSettings> Settings by `.nvim.lua` path; has an entry for every file already handled
local projects = {}

---@type ProjectSettings? Settings of the file being run right now
local current

---@param dir? string Defaults to the current directory
---@return string?
local function find_file(dir)
  dir = vim.fs.normalize(dir or vim.fn.getcwd())
  return vim.fs.find('.nvim.lua', {
    path = vim.uv.fs_realpath(dir) or dir,
    upward = true,
    stop = vim.uv.fs_realpath(vim.uv.os_homedir()),
    type = 'file',
    follow = true,
  })[1]
end

---@return ProjectSettings
local function current_settings() return current or error('project.set/extend only work while .nvim.lua is running', 3) end

--- Replace a setting for this project. Call from `.nvim.lua`.
---@param name string
---@param value any
function M.set(name, value) current_settings().set[name] = value end

--- Add items to a list setting for this project. Call from `.nvim.lua`.
---@param name string
---@param items any[]
function M.extend(name, items)
  vim.validate('items', items, 'table')
  local extend = current_settings().extend
  extend[name] = vim.list_extend(extend[name] or {}, items)
end

--- Read a setting, for use in the rest of the config. Call it when the value is needed, not once at startup.
---@generic T
---@param name string
---@param default T Used when the project does not set it
---@param dir? string Directory whose project to look up, defaults to the current one
---@return T
function M.get(name, default, dir)
  local settings = projects[find_file(dir)]
  if not settings then return default end

  local value = settings.set[name]
  if value == nil then value = default end
  local extra = settings.extend[name]
  return extra and vim.list_extend(vim.deepcopy(value or {}), extra) or value
end

--- Run the current project's `.nvim.lua`, unless this session already handled it.
---@return 'loaded'|'not trusted'|nil result nil when there was nothing to do or the error was already shown
local function load_project()
  local file = find_file()
  if not file or projects[file] then return end
  projects[file] = { set = {}, extend = {} } -- set first, so an ignored file does not prompt again

  local source = vim.secure.read(file) -- nil unless trusted; prompts for unknown or changed files
  if type(source) ~= 'string' then return 'not trusted' end

  local settings = { set = {}, extend = {} }
  local previous = current
  current = settings
  local chunk, err = loadstring(source, '@' .. file)
  local ok = false
  if chunk then
    ok, err = pcall(chunk)
  end
  current = previous

  if not ok then
    vim.notify(('Project config failed, using global settings:\n%s'):format(err), vim.log.levels.ERROR)
    return
  end
  projects[file] = settings
  return 'loaded'
end

function M.setup()
  -- This module replaces 'exrc', which would run `.nvim.lua` a second time after init.lua.
  load_project()
  vim.o.exrc = false

  vim.api.nvim_create_autocmd('DirChanged', {
    desc = 'Load project config',
    group = vim.api.nvim_create_augroup('project-config', { clear = true }),
    nested = true, -- so files opened from here get their filetype
    callback = function() load_project() end,
  })

  vim.api.nvim_create_user_command('ProjectReload', function()
    local file = find_file()
    if not file then return vim.notify 'No .nvim.lua found for this directory' end
    projects[file] = nil
    local result = load_project()
    if result then vim.notify(('Project config %s: %s'):format(result, file)) end
  end, { desc = 'Run the .nvim.lua of the current project again' })
end

return M
