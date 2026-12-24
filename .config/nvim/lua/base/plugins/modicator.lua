return {
  'mawkler/modicator.nvim',
  dependencies = 'ellisonleao/gruvbox.nvim',
  init = function()
    vim.o.cursorline = true
    vim.o.number = true
    vim.o.termguicolors = true
  end,
  opts = {
    -- The statusline is flat, so its mode colour is the text, not the background.
    integration = { lualine = { highlight = 'fg' } },
  },
}
