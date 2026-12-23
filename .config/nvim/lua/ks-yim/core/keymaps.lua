-- set leader key to space
vim.g.mapleader = " "

local keymap = vim.keymap -- for conciseness

---------------------
-- General Keymaps
---------------------

-- use jk to exit insert mode
-- keymap.set("i", "jk", "<ESC>")

-- clear search highlights
keymap.set("n", "<leader>nh", ":nohl<CR>")

-- delete single character without copying into register
keymap.set("n", "x", '"_x')

-- increment/decrement numbers
keymap.set("n", "<leader>+", "<C-a>") -- increment
keymap.set("n", "<leader>-", "<C-x>") -- decrement

-- window management
local resize_mode = require("ks-yim.core.resize-mode")
keymap.set("n", "<leader>sv", "<C-w>v") -- split window vertically
keymap.set("n", "<leader>sh", "<C-w>s") -- split window horizontally
keymap.set("n", "<leader>se", "<C-w>=") -- make split windows equal width & height
keymap.set("n", "<leader>sx", ":close<CR>") -- close current split window
keymap.set("n", "<leader>sr", resize_mode.enter_resize_mode) -- enter window resize mode

keymap.set("n", "<leader>to", ":tabnew<CR>") -- open new tab
keymap.set("n", "<leader>tx", ":tabclose<CR>") -- close current tab
keymap.set("n", "<leader>tn", ":tabn<CR>") --  go to next tab
keymap.set("n", "<leader>tp", ":tabp<CR>") --  go to previous tab

----------------------
-- Plugin Keybinds
----------------------

-- vim-maximizer
keymap.set("n", "<leader>sm", ":MaximizerToggle<CR>") -- toggle split window maximization

-- nvim-tree
keymap.set("n", "<leader>e", ":NvimTreeToggle<CR>") -- toggle file explorer
keymap.set("n", "<leader>E", ":NvimTreeFindFile<CR>") -- find file in the explorer

-- undotree
keymap.set("n", "<leader>u", ":UndotreeToggle<CR>") -- toggle undotree

-- telescope
keymap.set("n", "<leader>ff", "<cmd>Telescope find_files<cr>") -- find files within current working directory, respects .gitignore
keymap.set("n", "<leader>fs", "<cmd>Telescope live_grep<cr>") -- find string in current working directory as you type
keymap.set("n", "<leader>fc", "<cmd>Telescope grep_string<cr>") -- find string under cursor in current working directory
keymap.set("n", "<leader>fb", "<cmd>Telescope buffers<cr>") -- list open buffers in current neovim instance
keymap.set("n", "<leader>fh", "<cmd>Telescope help_tags<cr>") -- list available help tags

-- telescope git commands (not on youtube nvim video)
keymap.set("n", "<leader>gc", "<cmd>Telescope git_commits<cr>") -- list all git commits (use <cr> to checkout) ["gc" for git commits]
keymap.set("n", "<leader>gfc", "<cmd>Telescope git_bcommits<cr>") -- list git commits for current file/buffer (use <cr> to checkout) ["gfc" for git file commits]
keymap.set("n", "<leader>gb", "<cmd>Telescope git_branches<cr>") -- list git branches (use <cr> to checkout) ["gb" for git branch]
keymap.set("n", "<leader>gs", "<cmd>Telescope git_status<cr>") -- list current changes per file with diff preview ["gs" for git status]

-- restart lsp server (not on youtube nvim video)
keymap.set("n", "<leader>rs", ":LspRestart<CR>") -- mapping to restart lsp if necessary

local group = vim.api.nvim_create_augroup("lsp-key-bindings", { clear = true })
vim.api.nvim_create_autocmd("LspAttach", {
  group = group,
  callback = function(ev)
    local bufnr = ev.buf
    local client = vim.lsp.get_client_by_id(ev.data.client_id)

    if not client then
      return
    end

    local telescope_builtin_status, telescope_builtin = pcall(require, "telescope.builtin")
    if not telescope_builtin_status then
      return
    end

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
    keymap.set("n", "gy", function()
      telescope_builtin.lsp_type_definitions()
    end, opts) -- go to type definition
    keymap.set("n", "<leader>ci", function()
      telescope_builtin.lsp_incoming_calls()
    end, opts) -- see call hierarchy for incoming calls
    keymap.set("n", "<leader>co", function()
      telescope_builtin.lsp_outgoing_calls()
    end, opts) -- see call hierarchy for outgoing calls
    keymap.set("n", "<leader>o", function()
      telescope_builtin.lsp_document_symbols()
    end, opts) -- see outline on right hand side
    keymap.set("n", "<leader>ca", function()
      vim.lsp.buf.code_action()
    end, opts) -- see available code actions
    keymap.set("n", "<leader>ws", function()
      telescope_builtin.lsp_dynamic_workspace_symbols()
    end, opts)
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
      vim.diagnostic.jump({ count = -1 })
    end, opts) -- jump to previous diagnostic in buffer
    keymap.set("n", "]d", function()
      vim.diagnostic.jump({ count = 1 })
    end, opts) -- jump to next diagnostic in buffer
    keymap.set("n", "K", function()
      vim.lsp.buf.hover()
    end, opts) -- show documentation for what is under cursor
    keymap.set("n", "<leader>ih", function()
      vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = bufnr }), { bufnr = bufnr })
    end, opts) -- shows inferred types and parameter labels inline

    -- typescript specific keymaps (e.g. rename file and update imports)
    if client.name == "ts_ls" then
      keymap.set("n", "<leader>rf", ":TypescriptRenameFile<CR>", opts) -- rename file and update imports
      keymap.set("n", "<leader>oi", ":TypescriptOrganizeImports<CR>", opts) -- organize imports
      keymap.set("n", "<leader>ru", ":TypescriptRemoveUnused<CR>", opts) -- remove unused variables
    end
  end,
})
