local M = {}

local width = 10
local height = 1
local margin = 1

local buf
local win

function M.open()
  if win and vim.api.nvim_win_is_valid(win) then
    return
  end

  buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "WPM: 0" })
  win = vim.api.nvim_open_win(buf, false, {
    relative = "editor",
    width = width,
    height = height,
    row = margin,
    col = vim.o.columns - width - margin,
    focusable = false,
    style = "minimal",
  })

  local normal = vim.api.nvim_get_hl(0, { name = "Normal" })
  vim.api.nvim_set_hl(0, "VPMNormal", {
    fg = normal.fg,
  })

  vim.api.nvim_set_hl(0, "VPMFast", {
    fg = "#ffca0a"
  })

  vim.api.nvim_set_hl(0, "VPMUltraFast", {
    fg = "#ff4b8e",
  })

  vim.bo[buf].syntax = ""
  vim.wo[win].number = false
  vim.wo[win].relativenumber = false
  vim.wo[win].signcolumn = "no"
end

function M.close()
  if win and vim.api.nvim_win_is_valid(win) then
    vim.api.nvim_win_close(win, true)
  end

  if buf and vim.api.nvim_buf_is_valid(buf) then
    vim.api.nvim_buf_delete(buf, { force = true })
  end

  win = nil
  buf = nil
end

function M.update(wpm)
  local cfg = vim.api.nvim_win_get_config(win)
  local new_wpm_disp = "WPM: " .. string.format("%.2f", wpm)
  local wpmlen = string.len(new_wpm_disp)

  vim.api.nvim_buf_set_lines(buf, 0, -1, false, { new_wpm_disp })
  local hl

  if wpm < 60 then
    hl = "VPMNormal"
  elseif wpm < 100 then
    hl = "VPMFast"
  else
    hl = "VPMUltraFast"
  end

  vim.wo[win].winhighlight = "Normal:" .. hl
    .. ",NormalFloat:" .. hl
    .. ",FloatBorder:" .. hl

  if cfg.width == wpmlen then
    return
  end

  cfg.width = wpmlen
  cfg.col = vim.o.columns - wpmlen - margin
  vim.api.nvim_win_set_config(win, cfg)
end

return M
