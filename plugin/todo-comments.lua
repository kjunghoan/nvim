-- https://github.com/folke/todo-comments.nvim
vim.pack.add({
  gh("nvim-lua/plenary.nvim"),
  gh("folke/todo-comments.nvim"),
})

require("todo-comments").setup({})
