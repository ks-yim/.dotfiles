-- import lspconfig plugin safely
local lspconfig_status, lspconfig = pcall(require, "lspconfig")
if not lspconfig_status then
  return
end

-- import cmp-nvim-lsp plugin safely
local cmp_nvim_lsp_status, cmp_nvim_lsp = pcall(require, "cmp_nvim_lsp")
if not cmp_nvim_lsp_status then
  return
end

-- import telescope.builtin safely
local telescope_builtin_status, telescope_builtin = pcall(require, "telescope.builtin")
if not telescope_builtin_status then
  return
end

-- import lspconfig.util safely
local util_status, util = pcall(require, "lspconfig.util")
if not util_status then
  return
end

local keymap = vim.keymap -- for conciseness

-- enable keybinds only for when lsp server available
local on_attach = function(client, bufnr)
  -- keybind options
  local opts = { noremap = true, silent = true, buffer = bufnr }

  -- set keybinds
  keymap.set("n", "gf", function()
    telescope_builtin.lsp_references({ show_line = false })
  end, opts) -- show definition, references
  keymap.set("n", "gD", function()
    vim.lsp.buf.declaration()
  end, opts) -- got to declaration
  keymap.set("n", "gd", function()
    telescope_builtin.lsp_definitions({ show_line = false })
  end, opts) -- see definition and make edits in window
  keymap.set("n", "gi", function()
    telescope_builtin.lsp_implementations({ show_line = false })
  end, opts) -- go to implementation
  keymap.set("n", "<leader>ca", function()
    vim.lsp.buf.code_action()
  end, opts) -- see available code actions
  keymap.set("n", "<leader>rn", function()
    vim.lsp.buf.rename()
  end, opts) -- smart rename
  keymap.set("n", "<leader>D", function()
    vim.diagnostic.open_float(0, { scope = "line" })
  end, opts) -- show diagnostics for line
  keymap.set("n", "<leader>d", function()
    vim.diagnostic.open_float(0, { scope = "cursor" })
  end, opts)
  keymap.set("n", "[d", function()
    vim.diagnostic.goto_prev()
  end, opts) -- jump to previous diagnostic in buffer
  keymap.set("n", "]d", function()
    vim.diagnostic.goto_next()
  end, opts) -- jump to next diagnostic in buffer
  keymap.set("n", "K", function()
    vim.lsp.buf.hover()
  end, opts) -- show documentation for what is under cursor
  keymap.set("n", "<leader>o", "<cmd>LSoutlineToggle<CR>", opts) -- see outline on right hand side

  -- typescript specific keymaps (e.g. rename file and update imports)
  if client.name == "ts_ls" then
    keymap.set("n", "<leader>rf", ":TypescriptRenameFile<CR>") -- rename file and update imports
    keymap.set("n", "<leader>oi", ":TypescriptOrganizeImports<CR>") -- organize imports (not in youtube nvim video)
    keymap.set("n", "<leader>ru", ":TypescriptRemoveUnused<CR>") -- remove unused variables (not in youtube nvim video)
  end
end

-- used to enable autocompletion (assign to every lsp server config)
local capabilities = cmp_nvim_lsp.default_capabilities()

-- Change the Diagnostic symbols in the sign column (gutter)
-- (not in youtube nvim video)
local signs = { Error = " ", Warn = " ", Hint = "ﴞ ", Info = " " }
for type, icon in pairs(signs) do
  local hl = "DiagnosticSign" .. type
  vim.fn.sign_define(hl, { text = icon, texthl = hl, numhl = "" })
end

-- configure html server
lspconfig["html"].setup({
  capabilities = capabilities,
  on_attach = on_attach,
})

-- configure typescript server with plugin
lspconfig["ts_ls"].setup({
  capabilities = capabilities,
  on_attach = on_attach,
})

-- configure css server
lspconfig["cssls"].setup({
  capabilities = capabilities,
  on_attach = on_attach,
})

-- configure tailwindcss server
lspconfig["tailwindcss"].setup({
  capabilities = capabilities,
  on_attach = on_attach,
})

-- configure emmet language server
lspconfig["emmet_ls"].setup({
  capabilities = capabilities,
  on_attach = on_attach,
  filetypes = { "html", "typescriptreact", "javascriptreact", "css", "sass", "scss", "less", "svelte" },
})

-- configure lua server (with special settings)
lspconfig["lua_ls"].setup({
  capabilities = capabilities,
  on_attach = on_attach,
  settings = { -- custom settings for lua
    Lua = {
      -- make the language server recognize "vim" global
      diagnostics = {
        globals = { "vim" },
      },
      workspace = {
        -- make language server aware of runtime files
        library = {
          [vim.fn.expand("$VIMRUNTIME/lua")] = true,
          [vim.fn.stdpath("config") .. "/lua"] = true,
        },
      },
    },
  },
})

-- configure rust_analyzer server
lspconfig["rust_analyzer"].setup({
  capabilities = capabilities,
  on_attach = on_attach,
  diagnostics = {
    enable = true,
    experimental = {
      enable = true,
    },
  },
})

-- configure jdtls server
lspconfig["jdtls"].setup({
  capabilities = capabilities,
  on_attach = on_attach,
  settings = {
    java = {
      configuration = {
        runtimes = {
          {
            name = "JavaSE-17",
            path = "/Users/ks-yim/.sdkman/candidates/java/17.0.5-tem/",
          },
          {
            name = "JavaSE-11",
            path = "/Users/ks-yim/.sdkman/candidates/java/11.0.17-tem/",
          },
          {
            name = "JavaSE-1.8",
            path = "/Users/ks-yim/.sdkman/candidates/java/8.0.382-amzn/",
          },
        },
      },
    },
  },
})

-- configure gopls server
lspconfig["gopls"].setup({
  capabilities = capabilities,
  on_attach = on_attach,
  settings = {
    gopls = {
      analyses = {
        unusedparams = true,
      },
      staticcheck = true,
    },
  },
})

-- configure cpp server
lspconfig["clangd"].setup({
  capabilities = capabilities,
  on_attach = on_attach,
  cmd = {
    "clangd",
    "--background-index",
    "--clang-tidy",
    "--completion-style=detailed",
    "--header-insertion=iwyu",
    "--pch-storage=memory",
    "--query-driver=**",
  },
  root_dir = function(fname)
    local f_realpath = vim.uv.fs_realpath(fname) or fname

    -- Project root
    local root = util.root_pattern("compile_commands.json")(f_realpath)
    if root then
      return root
    end

    -- Bazel external real path
    --   when: <output_base>/external/<repo>/...
    --   find: <output_base>/execroot/<workspace>/compile_commands.json
    local external = f_realpath:match("^(.*)/external/[^/]+/")
    if external then
      local execroot = external .. "/execroot"
      local matches = vim.fn.glob(execroot .. "/*/compile_commands.json", false, true)
      if #matches > 0 then
        return vim.fs.dirname(matches[1])
      end
    end

    return nil
  end,
})
