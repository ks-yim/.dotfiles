-- import cmp-nvim-lsp plugin safely
local cmp_nvim_lsp_status, cmp_nvim_lsp = pcall(require, "cmp_nvim_lsp")
if not cmp_nvim_lsp_status then
  return
end

-- used to enable autocompletion (assign to every lsp server config)
local capabilities = cmp_nvim_lsp.default_capabilities()

-- Change the Diagnostic symbols in the sign column (gutter)
-- (not in youtube nvim video)
vim.diagnostic.config({
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = " ",
      [vim.diagnostic.severity.WARN] = " ",
      [vim.diagnostic.severity.HINT] = "ﴞ ",
      [vim.diagnostic.severity.INFO] = " ",
    },
  },
})

-- configure html server
vim.lsp.config("html", {
  capabilities = capabilities,
})

-- configure typescript server with plugin
vim.lsp.config("ts_ls", {
  capabilities = capabilities,
})

-- configure css server
vim.lsp.config("cssls", {
  capabilities = capabilities,
})

-- configure tailwindcss server
vim.lsp.config("tailwindcss", {
  capabilities = capabilities,
})

-- configure emmet language server
vim.lsp.config("emmet_ls", {
  capabilities = capabilities,
  filetypes = { "html", "typescriptreact", "javascriptreact", "css", "sass", "scss", "less", "svelte" },
})

-- configure lua server (with special settings)
vim.lsp.config("lua_ls", {
  capabilities = capabilities,
  settings = { -- custom settings for lua
    Lua = {
      -- make the language server recognize "vim" global
      diagnostics = {
        globals = { "vim" },
      },
      workspace = {
        checkThirdParty = false,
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
vim.lsp.config("rust_analyzer", {
  capabilities = capabilities,
  diagnostics = {
    enable = true,
    experimental = {
      enable = true,
    },
  },
})

-- configure gopls server
vim.lsp.config("gopls", {
  capabilities = capabilities,
  settings = {
    gopls = {
      analyses = {
        unusedparams = true,
        ST1000 = false, -- package documentation comments
      },
      staticcheck = true,
    },
  },
})

-- configure cpp server
vim.lsp.config("clangd", {
  capabilities = vim.tbl_deep_extend("force", {}, capabilities, {
    offsetEncoding = { "utf-16" },
  }),
  root_dir = vim.fn.getcwd(),
  cmd = function(dispatchers, config)
    local cmd = {
      vim.fn.stdpath("data") .. "/mason/bin/clangd",
      "--background-index",
      "--clang-tidy",
      "--completion-style=detailed",
      "--fallback-style=llvm",
      "--header-insertion=iwyu",
      "--pch-storage=memory",
      "--query-driver=**",
      "--compile-commands-dir=" .. config.root_dir,
    }
    return vim.lsp.rpc.start(cmd, dispatchers, {
      cwd = config.root_dir,
    })
  end,
})

-- configure swift server
vim.lsp.config("sourcekit", {
  capabilities = vim.tbl_deep_extend("force", {}, capabilities, {
    workspace = {
      didChangeWatchedFiles = {
        dynamicRegistration = true,
      },
    },
    textDocument = {
      diagnostic = {
        dynamicRegistration = true,
        relatedDocumentSupport = true,
      },
    },
  }),
  filetypes = { "swift" },
})

vim.lsp.enable("sourcekit")

-- configure java, kotlin server
local intellij_lsp_status, intellij_lsp = pcall(require, "intellij-lsp")
if intellij_lsp_status then
  intellij_lsp.setup({
    -- EULA stands for End User License Agreement
    -- accept_eula = true,
  })
end
