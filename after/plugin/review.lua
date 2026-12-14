vim.pack.add {
  { src = 'https://github.com/MunifTanjim/nui.nvim' },
  { src = 'https://github.com/esmuellert/codediff.nvim' },
  { src = 'https://github.com/georgeguimaraes/review.nvim', version = vim.version.range '*' },
}

require('review').setup {}

local map = vim.keymap.set
map('n', '<leader>Rr', '<cmd>Review<cr>', { desc = '[R]eview working tree' })
map('n', '<leader>Rc', '<cmd>Review commits<cr>', { desc = '[R]eview [c]ommits' })
map('n', '<leader>Rb', '<cmd>Review branch<cr>', { desc = '[R]eview [b]ranch' })
map({ 'n', 'v' }, '<leader>Rn', ':Review note<cr>', { desc = '[R]eview [n]ote here' })
map('n', '<leader>Rx', '<cmd>Review export<cr>', { desc = '[R]eview e[x]port' })
