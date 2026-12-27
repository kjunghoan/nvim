-- https://github.com/emrearmagan/atlas.nvim
local local_config = package.loaded["local-config"]
local gitlab_defaults = type(local_config) == "table" and local_config.gitlab or {}
local gitlab_host = vim.env.GITLAB_HOST or gitlab_defaults.host
local gitlab_ssh_alias = vim.env.GITLAB_SSH_ALIAS or gitlab_defaults.ssh_alias

if not gitlab_host then
  vim.notify(
    "No GitLab host configured. Set GITLAB_HOST or add gitlab.host to local-config.lua.",
    vim.log.levels.WARN
  )
  return
end

vim.pack.add({ gh("emrearmagan/atlas.nvim") })

local function read_glab_token(host)
  if vim.fn.executable("glab") == 0 then
    return nil
  end
  local result = vim
    .system({ "glab", "config", "get", "token", "--host", host }, { text = true })
    :wait(2000)
  local token = vim.trim(result.stdout or "")
  if result.code ~= 0 or token == "" then
    return nil
  end
  return token
end

require("atlas").setup({
  ui = { picker = "snacks" },
  providers = {
    github = {},
    gitlab = {
      base_url = "https://" .. gitlab_host,
      token = read_glab_token(gitlab_host),
    },
  },
  pulls = {
    git_transport = "ssh",
    diff = { open_cmd = "CodeDiff" },
  },
})

local atlas_url = require("atlas.providers.url")
local parse_url = atlas_url.parse
atlas_url.parse = function(value)
  local parsed, err = parse_url(value)
  if parsed and parsed.host == gitlab_ssh_alias then
    parsed.host = gitlab_host
  end
  return parsed, err
end

vim.keymap.set("n", "<leader>gam", "<cmd>Atlas pulls gitlab<cr>", { desc = "GitLab MRs" })
vim.keymap.set(
  "n",
  "<leader>gai",
  "<cmd>Atlas issues gitlab<cr>",
  { desc = "GitLab issues" }
)
vim.keymap.set("n", "<leader>gar", "<cmd>Atlas review<cr>", { desc = "Review PR/MR" })
vim.keymap.set("n", "<leader>gap", "<cmd>Atlas pipelines .<cr>", { desc = "Pipelines" })
