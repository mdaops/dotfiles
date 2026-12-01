return {
  'mawkler/modicator.nvim',
  dependencies = 'ellisonleao/gruvbox.nvim',
  init = function()
    vim.o.cursorline = false
    vim.o.number = true
    vim.o.termguicolors = true
  end,
  opts = {},
}
