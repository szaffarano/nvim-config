vim.pack.add {
  { src = 'https://github.com/mfussenegger/nvim-lint' },
}

local lint = require 'lint'

lint.linters_by_ft = {
  bash = { 'bash' },
  dockerfile = { 'hadolint' },
  fish = { 'fish' },
  go = { 'golangcilint' },
  markdown = { 'rumdl' },
  nix = { 'nix' },
  sh = { 'shellcheck' },
  zsh = { 'zsh' },
}

local lint_group = vim.api.nvim_create_augroup('my.lint', { clear = true })

vim.api.nvim_create_autocmd({ 'BufEnter', 'BufWritePost', 'InsertLeave' }, {
  group = lint_group,
  callback = function(ev)
    if require('config.sensitive').is_sensitive(ev.buf) then
      return
    end
    lint.try_lint()
  end,
})

vim.keymap.set({ 'n', 'x' }, '<F2>', function()
  local filter = { bufnr = 0 }
  vim.diagnostic.enable(not vim.diagnostic.is_enabled(filter), filter)
end, { desc = 'Toggle diagnostics in this buffer' })

vim.keymap.set({ 'n', 'x' }, '<S-F2>', function()
  vim.diagnostic.enable(not vim.diagnostic.is_enabled())
end, { desc = 'Toggle diagnostics in all buffers' })
