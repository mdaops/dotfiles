-- Off: the Supermaven service is shut down and loading the plugin fails
-- with "Payment required / DEPLOYMENT_DISABLED".
return {
  'supermaven-inc/supermaven-nvim',
  enabled = false,
  config = function()
    require('supermaven-nvim').setup {}
  end,
}
