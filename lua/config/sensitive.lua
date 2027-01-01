local M = {}

-- Lua patterns match the absolute path, including the leading directory.
local patterns = {
  '/%.env$',
  '/%.env%.[^/]*$',
  '/%.envrc$',
  '/%.envrc%.[^/]*$',
  '/pass%.[^/]+/[^/]+%.txt$',
  '/passage%.[^/]+/[^/]+%.txt$',
  '/gopass[^/]*/secret$',
}
vim.list_extend(patterns, vim.g.extra_sensitive_patterns or {})

local function matches(path)
  for _, pattern in ipairs(patterns) do
    if path:match(pattern) then
      return true
    end
  end
  return false
end

function M.is_sensitive(buf)
  buf = buf or 0
  return vim.b[buf].sensitive == true or matches(vim.api.nvim_buf_get_name(buf))
end

local function protect(ev)
  local buf = ev.buf
  local path = vim.api.nvim_buf_get_name(buf)
  if path == '' or not (matches(path) or matches(vim.fn.resolve(path))) then
    return
  end
  vim.b[buf].sensitive = true
  local bo = vim.bo[buf]
  bo.swapfile = false
  bo.undofile = false
  bo.modeline = false
  bo.formatexpr = '0'
  bo.bufhidden = 'wipe'
  -- Registers and history are shared. Do not persist them on exit, even after switching buffers.
  vim.o.shada = ''
  vim.o.shadafile = 'NONE'
  vim.o.clipboard = ''
  vim.o.backup = false
  vim.o.writebackup = false
  for _, client in ipairs(vim.lsp.get_clients { bufnr = buf }) do
    vim.lsp.buf_detach_client(buf, client.id)
  end
end

function M.setup()
  vim.api.nvim_create_autocmd({ 'BufReadPre', 'BufNewFile', 'BufFilePost' }, {
    group = vim.api.nvim_create_augroup('my.sensitive', { clear = true }),
    callback = protect,
  })

  -- LspAttach is too late: didOpen can already contain the entire document.
  local start = vim.lsp.start
  vim.lsp.start = function(config, opts)
    if M.is_sensitive(opts and opts.bufnr) then
      return
    end
    return start(config, opts)
  end
end

return M
