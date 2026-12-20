-- import null-ls plugin safely
local null_ls_status, null_ls = pcall(require, "null-ls")
if not null_ls_status then
  return
end

-- import null-ls.helpers safely
local h_status, h = pcall(require, "null-ls.helpers")
if not h_status then
  return
end

-- import null-ls.methods safely
local method_status, method = pcall(require, "null-ls.methods")
if not method_status then
  return
end

-- for conciseness
local formatting = null_ls.builtins.formatting -- to setup formatters
local diagnostics = null_ls.builtins.diagnostics -- to setup linters

-- to setup format on save
local augroup = vim.api.nvim_create_augroup("LspFormatting", {})

-- configure custom null-ls sources
local rustfmt = h.make_builtin({ -- rust formatter
  name = "rustfmt",
  method = method.internal.FORMATTING,
  filetypes = { "rust" },
  generator_opts = {
    command = "rustfmt",
    args = { "--emit=stdout" },
    to_stdin = true,
  },
  factory = h.formatter_factory,
})

local eslint_d = require("none-ls.diagnostics.eslint_d").with({ -- js/ts linter
  -- only enable eslint if root has .eslintrc.js (not in youtube nvim video)
  condition = function(utils)
    return utils.root_has_file(".eslintrc.js") -- change file extension if you use something else
  end,
})

-- configure null_ls
null_ls.setup({
  -- setup formatters & linters
  sources = {
    --  to disable file types use
    --  "formatting.prettier.with({disabled_filetypes = {}})" (see null-ls docs)
    formatting.prettier.with({ disabled_filetypes = { "yaml" } }), -- js/ts formatter
    formatting.stylua, -- lua formatter
    formatting.yamlfmt, -- yaml formatter
    formatting.gofmt, -- go formatter
    formatting.ktlint, -- kotlin formatter
    formatting.clang_format.with({ disabled_filetypes = { "java" } }), -- clang formatter
    formatting.swift_format.with({
      command = "xcrun",
      args = {
        "swift-format",
        "--assume-filename",
        "$FILENAME",
        "-",
      },
    }),
    rustfmt, -- rust formatter
    eslint_d, -- js/ts linter
  },
  -- configure format on save
  on_attach = function(current_client, bufnr)
    if current_client:supports_method("textDocument/formatting") then
      vim.api.nvim_clear_autocmds({ group = augroup, buffer = bufnr })
      vim.api.nvim_create_autocmd("BufWritePre", {
        group = augroup,
        buffer = bufnr,
        callback = function()
          vim.lsp.buf.format({
            filter = function(client)
              --  only use null-ls for formatting instead of lsp server
              return client.name == "null-ls"
            end,
            bufnr = bufnr,
            timeout_ms = 10000,
          })
        end,
      })
    end
  end,
})
