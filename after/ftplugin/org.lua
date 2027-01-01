vim.opt_local.spell = true
vim.opt_local.conceallevel = 2
vim.opt_local.concealcursor = 'c'
vim.opt_local.foldenable = true
vim.opt_local.foldlevel = 99

vim.bo.textwidth = 110

vim.keymap.set('n', '<leader>oI', function()
  Org:indent_mode()
end, { buffer = true, desc = 'Toggle Org indentation' })
