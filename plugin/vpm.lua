vim.api.nvim_create_user_command("VPM", function()
  require("vpm").toggle()
end, {})
