local opt = vim.opt_local

opt.tabstop = 4
opt.shiftwidth = 4
opt.softtabstop = 4
opt.expandtab = true

require("ks-yim.core.keymaps_ft_overrides").setup_jvm_keymaps()
