local M = {}

local WINDOW = 10
local MIN_SECS = 0.3

local cps_idx = 1
local cps_accumulated = 0
local cps_last_sec = 0

local cps_arr = {}

for i = 1, WINDOW do
  cps_arr[i] = 0
end

local started_typing = 0
local last_tick = vim.uv.hrtime()

local function elapsed_secs(delta)
  return (vim.uv.hrtime() - delta) / 1e9
end

function M.update_cps()
  cps_accumulated = cps_accumulated - cps_arr[cps_idx]
  cps_arr[cps_idx] = cps_last_sec
  cps_last_sec = 0
  cps_idx = cps_idx % WINDOW + 1
  last_tick = vim.uv.hrtime()
end

function M.get_burst_wpm()
  local covered = WINDOW + elapsed_secs(last_tick)
  local active_secs =
    math.max(math.min(elapsed_secs(started_typing), covered), MIN_SECS)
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
  last_tick = vim.uv.hrtime()
end

return M
