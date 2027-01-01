vim.pack.add { { src = 'https://github.com/barreiroleo/ltex_extra.nvim', version = 'dev' } }

local path = vim.fn.expand '~/.local/share/ltex'
vim.fn.mkdir(path, 'p', 448)
require('ltex_extra').setup {
  load_langs = { 'en-US', 'es-AR' },
  path = path,
  log_level = 'error',
}
