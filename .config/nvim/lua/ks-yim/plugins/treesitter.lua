-- import nvim-treesitter plugin safely
local status, treesitter = pcall(require, "nvim-treesitter")
if not status then
  return
end

treesitter.setup({
  install_dir = vim.fn.stdpath("data") .. "/site",
})

treesitter.install({
  "c",
  "cpp",
  "proto",
  "starlark",
  "json",
  "java",
  "javascript",
  "kotlin",
  "typescript",
  "tsx",
  "go",
  "yaml",
  "html",
  "css",
  "markdown",
  "markdown_inline",
  "swift",
  "sql",
  "graphql",
  "bash",
  "lua",
  "vim",
  "rust",
  "dockerfile",
  "gitignore",
})

-- enable treesitter highlighting & indentation when a parser is available
local indent_disabled = {
  "yaml",
  "cpp",
  "kotlin",
}

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("TreesitterSetup", {
    clear = true,
  }),
  callback = function(args)
    if pcall(vim.treesitter.start, args.buf) then
      if not vim.list_contains(indent_disabled, args.match) then
        vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
      end
    end
  end,
})
