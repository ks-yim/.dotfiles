-- import xcodebuild plugin safely
local xcodebuild_status, xcodebuild = pcall(require, "xcodebuild")
if not xcodebuild_status then
  return
end

xcodebuild.setup()

vim.keymap.set("n", "<leader>X", "<cmd>XcodebuildPicker<cr>", { desc = "Show Xcodebuild Actions" })
