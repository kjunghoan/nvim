vim.pack.add({
  gh("neogitorg/neogit"),
  gh("esmuellert/codediff.nvim"),
  gh("m00qek/baleia.nvim"),
})
require("neogit").setup({
  cmd = "Neogit",
})
vim.keymap.set("n", "<leader>gg", "<cmd>Neogit<cr>", { desc = "neogit" })
