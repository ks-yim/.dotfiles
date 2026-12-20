-- import ts-autotag plugin safely
local autotag_status, autotag = pcall(require, "nvim-ts-autotag")
if autotag_status then
  autotag.setup()
end
