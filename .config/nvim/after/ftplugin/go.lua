local opt = vim.opt_local -- for conciseness

-- tabs & indentation
opt.tabstop = 4
opt.shiftwidth = 4
opt.expandtab = false
opt.autoindent = true

vim.cmd([[
  augroup nomodifiable 
    autocmd!
    autocmd BufEnter **/libexec/**/*.go,**/go/pkg/mod/**/*.go setlocal nomodifiable 
  augroup end
]])
