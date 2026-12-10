-- https://github.com/mrcjkb/rustaceanvim
return {
  'mrcjkb/rustaceanvim',
  version = '^6',
  lazy = false,
  opts = {},
  config = function(_, opts)
    vim.g.rustaceanvim = vim.tbl_deep_extend('force', {}, opts)
  end,
}
