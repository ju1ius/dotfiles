local Methods = vim.lsp.protocol.Methods

--- Diagnostic icons by severity.
local ICONS = {
  [vim.diagnostic.severity.ERROR] = '',
  [vim.diagnostic.severity.WARN] = '',
  [vim.diagnostic.severity.HINT] = '',
  [vim.diagnostic.severity.INFO] = '',
}

vim.diagnostic.config({
  -- show signs
  signs = {
    text = ICONS,
  },
  update_in_insert = true,
  underline = true,
  severity_sort = true,
  virtual_text = {
    --
    prefix = '',
    format = function(diag)
      local icon = ICONS[diag.severity]
      local message = vim.split(diag.message, '\n')[1]
      return string.format('%s %s ', icon, message)
    end,
  },
  float = {
    focusable = false,
    style = 'minimal',
    border = 'solid',
    source = 'if_many',
    header = '',
    -- Show severity icons as prefixes.
    prefix = function(diag)
      local level = vim.diagnostic.severity[diag.severity]
      local prefix = string.format(' %s ', ICONS[diag.severity])
      return prefix, 'diagnostic' .. level:gsub('^%l', string.upper)
    end,
  },
})

-- vim.lsp.handlers[Methods.textDocument_hover] = vim.lsp.with(vim.lsp.handlers.hover, {
--   border = 'solid',
-- })
--
-- vim.lsp.handlers[Methods.textDocument_signatureHelp] = vim.lsp.with(vim.lsp.handlers.signature_help, {
--   border = 'solid',
-- })
