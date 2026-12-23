local M = {}

local cps_idx = 1
local cps_arr = { 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }
local cps_last_10_secs = 0
local cps_last_sec = 0

local started_typing = 0

local function elapsed()
  return (vim.uv.hrtime() - started_typing) / 1e9
end

function M.update_cps()
  cps_last_10_secs = cps_last_10_secs - cps_arr[cps_idx]
  cps_arr[cps_idx] = cps_last_sec
  cps_last_sec = 0
  cps_idx = cps_idx % #cps_arr + 1
end

function M.get_burst_wpm()
  local active_secs = math.max(math.min(elapsed(), 10), 0.2)
  return (cps_last_10_secs / 5) / active_secs * 60
end

function M.on_char_typed()
  if cps_last_10_secs == 0 then
    started_typing = vim.uv.hrtime()
  end

  cps_last_sec = cps_last_sec + 1
  cps_last_10_secs = cps_last_10_secs + 1
end

function M.clear()
  cps_arr = { 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }
  cps_last_10_secs = 0
  cps_last_sec = 0
  cps_idx = 1
end

return M
