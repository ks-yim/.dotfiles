-- import xcodebuild plugin safely
local xcodbuild_status, xcodebuild = pcall(require, "nvim-ts-autotag")
if xcodebuild_status then
  xcodebuild.setup()
end
