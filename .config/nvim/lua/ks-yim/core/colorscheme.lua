-- set colorscheme to nightfly with protected call
-- in case it isn't installed
local status, _ = pcall(vim.cmd, "colorscheme rose-pine-moon")
if not status then
  print("Colorscheme not found!") -- print error if colorscheme not installed
  return
end

vim.api.nvim_set_hl(0, "Normal", { bg = "none" }) -- makes the background transparent
vim.api.nvim_set_hl(0, "NormalNC", { bg = "none" }) -- makes non-active pane transparent
vim.api.nvim_set_hl(0, "TelescopeNormal", { bg = "none" }) -- makes telescope floating pane transparent
vim.api.nvim_set_hl(0, "TelescopeBorder", { bg = "none" }) -- makes telescope floating pane border transparent

-- makes sign columns tranparent
-- used vim.cmd as vim.api.nvim_set_hl didn't work
vim.cmd("hi SignColumn guibg=NONE")
vim.cmd("hi GitSignsAdd guibg=NONE")
vim.cmd("hi GitSignsDelete guibg=NONE")
vim.cmd("hi GitSignsChange guibg=NONE")
