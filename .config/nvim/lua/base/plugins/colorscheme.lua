-- Colours come from the shared palette in the dotfiles repo: scripts/theme
-- writes lua/theme.lua, and Gruvbox draws the highlight groups from it.
-- Gruvbox is the base because its warm, low-contrast layout suits most
-- palettes; switching theme is `scripts/theme <name>`, then restart Neovim.
local function highlights(theme)
  local ui = theme.ui
  local dim = theme.gruvbox.light4 -- secondary text that must stay readable
  local line = theme.gruvbox.dark4 -- float outlines
  local match = { fg = ui.accent, bold = true }
  local selected = { bg = ui.selection_bg }
  local title = { fg = ui.accent, bg = ui.background, bold = true }
  local border = { fg = line, bg = ui.background }

  local groups = {
    Comment = { fg = ui.comment, italic = true },
    LspInlayHint = { fg = ui.comment, bg = 'none' },
    CursorLineNr = { fg = ui.accent, bold = true },
    Visual = selected,
    WinSeparator = { fg = ui.border },

    -- Floats share the editor background, so only the outline separates them.
    NormalFloat = { fg = ui.foreground, bg = ui.background },
    FloatBorder = border,
    FloatTitle = title,
    FloatFooter = { fg = dim, bg = ui.background },
    Pmenu = { fg = ui.foreground, bg = ui.surface },
    PmenuSel = { fg = ui.selection_fg, bg = ui.selection_bg, bold = true },

    -- Gruvbox reverses these, which would invert lualine's colours.
    StatusLine = { fg = dim, bg = ui.background, reverse = false },
    StatusLineNC = { fg = ui.muted, bg = ui.background, reverse = false },

    -- Snacks links most secondary text to NonText, which is near-invisible here.
    SnacksPickerMatch = match,
    SnacksPickerPrompt = match,
    SnacksPickerDir = { fg = dim },
    SnacksPickerTotals = { fg = dim },
    SnacksPickerPathHidden = { fg = dim },
    SnacksPickerPathIgnored = { fg = ui.muted },
    SnacksPickerBufFlags = { fg = dim },
    SnacksPickerKeymapRhs = { fg = dim },
    SnacksPickerUnselected = { fg = ui.muted },
    SnacksPickerGitStatusUntracked = { fg = dim },
    SnacksPickerGitStatusIgnored = { fg = ui.muted },
    SnacksPickerRow = { fg = dim },
    SnacksPickerCol = { fg = ui.muted },
    SnacksPickerListCursorLine = selected,
    SnacksPickerPreviewCursorLine = selected,

    TelescopeNormal = { fg = ui.foreground, bg = ui.background },
    TelescopeBorder = border,
    TelescopePromptBorder = border,
    TelescopeResultsBorder = border,
    TelescopePreviewBorder = border,
    TelescopeTitle = title,
    TelescopeSelection = { fg = ui.selection_fg, bg = ui.selection_bg },
    TelescopeSelectionCaret = { fg = ui.accent, bg = ui.selection_bg },
    TelescopeMatching = match,
    TelescopePromptPrefix = match,
    TelescopePromptCounter = { fg = dim },
  }

  for severity, colour in pairs(theme.diagnostics) do
    local name = severity:sub(1, 1):upper() .. severity:sub(2)
    for _, prefix in ipairs { 'Diagnostic', 'DiagnosticSign', 'DiagnosticFloating', 'DiagnosticVirtualText' } do
      groups[prefix .. name] = { fg = colour }
    end
    groups['DiagnosticUnderline' .. name] = { undercurl = true, sp = colour }
  end

  return groups
end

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
        -- Under WSL, let Windows Terminal's transparency and wallpaper show through.
        transparent_mode = vim.fn.has 'wsl' == 1,
        overrides = highlights(theme),
      }
      vim.opt.background = theme.appearance
      vim.cmd.colorscheme 'gruvbox'
      for i, colour in ipairs(theme.ansi) do
        vim.g['terminal_color_' .. (i - 1)] = colour
      end
    end,
  },
}
