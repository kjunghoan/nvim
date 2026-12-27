vim.pack.add({
  gh("saghen/blink.download"),
  {
    src = gh("Ramilito/kubectl.nvim"),
    version = vim.version.range("2"),
  },
})
require("kubectl").setup({ namespace = "All" })

vim.keymap.set("n", "<leader>k", function()
  require("kubectl").toggle()
end, { desc = "Toggle Kubectl" })
