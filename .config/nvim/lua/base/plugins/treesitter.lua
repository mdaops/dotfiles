return {
  'nvim-treesitter/nvim-treesitter',
  branch = 'master', -- The config below uses the master branch API.
  build = ':TSUpdate',
  lazy = false,
  config = function()
    -- Use Markdown highlighting for MDX until a dedicated parser is available.
    vim.treesitter.language.register('markdown', 'mdx')

    require('nvim-treesitter.configs').setup {
      ensure_installed = {
        'bash',
        'c',
        'html',
        'lua',
        'markdown',
        'markdown_inline',
        'proto',
        'go',
        'gomod',
        'gowork',
        'gosum',
        'terraform',
        'hcl',
        'zig',
        'svelte',
        'sql',
        'wit',
      },
      auto_install = true,
      highlight = { enable = true },
      indent = { enable = true },
    }
  end,
}
