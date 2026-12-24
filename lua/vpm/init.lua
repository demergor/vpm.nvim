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
  ["<2-LeftMouse>"] = true,
  ["<3-LeftMouse>"] = true,
  ["<4-LeftMouse>"] = true,

  ["<2-LeftRelease>"] = true,
  ["<3-LeftRelease>"] = true,
  ["<4-LeftRelease>"] = true,

  ["<RightMouse>"] = true,
  ["<2-RightMouse>"] = true,
  ["<3-RightMouse>"] = true,
  ["<4-RightMouse>"] = true,

  ["<2-RightRelease>"] = true,
  ["<3-RightRelease>"] = true,
  ["<4-RightRelease>"] = true,

  ["<MiddleMouse>"] = true,
  ["<2-MiddleMouse>"] = true,
  ["<3-MiddleMouse>"] = true,
  ["<4-MiddleMouse>"] = true,

  ["<2-MiddleRelease>"] = true,
  ["<3-MiddleRelease>"] = true,
  ["<4-MiddleRelease>"] = true,

  ["<LeftDrag>"] = true,
  ["<RightDrag>"] = true,
  ["<MiddleDrag>"] = true,

  ["<LeftRelease>"] = true,
  ["<RightRelease>"] = true,
  ["<MiddleRelease>"] = true,

  ["<MouseMove>"] = true,
  ["<BS>"] = true,
}

function M.toggle()
  if active then
    M.stop()
    return
  end

  active = true
  window.open()
  window.update(tracker.get_burst_wpm())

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

    for _ in pairs(vim.fn.split(typed, [[\zs]])) do
      tracker.on_char_typed()
      window.update(tracker.get_burst_wpm())
    end
  end, ns)
end

function M.stop()
  if not active then
    return
  end

  active = false
  vim.on_key(nil, ns)

  if timer then
    timer:stop()
    timer:close()
    timer = nil
  end

  window.close()
  tracker.clear()
end

return M
