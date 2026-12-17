return {
  'nvim-lualine/lualine.nvim',
  dependencies = { 'nvim-tree/nvim-web-devicons' },
  opts = function()
    -- Colours come from the shared palette, see base/plugins/colorscheme.lua.
    local theme = require 'theme'
    local ui = theme.ui
    local dim = { fg = theme.gruvbox.light4, bg = ui.background }
    local text = { fg = ui.foreground, bg = ui.background }
    local inactive = { fg = ui.muted, bg = ui.background }

    -- Flat bar: only the mode name changes colour.
    local function mode(colour)
      return {
        a = { fg = colour, bg = ui.background, gui = 'bold' },
        b = dim,
        c = text,
        x = dim,
        y = dim,
        z = dim,
      }
    end

    return {
      options = {
        theme = {
          normal = mode(ui.accent),
          insert = mode(ui.ok),
          visual = mode(ui.accent_alt),
          replace = mode(ui.error),
          command = mode(ui.foreground),
          inactive = { a = inactive, b = inactive, c = inactive },
        },
        section_separators = '',
        component_separators = '',
        globalstatus = true,
      },
      sections = {
        lualine_a = { { 'mode', fmt = string.lower } },
        lualine_b = { 'branch' },
        lualine_c = { { 'filename', path = 1, symbols = { modified = '●', readonly = '' } } },
        lualine_x = { 'diagnostics', 'diff' },
        lualine_y = { { 'filetype', icons_enabled = false } },
        lualine_z = { 'location' },
      },
    }
  end,
}
