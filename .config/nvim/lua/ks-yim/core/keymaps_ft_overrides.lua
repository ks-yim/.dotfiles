local M = {}

local keymap_group = vim.api.nvim_create_augroup("JvmLspKeymaps", { clear = false })

-- telescope struggles to navigate to/from virtual uris (e.g. jar://, jrt://)
-- so we use native lsp navigation commands, which are fixed by intellij-lsp.
local function set_keymaps(bufnr)
  local opts = {
    noremap = true,
    silent = true,
    buffer = bufnr,
  }

  vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
  vim.keymap.set("n", "gy", vim.lsp.buf.type_definition, opts)
end

function M.setup_jvm_keymaps(bufnr)
  bufnr = bufnr or vim.api.nvim_get_current_buf()
  set_keymaps(bufnr)

  vim.api.nvim_clear_autocmds({ group = keymap_group, buffer = bufnr })
  vim.api.nvim_create_autocmd("LspAttach", {
    group = keymap_group,
    buffer = bufnr,
    callback = function(args)
      set_keymaps(args.buf)
    end,
  })
end

return M
