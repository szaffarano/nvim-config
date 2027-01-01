-- Run from the repository root with nvim --clean -i NONE -l tests/sensitive.lua
vim.opt.runtimepath:prepend(vim.fn.getcwd())
vim.g.extra_sensitive_patterns = { '/private%.json$' }
local started = false
vim.lsp.start = function()
  started = true
end
local policy = require 'config.sensitive'
policy.setup()

local root = vim.fn.tempname()
vim.fn.mkdir(root, 'p')
for _, name in ipairs {
  '.env',
  '.env.local',
  '.envrc',
  '.envrc.local',
  'pass.abc/value.txt',
  'passage.abc/value.txt',
  'gopass123/secret',
  'private.json',
} do
  local path = root .. '/' .. name
  vim.fn.mkdir(vim.fs.dirname(path), 'p')
  vim.fn.writefile({ 'EXAMPLE=test' }, path)
  vim.cmd.edit(vim.fn.fnameescape(path))
  assert(policy.is_sensitive(), name)
  assert(not vim.bo.undofile and not vim.bo.swapfile and not vim.bo.modeline)
  assert(vim.o.shadafile == 'NONE' and vim.o.clipboard == '')
  vim.lsp.start({}, { bufnr = vim.api.nvim_get_current_buf() })
  assert(not started)
end

local protected = vim.api.nvim_get_current_buf()
vim.cmd.vnew()
assert(not policy.is_sensitive() and policy.is_sensitive(protected))
vim.lsp.start({}, { bufnr = protected })
assert(not started)
vim.lsp.start {}
assert(started)
vim.fn.delete(root, 'rf')
