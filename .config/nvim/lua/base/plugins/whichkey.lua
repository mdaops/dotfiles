return {
  'folke/which-key.nvim',
  event = 'VeryLazy',
  config = function()
    require('which-key').setup()
    require('which-key').add {
      { '<leader>c', group = '[C]ode' },
      { '<leader>d', group = '[D]ocument' },
      { '<leader>r', group = '[R]ename' },
      { '<leader>s', group = '[S]earch' },
      { '<leader>w', group = '[W]orkspace' },
      { '<leader>g', group = '[G]it' },
      { '<leader>n', group = '[N]eo' },
      { '<leader>f', group = '[F]iletree' },
      { '<leader>t', group = '[T]ests' },
    }
  end,
}
