local opt = vim.opt_local -- for conciseness

-- tabs & indentation
opt.tabstop = 4
opt.shiftwidth = 4
opt.softtabstop = 4
opt.expandtab = true

local format_group = vim.api.nvim_create_augroup("JavaLspFormatting", { clear = false })
vim.api.nvim_clear_autocmds({ group = format_group, buffer = 0 })
vim.api.nvim_create_autocmd("BufWritePre", {
  group = format_group,
  buffer = 0,
  callback = function(args)
    vim.lsp.buf.format({
      bufnr = args.buf,
      filter = function(client)
        return client.name ~= "null-ls"
      end,
      timeout_ms = 10000,
    })
  end,
})

require("ks-yim.core.keymaps_ft_overrides").setup_jvm_keymaps()
