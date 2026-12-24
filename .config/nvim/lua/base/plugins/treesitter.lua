return {
  'nvim-treesitter/nvim-treesitter',
  branch = 'main', -- Needs Neovim 0.12, the tree-sitter CLI and a C compiler.
  build = ':TSUpdate',
  lazy = false,
  config = function()
    local ts = require 'nvim-treesitter'
    if not ts.install then
      vim.notify('nvim-treesitter is still on its old branch: run :Lazy restore, then restart Neovim', vim.log.levels.WARN)
      return
    end
    local group = vim.api.nvim_create_augroup('treesitter-setup', { clear = true })

    -- Use Markdown highlighting for MDX until a dedicated parser is available.
    vim.treesitter.language.register('markdown', 'mdx')

    -- Blood is not in nvim-treesitter's own list, so register it here.
    vim.api.nvim_create_autocmd('User', {
      group = group,
      pattern = 'TSUpdate',
      callback = function()
        require('nvim-treesitter.parsers').blood = {
          install_info = {
            url = 'https://github.com/anomalyco/tree-sitter-blood',
            queries = 'queries',
          },
        }
      end,
    })

    ts.install {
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
    }

    local function start(buf, lang)
      if vim.api.nvim_buf_is_valid(buf) and pcall(vim.treesitter.start, buf, lang) then
        if vim.treesitter.query.get(lang, 'indents') then
          vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
      end
    end

    -- Turn on highlighting and indentation, installing missing parsers on demand.
    vim.api.nvim_create_autocmd('FileType', {
      group = group,
      callback = function(args)
        local lang = vim.treesitter.language.get_lang(args.match)
        if not lang then
          return
        end
        if vim.treesitter.language.add(lang) then
          start(args.buf, lang)
        elseif vim.bo[args.buf].buftype == '' and vim.tbl_contains(ts.get_available(), lang) then
          ts.install(lang):await(vim.schedule_wrap(function()
            start(args.buf, lang)
          end))
        end
      end,
    })
  end,
}
