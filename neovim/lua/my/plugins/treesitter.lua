return {
  {
    -- https://github.com/nvim-treesitter/nvim-treesitter
    'nvim-treesitter/nvim-treesitter',
    branch = 'main',
    -- nvim-treesitter does not support lazy-loading
    lazy = false,
    vscode = true,
    firenvim = true,
    dependencies = {
      {
        -- https://github.com/nvim-treesitter/nvim-treesitter-textobjects
        'nvim-treesitter/nvim-treesitter-textobjects',
        branch = 'main',
        vscode = true,
        firenvim = true,
      },
      {
        -- https://github.com/nvim-treesitter/nvim-treesitter-context
        'nvim-treesitter/nvim-treesitter-context',
        opts = { mode = 'cursor', max_lines = 3 },
      },
    },
    build = ':TSUpdate',
    config = function(plugin, opts)
      local K = require('my.utils.keys')

      -- Incremental selection is built into Neovim, document it.
      K.map({ 'x', 'o' }, 'an', nil, {
        topic = 'select',
        desc = 'Select parent (outer) treesitter node. Use `van` to start a selection from normal mode.',
      })
      K.map({ 'x', 'o' }, 'in', nil, {
        topic = 'select',
        desc = 'Select child (inner) treesitter node',
      })
      K.map('x', ']n', nil, {
        topic = 'select',
        desc = 'Select next treesitter node',
      })
      K.map('x', '[n', nil, {
        topic = 'select',
        desc = 'Select previous treesitter node',
      })

      -- No-op for parsers that are already installed.
      -- stylua: ignore
      require('nvim-treesitter').install({
        'bash', 'c', 'cmake', 'comment', 'cpp',
        'dockerfile', 'glsl', 'go', 'graphql',
        'html', 'http', 'java',
        'javascript', 'jsdoc', 'json', 'json5',
        'lua', 'make', 'markdown', 'markdown_inline',
        'ninja', 'perl', 'php', 'python',
        'regex', 'rst', 'ruby', 'rust',
        'scss', 'supercollider', 'svelte', 'toml', 'tsx', 'typescript',
        'vim', 'vue', 'yaml', 'zig',
      })

      vim.api.nvim_create_autocmd('FileType', {
        group = vim.api.nvim_create_augroup('ju1ius/treesitter', {}),
        desc = 'Enable treesitter highlighting and indentation',
        callback = function(args)
          local lang = vim.treesitter.language.get_lang(args.match)
          if not lang or not vim.treesitter.language.add(lang) then
            return
          end
          if not vim.g.vscode then
            vim.treesitter.start(args.buf, lang)
          end
          if lang ~= 'yaml' then
            vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          end
        end,
      })

      -- https://github.com/nvim-treesitter/nvim-treesitter-textobjects
      require('nvim-treesitter-textobjects').setup({
        select = {
          -- Automatically jump forward to textobj, similar to targets.vim
          lookahead = true,
        },
      })
      local select = require('nvim-treesitter-textobjects.select')
      -- You can use the capture groups defined in textobjects.scm
      for lhs, textobject in pairs({
        ['af'] = { '@function.outer', 'Select around function' },
        ['if'] = { '@function.inner', 'Select inside function' },
        ['ac'] = { '@class.outer', 'Select around class' },
        ['ic'] = { '@class.inner', 'Select inside class' },
      }) do
        K.map({ 'x', 'o' }, lhs, nil, {
          topic = 'select',
          desc = textobject[2],
          callback = function()
            select.select_textobject(textobject[1], 'textobjects')
          end,
        })
      end

      -- set foldmethod to expression
      vim.opt.foldmethod = 'expr'
      -- start with folds open by default
      vim.opt.foldlevelstart = 99
      vim.opt.foldtext = ''
      vim.opt.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
    end,
  },
  {
    -- https://github.com/JoosepAlviste/nvim-ts-context-commentstring,
    'JoosepAlviste/nvim-ts-context-commentstring',
    opts = { enable_autocmd = false },
  },
}
