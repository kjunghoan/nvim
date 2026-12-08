-- https://github.com/codethread/qmk.nvim
vim.pack.add({ "https://github.com/codethread/qmk.nvim" })
require("qmk").setup({
  name = "",
  variant = "zmk",
  layout = { "x" },
})
