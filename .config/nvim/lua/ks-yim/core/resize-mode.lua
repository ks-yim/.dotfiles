local M = {}

local function resize_vertical(delta)
  local at_right_edge = vim.fn.winnr() == vim.fn.winnr("l")
  local at_left_edge = vim.fn.winnr() == vim.fn.winnr("h")

  if at_right_edge and at_left_edge then
    return
  end

  local amount = at_right_edge and -delta or delta
  local sign = amount > 0 and "+" or ""
  vim.cmd("vertical resize " .. sign .. amount)
end

local function resize_horizontal(delta)
  local at_top_edge = vim.fn.winnr() == vim.fn.winnr("k")
  local at_bottom_edge = vim.fn.winnr() == vim.fn.winnr("j")

  if at_top_edge and at_bottom_edge then
    return
  end

  local amount = at_bottom_edge and -delta or delta
  local sign = amount > 0 and "+" or ""
  vim.cmd("resize " .. sign .. amount)
end

local resize_actions = {
  ["h"] = function()
    resize_vertical(-5)
  end,
  ["j"] = function()
    resize_horizontal(2)
  end,
  ["k"] = function()
    resize_horizontal(-2)
  end,
  ["l"] = function()
    resize_vertical(5)
  end,
}

function M.enter_resize_mode()
  while true do
    vim.cmd("redraw")
    vim.api.nvim_echo({ { "-- RESIZE MODE (h j k l, Esc to exit) --", "ModeMsg" } }, false, {})

    local ok, key = pcall(vim.fn.getcharstr)
    if not ok then
      break
    end

    local resize_fn = resize_actions[key]
    if not resize_fn then
      break
    end

    resize_fn()
  end
  vim.api.nvim_echo({ { "", "ModeMsg" } }, false, {})
end

return M
