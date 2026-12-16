-- Stuff to check:
-- LspSaga: https://nvimdev.github.io/lspsaga
return {
  {
    -- https://github.com/neovim/nvim-lspconfig
    'neovim/nvim-lspconfig',
    dependencies = {
      'williamboman/mason.nvim',
      'williamboman/mason-lspconfig.nvim',
      -- https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim
      'WhoIsSethDaniel/mason-tool-installer.nvim',
    },
    config = function()
      require('my.lsp')
    end,
  },
  {
    -- https://github.com/mrjones2014/codesettings.nvim
    -- Merges project-local `.vscode/settings.json`, `codesettings.json` and `lspsettings.json`
    -- into LSP server settings (via the `before_init` hook in `my.lsp`).
    'mrjones2014/codesettings.nvim',
    -- The plugin lazy-loads its own parts.
    lazy = false,
    opts = {},
  },
  {
    -- https://github.com/folke/lazydev.nvim
    -- Configures lua_ls for editing the Neovim config and plugins.
    'folke/lazydev.nvim',
    ft = 'lua',
    cmd = 'LazyDev',
    opts = {
      library = {
        -- Load luvit types when the `vim.uv` word is found
        { path = '${3rd}/luv/library', words = { 'vim%.uv' } },
        { path = 'nvim-lspconfig', words = { 'lspconfig.settings' } },
      },
    },
  },
  {
    'nvimtools/none-ls.nvim',
    dependencies = { 'mason.nvim' },
    config = function(plugin, opts)
      local null_ls = require('null-ls')
      null_ls.setup({
        -- https://github.com/nvimtools/none-ls.nvim/blob/main/doc/BUILTINS.md#available-sources
        sources = {},
      })
    end,
  },
  {
    -- https://github.com/folke/trouble.nvim
    'folke/trouble.nvim',
    dependencies = {
      { 'nvim-tree/nvim-web-devicons' },
    },
    cmd = { 'Trouble' },
    init = function()
      local map = require('my.utils.keys').map
      map('n', '<leader>td', ':Trouble diagnostics toggle<CR>', {
        topic = 'lsp',
        desc = 'Toggle diagnostics window (trouble.nvim)',
      })
    end,
    config = function(plugin, opts)
      require('trouble').setup({})
    end,
  },
  {
    -- https://github.com/j-hui/fidget.nvim
    'j-hui/fidget.nvim',
    version = '^2',
    event = 'LspAttach',
    opts = {},
  },
}
