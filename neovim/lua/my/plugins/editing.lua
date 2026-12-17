-- Stuff to check:
-- https://github.com/ziontee113/syntax-tree-surfer

return {
  {
    -- https://github.com/nvim-mini/mini.pairs
    'nvim-mini/mini.pairs',
    firenvim = true,
    event = 'VeryLazy',
    opts = {
      modes = { insert = true, command = false, terminal = true },
    },
  },
  {
    -- https://github.com/nvim-mini/mini.comment
    'nvim-mini/mini.comment',
    event = 'VeryLazy',
    opts = {
      options = {
        custom_commentstring = function()
          return require('ts_context_commentstring.internal').calculate_commentstring() or vim.bo.commentstring
        end,
      },
    },
  },
  {
    -- https://github.com/nvim-mini/mini.surround
    'nvim-mini/mini.surround',
    vscode = true,
  },
  {
    -- https://github.com/windwp/nvim-ts-autotag
    -- Automatically add closing tags for HTML and JSX
    'windwp/nvim-ts-autotag',
    firenvim = true,
    opts = {},
  },
  {
    -- https://github.com/lukas-reineke/indent-blankline.nvim
    'lukas-reineke/indent-blankline.nvim',
    config = function(plugin, opts)
      -- TODO: add keymap for :IndentBlanklineToggle
      require('ibl').setup({
        indent = {
          char = '▏',
        },
        scope = {
          enabled = true,
          char = '▏',
          -- show_start = false,
          highlight = 'Whitespace',
        },
        exclude = {
          buftypes = { 'terminal', 'nofile' },
          filetypes = {
            'help',
            'startify',
            'dashboard',
            'packer',
            'neogitstatus',
            'NvimTree',
            'Trouble',
          },
        },
      })
    end,
  },
}
