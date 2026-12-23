local M = {}

local tracker = require("vpm.tracker")
local window = require("vpm.window")

local ns = vim.api.nvim_create_namespace("vpm")

local timer
local active = false

local ignored = {
  ["<ScrollWheelUp>"] = true,
  ["<ScrollWheelDown>"] = true,
  ["<ScrollWheelLeft>"] = true,
  ["<ScrollWheelRight>"] = true,
  ["<LeftMouse>"] = true,
  ["<RightMouse>"] = true,
  ["<MiddleMouse>"] = true,
  ["<LeftDrag>"] = true,
  ["<RightDrag>"] = true,
  ["<MiddleDrag>"] = true,
  ["<LeftRelease>"] = true,
  ["<RightRelease>"] = true,
  ["<MiddleRelease>"] = true,
  ["<BS>"] = true,
}

function M.toggle()
  if active then
    M.stop()
  end

  active = true
  window.open()

  timer = vim.uv.new_timer()
  timer:start(1000, 1000, function()
    vim.schedule(function()
      tracker.update_cps()
      window.update(tracker.get_burst_wpm())
    end)
  end)

  vim.on_key(function(_, typed)
    if ignored[vim.fn.keytrans(typed)] or typed == "" then
      return
    end

    tracker.on_char_typed()
    window.update(tracker.get_burst_wpm())
  end, ns)
end

function M.stop()
  if not active then
    return
  end

  active = false
  if timer then
    timer:stop()
    timer:close()
    timer = nil
  end

  window.close()
  tracker.clear()
end

return M
