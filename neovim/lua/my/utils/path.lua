local M = {}

--- Sources a file located in the config directory.
---@param path string Path relative to the config directory
function M.source(path)
  vim.cmd('source ' .. M.config(path))
end

--- Returns the absolute path of a file located in the config directory.
---@param path string Path relative to the config directory
---@return string
function M.config(path)
  return vim.fs.joinpath(vim.fn.stdpath('config'), path)
end

return M
