return {
  'nvim-treesitter/nvim-treesitter',
  branch = 'master', -- The config below uses the master branch API.
  build = ':TSUpdate',
  lazy = false,
  config = function()
    -- Use Markdown highlighting for MDX until a dedicated parser is available.
    vim.treesitter.language.register('markdown', 'mdx')

    -- Blood is not in nvim-treesitter's own list. Its queries live in queries/blood/.
    require('nvim-treesitter.parsers').get_parser_configs().blood = {
      install_info = {
        url = 'https://github.com/anomalyco/tree-sitter-blood',
        files = { 'src/parser.c', 'src/scanner.c' },
        branch = 'main',
        generate_requires_npm = false,
        requires_generate_from_grammar = false,
      },
      filetype = 'blood',
    }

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
        'blood',
      },
      auto_install = true,
      highlight = { enable = true },
      indent = { enable = true },
    }
  end,
}
