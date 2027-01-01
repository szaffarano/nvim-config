vim.pack.add { 'https://github.com/MeanderingProgrammer/render-markdown.nvim' }

require('render-markdown').setup {
  completions = { lsp = { enabled = true }, blink = { enabled = true } },
  restart_highlighter = true,
  code = { border = 'thin', sign = false, width = 'block', min_width = 78 },
  heading = { sign = false, width = 'block' },
  indent = { enable = true },
}

vim.keymap.set('n', '<F3>', '<cmd>RenderMarkdown toggle<cr>', { desc = 'Toggle Markdown rendering' })
