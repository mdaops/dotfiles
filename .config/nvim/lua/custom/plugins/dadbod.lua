return {
  'tpope/vim-dadbod',
  'kristijanhusak/vim-dadbod-completion',
  {
    'kristijanhusak/vim-dadbod-ui',
    init = function()
      -- vim-dadbod-ui reads these keys at startup and leaves E716 in v:errmsg
      -- when they are missing.
      vim.g.db_ui_icons = { expanded = {}, collapsed = {} }
    end,
  },
}
