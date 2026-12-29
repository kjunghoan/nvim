vim.pack.add({ gh("folke/which-key.nvim") })
require("which-key").setup({})

require("which-key").add({
  -- { "<leader>", group = ""},
  { "<leader>c", group = "AI" },
  { "<leader>e", group = "Sops" },
  { "<leader>f", group = "Find" },
  { "<leader>g", group = "Git" },
  { "<leader>ga", group = "Atlas" },
  { "<leader>l", group = "LSP" },
  { "<leader>o", group = "Obsidian" },
  { "<leader>p", group = "File managers" },
  { "<leader>q", group = "Trouble" },
  { "<leader>r", group = "Rest" },
  { "<leader>s", group = "Split" },
})
