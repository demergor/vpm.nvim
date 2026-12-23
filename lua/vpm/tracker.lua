local M = {}

local cps_idx = 1
local cps_accumulated = 0
local cps_last_sec = 0

local rolling_win_sz = 5
local cps_arr = {}

for i = 1, rolling_win_sz do
  cps_arr[i] = 0
end

local started_typing = 0

local function elapsed_secs()
  return (vim.uv.hrtime() - started_typing) / 1e9
end

function M.update_cps()
  cps_accumulated = cps_accumulated - cps_arr[cps_idx]
  cps_arr[cps_idx] = cps_last_sec
  cps_last_sec = 0
  cps_idx = cps_idx % rolling_win_sz + 1
end

function M.get_burst_wpm()
  local active_secs = math.max(math.min(elapsed_secs(), rolling_win_sz), 0.2)
  return (cps_accumulated / 5) / active_secs * 60
end

function M.on_char_typed()
  if cps_accumulated == 0 then
    started_typing = vim.uv.hrtime()
  end

  cps_last_sec = cps_last_sec + 1
  cps_accumulated = cps_accumulated + 1
end

function M.clear()
  for i = 1, #cps_arr do
    cps_arr[i] = 0
  end

  cps_accumulated = 0
  cps_last_sec = 0
  cps_idx = 1
end

return M
