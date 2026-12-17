-- https://github.com/folke/lazy.nvim
-- `:h lazy.nvim.txt`

local lazypath = vim.fn.stdpath('data') .. '/lazy/lazy.nvim'
if not vim.uv.fs_stat(lazypath) then
  vim.fn.system({
    'git',
    'clone',
    '--filter=blob:none',
    'https://github.com/folke/lazy.nvim.git',
    '--branch=stable', -- latest stable release
    lazypath,
  })
end

vim.opt.rtp:prepend(lazypath)

require('lazy').setup({
  spec = {
    { import = 'my.plugins' },
    { import = 'my.plugins.lang' },
  },
  defaults = {
    cond = function(plugin, opts)
      if vim.g.vscode then
        return plugin.vscode == true
      end
      if vim.g.started_by_firenvim then
        return plugin.firenvim == true
      end
      return true
    end,
  },
  checker = {
    enabled = not vim.g.vscode,
    frequency = 3600 * 4,
    -- Pending updates are shown in the statusline instead.
    notify = false,
  },
  change_detection = {
    enabled = not vim.g.vscode,
  },
  install = {
    colorscheme = { 'onedark', 'habamax' },
  },
  rocks = {
    enabled = false,
  },
  performance = {
    rtp = {
      -- lazy.nvim picks `<prefix>/lib64/nvim` whenever `<prefix>/lib64` exists,
      -- which drops the bundled parsers on Debian (`/usr/lib64` only holds the dynamic loader).
      -- see https://github.com/folke/lazy.nvim/issues/2177
      paths = { vim.fn.fnamemodify(vim.v.progpath, ':p:h:h') .. '/lib/nvim' },
    },
  },
})

require('my.utils.keys').register_lazy_keys()
