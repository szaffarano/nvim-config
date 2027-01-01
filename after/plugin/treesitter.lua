---@type table<string, { indent?: boolean, aliases?: string[] }>
local languages = {
  asm = {},
  c = { indent = true },
  cpp = { indent = true },
  dockerfile = {},
  bash = { aliases = { 'sh' } },
  fish = {},
  zsh = {},
  gitcommit = {},
  go = {},
  ini = {},
  java = {},
  javascript = {},
  json = {},
  just = {},
  kotlin = {},
  lua = { indent = true },
  markdown = {},
  markdown_inline = {},
  nix = {},
  python = {},
  rust = {},
  sql = {},
  terraform = {},
  toml = { indent = true },
  typescript = {},
  yaml = {},
  zig = {},
}

-- filetypes we deliberately have no parser for; don't warn about them
---@type table<string, boolean>
local ignored_languages = {
  env = true,
  oil = true,
  orgagenda = true,
  qf = true,
  text = true,
}

local group = vim.api.nvim_create_augroup('my.treesitter', { clear = true })

vim.pack.add {
  'https://github.com/nvim-treesitter/nvim-treesitter',
  { src = 'https://github.com/nvim-treesitter/nvim-treesitter-textobjects', version = 'main' },
}

require('nvim-treesitter').install 'stable'
-- just in case I want to add a non-stable language
require('nvim-treesitter').install(vim.tbl_keys(languages))

for lang, opts in pairs(languages) do
  if opts.aliases then
    vim.treesitter.language.register(lang, opts.aliases)
  end
end

vim.api.nvim_create_autocmd('FileType', {
  group = group,
  desc = 'Treesitter: highlight (+ indent where it wins)',
  callback = function(ev)
    local ok = pcall(vim.treesitter.start, ev.buf)
    if not ok then
      local ft = vim.bo[ev.buf].filetype
      -- only warn for real files, not UI/scratch buffers
      if vim.bo[ev.buf].buftype == '' and ft ~= '' and not ignored_languages[ft] then
        vim.notify_once(('treesitter: no parser for filetype "%s"'):format(ft), vim.log.levels.WARN)
      end
      return
    end

    local lang = vim.treesitter.language.get_lang(vim.bo[ev.buf].filetype)
    if lang and languages[lang] and languages[lang].indent then
      vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
  end,
})

vim.api.nvim_create_autocmd('PackChanged', {
  group = group,
  desc = 'Treesitter: rebuild parsers after plugin update',
  callback = function(ev)
    if ev.data.spec.name == 'nvim-treesitter' and ev.data.kind == 'update' then
      require('nvim-treesitter').update()
    end
  end,
})

local move = require 'nvim-treesitter-textobjects.move'
local function motion(key, capture, group, suffix)
  for prefix, direction in pairs { ['['] = 'previous', [']'] = 'next' } do
    local jump = move['goto_' .. direction .. (suffix or '_start')]
    vim.keymap.set({ 'n', 'x', 'o' }, prefix .. key, function()
      jump(capture, group or 'textobjects')
    end, {
      desc = direction
        .. ' '
        .. (type(capture) == 'table' and 'loop' or capture)
        .. (suffix == '_end' and ' end' or ''),
    })
  end
end

motion('f', '@function.outer')
motion('c', '@class.outer')
motion('o', { '@loop.inner', '@loop.outer' })
motion('s', '@local.scope', 'locals')
motion('z', '@fold', 'folds')
motion('M', '@function.outer', 'textobjects', '_end')
motion('C', '@class.outer', 'textobjects', '_end')
motion('i', '@conditional.outer', 'textobjects', '')
