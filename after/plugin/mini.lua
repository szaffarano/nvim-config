vim.pack.add {
  { src = 'https://github.com/nvim-mini/mini.nvim' },
  { src = 'https://github.com/nvim-mini/mini.extra' },
  { src = 'https://github.com/rafamadriz/friendly-snippets' },
}

local pick = require 'mini.pick'
local extra = require 'mini.extra'
local ai = require 'mini.ai'
local snippets = require 'mini.snippets'
local statusline = require 'mini.statusline'
local surround = require 'mini.surround'
local diff = require 'mini.diff'
local pairs = require 'mini.pairs'

pick.setup {
  mappings = {
    toggle_info = '<C-k>',
    choose = '<C-y>',
  },
}

pick.registry.modified = function()
  return pick.builtin.cli(
    { command = { 'git', 'diff', '--name-only', 'HEAD' } },
    { source = { name = 'Modified files' } }
  )
end

pick.registry.config = function()
  return pick.builtin.files(nil, { source = { cwd = vim.fn.stdpath 'config' } })
end

ai.setup {
  n_lines = 500,
  custom_textobjects = {
    -- Function
    f = ai.gen_spec.treesitter { a = '@function.outer', i = '@function.inner' },
    -- Class
    c = ai.gen_spec.treesitter { a = '@class.outer', i = '@class.inner' },
  },
}

snippets.setup {
  snippets = {
    snippets.gen_loader.from_lang(),
  },
}

surround.setup {
  mappings = {
    add = 'Sa',
    delete = 'Sd',
    find = 'Sf',
    find_left = 'SF',
    highlight = 'Sh',
    replace = 'Sr',
    update_n_lines = 'Sn',
  },
}

diff.setup {
  source = diff.gen_source.none(),
}

pairs.setup()

statusline.setup { use_icons = true }

local keymap = vim.keymap
local ep = extra.pickers
local sensitive = require 'config.sensitive'

keymap.set('n', '<leader>sk', ep.keymaps, { desc = 'Find keymaps' })
keymap.set('n', '<leader>s.', ep.oldfiles, { desc = 'Find recent files' })
keymap.set('n', '<leader>sR', pick.builtin.resume, { desc = 'Resume last picker' })
keymap.set('n', '<leader>fd', function()
  pick.builtin.cli(
    { command = { 'git', 'ls-files' } },
    { source = { name = 'Dotfiles', cwd = vim.fn.expand '~/.dotfiles' } }
  )
end, { desc = 'Find tracked dotfiles' })

local function can_search()
  if not sensitive.is_sensitive() then
    return true
  end
  vim.notify('Search disabled for sensitive buffers', vim.log.levels.WARN)
  return false
end

keymap.set('n', '<leader>sw', function()
  if not can_search() then
    return
  end
  local word = vim.fn.expand '<cword>'
  if word ~= '' then
    pick.builtin.grep { pattern = word, method = 'plain' }
  end
end, { desc = 'Search current word' })
keymap.set('n', '<leader>/', function()
  if can_search() then
    ep.buf_lines { scope = 'current' }
  end
end, { desc = 'Find lines in current buffer' })

-- Filter before reading lines so protected text never enters the picker history.
keymap.set('n', '<leader>s/', function()
  local items = {}
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    local bo = vim.bo[buf]
    if bo.buflisted and bo.buftype == '' and vim.api.nvim_buf_is_loaded(buf) and not sensitive.is_sensitive(buf) then
      local name = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(buf), ':~:.')
      for lnum, line in ipairs(vim.api.nvim_buf_get_lines(buf, 0, -1, false)) do
        table.insert(items, { bufnr = buf, lnum = lnum, text = ('%s:%d: %s'):format(name, lnum, line) })
      end
    end
  end
  pick.start { source = { name = 'Open buffer lines', items = items } }
end, { desc = 'Find lines in open buffers' })

keymap.set('n', '<leader>sf', '<cmd>Pick files<cr>', { desc = 'Find files' })
keymap.set('n', '<leader>sg', '<cmd>Pick grep_live<cr>', { desc = 'Live grep' })
keymap.set('n', '<leader><leader>', '<cmd>Pick buffers<cr>', { desc = 'Find buffers' })
keymap.set('n', '<leader>sh', '<cmd>Pick help<cr>', { desc = 'Find help' })
keymap.set('n', '<leader>sm', '<cmd>Pick modified<cr>', { desc = 'Find git-modified files' })
keymap.set('n', '<leader>sc', '<cmd>Pick config<cr>', { desc = 'Find config files' })
keymap.set('n', '<leader>sd', ep.diagnostic, { desc = 'Find diagnostics' })
keymap.set('n', '<leader>sr', function()
  ep.lsp { scope = 'references' }
end, { desc = 'Find LSP references' })

keymap.set('n', 'gd', function()
  ep.lsp { scope = 'definition' }
end, { desc = 'Go to definition' })
keymap.set('n', 'gr', function()
  ep.lsp { scope = 'references' }
end, { desc = 'Go to references' })
keymap.set('n', 'gI', function()
  ep.lsp { scope = 'implementation' }
end, { desc = 'Go to implementation' })
