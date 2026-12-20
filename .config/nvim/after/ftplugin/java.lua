local opt = vim.opt_local -- for conciseness

-- tabs & indentation
opt.tabstop = 4
opt.shiftwidth = 4
opt.softtabstop = 4
opt.expandtab = true

local root_dir = vim.fs.root(0, { "gradlew", ".git", "mvnw" })

if not root_dir then
  return
end

local home = os.getenv("HOME")
local augroup = vim.api.nvim_create_augroup("JdtlsFormatting", {})

-- See `:help vim.lsp.start` for an overview of the supported `config` options.
local config = {
  name = "jdtls",

  -- `cmd` defines the executable to launch eclipse.jdt.ls.
  -- `jdtls` must be available in $PATH and you must have Python3.9 for this to work.
  --
  -- As alternative you could also avoid the `jdtls` wrapper and launch
  -- eclipse.jdt.ls via the `java` executable
  -- See: https://github.com/eclipse/eclipse.jdt.ls#running-from-the-command-line
  cmd = {
    vim.fn.stdpath("data") .. "/mason/bin/jdtls",
    "-data",
    vim.fn.stdpath("cache") .. "/jdtls/workspace/" .. vim.fn.fnamemodify(root_dir, ":p:h:t"),
  },

  cmd_env = {
    JAVA_HOME = home .. "/.sdkman/candidates/java/21.0.1-tem/",
  },

  -- `root_dir` must point to the root of your project.
  -- See `:help vim.fs.root`
  root_dir = root_dir,
  on_attach = function(_, bufnr)
    vim.api.nvim_clear_autocmds({ group = augroup, buffer = bufnr })
    vim.api.nvim_create_autocmd("BufWritePre", {
      group = augroup,
      buffer = bufnr,
      callback = function()
        vim.lsp.buf.format({
          filter = function(client)
            return client.name == "jdtls"
          end,
          bufnr = bufnr,
          timeout_ms = 10000,
        })
      end,
    })
  end,
  -- Here you can configure eclipse.jdt.ls specific settings
  -- See https://github.com/eclipse/eclipse.jdt.ls/wiki/Running-the-JAVA-LS-server-from-the-command-line#initialize-request
  -- for a list of options
  settings = {
    java = {
      configuration = {
        updateBuildConfiguration = "interactive",
        runtimes = {
          {
            name = "JavaSE-21",
            path = home .. "/.sdkman/candidates/java/21.0.1-tem/",
            default = true,
          },
        },
      },
      import = {
        gradle = {
          enabled = true,
          wrapper = {
            enabled = true,
          },
        },
      },
      format = {
        enabled = true,
        settings = {
          url = home .. "/.config/jdtls-format-rules.xml",
        },
      },
    },
  },

  -- This sets the `initializationOptions` sent to the language server
  -- If you plan on using additional eclipse.jdt.ls plugins like java-debug
  -- you'll need to set the `bundles`
  --
  -- See https://codeberg.org/mfussenegger/nvim-jdtls#java-debug-installation
  --
  -- If you don't plan on any eclipse.jdt.ls plugins you can remove this
  init_options = {
    bundles = {},
  },
}

require("jdtls").start_or_attach(config)
