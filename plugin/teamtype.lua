-- https://github.com/teamtype/teamtype-nvim
vim.pack.add({ gh("teamtype/teamtype-nvim") })

vim.keymap.set(
  "n",
  "<leader>mj",
  "<cmd>TeamtypeJumpToCursor<cr>",
  { desc = "Teamtype: jump to peer cursor" }
)
vim.keymap.set(
  "n",
  "<leader>mf",
  "<cmd>TeamtypeFollow<cr>",
  { desc = "Teamtype: follow peer cursor" }
)
