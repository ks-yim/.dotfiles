local M = {}

local resize_actions = {
  ["h"] = "vertical resize -5",
  ["j"] = "resize -2",
  ["k"] = "resize +2",
  ["l"] = "vertical resize +5",
}

function M.enter_resize_mode()
  while true do
    vim.cmd("redraw")
    vim.api.nvim_echo({ { "-- RESIZE MODE (h j k l, Esc to exit) --", "ModeMsg" } }, false, {})

    local ok, key = pcall(vim.fn.getcharstr)
    if not ok then
      break
    end

    local cmd = resize_actions[key]
    if not cmd then
      break
    end

    vim.cmd(cmd)
  end
end

return M
