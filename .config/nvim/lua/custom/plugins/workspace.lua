-- Only workspaces whose folder exists on this machine are registered.
local candidates = {
  { name = 'dotfiles', path = '~/src/dotfiles/.config', keymap = { '<leader>wd' }, { desc = 'dotfiles' } },
  { name = 'dotfiles', path = '~/dotfiles/.config', keymap = { '<leader>wd' }, { desc = 'dotfiles' } },
  { name = 'oxlev', path = '~/src/oxlev', keymap = { '<leader>wo' }, { desc = 'Oxlev' } },
  { name = 'me', path = '~/gh/personal/', keymap = { '<leader>wm' }, { desc = 'me' } },
  { name = 'platform', path = '~/gh/gbg/platform', keymap = { '<leader>wp' }, { desc = 'loqate platform' } },
  { name = 'gbg', path = '~/gh/gbg/', keymap = { '<leader>wg' }, { desc = '' } },
}

return {
  'sanathks/workspace.nvim',
  dependencies = { 'nvim-telescope/telescope.nvim' },
  config = function()
    local workspaces, seen = {}, {}
    for _, workspace in ipairs(candidates) do
      if not seen[workspace.name] and vim.fn.isdirectory(vim.fn.expand(workspace.path)) == 1 then
        seen[workspace.name] = true
        table.insert(workspaces, workspace)
      end
    end
    require('workspace').setup { workspaces = workspaces }
  end,
}
