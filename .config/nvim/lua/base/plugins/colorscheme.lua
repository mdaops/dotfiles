-- Colours come from the shared palette in the dotfiles repo: scripts/theme
-- writes lua/theme.lua, and Gruvbox draws the highlight groups from it.
-- Gruvbox is the base because its warm, low-contrast layout suits most
-- palettes; switching theme is `scripts/theme <name>`, then restart Neovim.
return {
  {
    'ellisonleao/gruvbox.nvim',
    lazy = false,
    priority = 1000,
    config = function()
      local theme = require 'theme'
      require('gruvbox').setup {
        terminal_colors = false, -- set from the palette below instead
        italic = {
          strings = true,
          emphasis = true,
          comments = true,
          operators = false,
          folds = true,
        },
        palette_overrides = theme.gruvbox,
        overrides = {
          CursorLineNr = { fg = theme.ui.accent, bold = true },
          Visual = { bg = theme.ui.selection_bg },
          FloatBorder = { fg = theme.ui.border },
          WinSeparator = { fg = theme.ui.border },
        },
      }
      vim.opt.background = theme.appearance
      vim.cmd.colorscheme 'gruvbox'
      for i, colour in ipairs(theme.ansi) do
        vim.g['terminal_color_' .. (i - 1)] = colour
      end
    end,
  },
}
