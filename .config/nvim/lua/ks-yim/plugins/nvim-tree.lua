-- import nvim-tree plugin safely
local setup, nvimtree = pcall(require, "nvim-tree")
if not setup then
  return
end

-- recommended settings from nvim-tree documentation
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

-- change color for arrows in tree to light blue
vim.cmd([[ highlight NvimTreeIndentMarker guifg=#3FC5FF ]])

-- configure nvim-tree
nvimtree.setup({
  -- change folder arrow icons
  renderer = {
    group_empty = true, -- collapse 1-child-folder-only directory into 1 line
    icons = {
      glyphs = {
        folder = {
          arrow_closed = "", -- arrow when folder is closed
          arrow_open = "", -- arrow when folder is open
        },
      },
    },
  },
  actions = {
    open_file = {
      -- disable window_picker for
      -- explorer to work well with
      -- window splits
      window_picker = {
        enable = false,
      },
    },
  },
  view = {
    adaptive_size = true,
  },
  -- 	git = {
  -- 		ignore = false,
  -- 	},
})

-- open nvim-tree on setup
local function open_nvim_tree(data)
  -- buffer is a [No Name]
  local no_name = data.file == "" and vim.bo[data.buf].buftype == ""

  -- buffer is a directory
  local directory = vim.fn.isdirectory(data.file) == 1

  if not no_name and not directory then
    return
  end

  -- change to the directory
  if directory then
    vim.cmd.cd(data.file)
  end

  -- open the tree
  require("nvim-tree.api").tree.open()
end

-- close nvim-tree automatically when all buffers are closed
local function close_nvim_tree_upon_all_windows_closed()
  local function is_any_modified_buffer_open(buffers)
    for _, v in pairs(buffers) do
      if v.name:match("NvimTree_") == nil then
        return true
      end
    end

    return false
  end

  if
    #vim.api.nvim_list_wins() == 1
    and vim.api.nvim_buf_get_name(0):match("NvimTree_") ~= nil
    and is_any_modified_buffer_open(vim.fn.getbufinfo({ bufmodified = 1 })) == false
  then
    vim.cmd("quit")
  end
end

vim.api.nvim_create_autocmd({ "VimEnter" }, { callback = open_nvim_tree })
vim.api.nvim_create_autocmd({ "BufEnter" }, { callback = close_nvim_tree_upon_all_windows_closed, nested = true })
