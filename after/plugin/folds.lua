vim.pack.add {
  'https://github.com/kevinhwang91/promise-async',
  'https://github.com/kevinhwang91/nvim-ufo',
}

local ufo = require 'ufo'
local use_treesitter = { yaml = true, org = true, markdown = true }

vim.o.foldlevel = 99
vim.o.foldenable = true

ufo.setup {
  provider_selector = function(_, ft)
    return { use_treesitter[ft] and 'treesitter' or 'lsp', 'indent' }
  end,
  fold_virt_text_handler = function(chunks, first, last, width, truncate)
    local suffix = (' 󰁂 %d '):format(last - first)
    local available = width - vim.fn.strdisplaywidth(suffix)
    local result = {}
    for _, chunk in ipairs(chunks) do
      if available <= 0 then
        break
      end
      local text = truncate(chunk[1], available)
      table.insert(result, { text, chunk[2] })
      available = available - vim.fn.strdisplaywidth(text)
      if text ~= chunk[1] then
        break
      end
    end
    table.insert(result, { suffix, 'MoreMsg' })
    return result
  end,
}

local function level(value)
  vim.b.ufo_foldlevel = math.max(value, 0)
  ufo.closeFoldsWith(vim.b.ufo_foldlevel)
end

local function map(key, action, desc)
  vim.keymap.set('n', key, action, { desc = desc })
end

map('zR', function()
  vim.b.ufo_foldlevel = nil
  ufo.openAllFolds()
end, 'Open all folds')
map('zM', function()
  vim.b.ufo_foldlevel = 0
  ufo.closeAllFolds()
end, 'Close all folds')
map('zm', function()
  level((vim.b.ufo_foldlevel or 0) - vim.v.count1)
end, 'Fold more')
map('zr', function()
  level((vim.b.ufo_foldlevel or 0) + vim.v.count1)
end, 'Fold less')
map('zS', function()
  level(vim.v.count)
end, 'Set fold level')
map('zK', function()
  if not ufo.peekFoldedLinesUnderCursor() then
    vim.lsp.buf.hover()
  end
end, 'Preview fold or hover')
