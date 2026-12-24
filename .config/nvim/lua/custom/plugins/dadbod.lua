return {
  'tpope/vim-dadbod',
  {
    'kristijanhusak/vim-dadbod-completion',
    -- Loaded at startup, it pulls nvim-cmp in early enough that the path,
    -- buffer and snippet sources never register.
    ft = { 'sql', 'mysql', 'plsql' },
  },
  {
    'kristijanhusak/vim-dadbod-ui',
    init = function()
      -- vim-dadbod-ui reads these keys at startup and leaves E716 in v:errmsg
      -- when they are missing. They must be dictionaries: a plain {} becomes a
      -- list, which fails with E712.
      vim.g.db_ui_icons = { expanded = vim.empty_dict(), collapsed = vim.empty_dict() }
    end,
  },
}
