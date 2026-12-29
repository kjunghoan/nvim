local last_dir

local function start_path(mode)
  local cwd = vim.fn.getcwd()
  if mode == "cwd" then
    return cwd
  elseif mode == "toggle" and last_dir and vim.fn.isdirectory(last_dir) == 1 then
    return last_dir
  elseif vim.bo.filetype == "oil" then
    return require("oil").get_current_dir() or cwd
  end

  local path = vim.api.nvim_buf_get_name(0)
  return vim.fn.filereadable(path) == 1 and path or cwd
end

local function read_result(path)
  if vim.fn.filereadable(path) == 0 then
    return {}
  end
  local lines = vim.fn.readfile(path)
  vim.fn.delete(path)
  return lines
end

local function popup(mode)
  local yazi = vim.fn.exepath("yazi")
  if yazi == "" then
    vim.notify("Yazi is missing from PATH", vim.log.levels.ERROR)
    return
  end

  local win = vim.api.nvim_get_current_win()
  local choices, cwd = vim.fn.tempname(), vim.fn.tempname()
  -- Run outside Neovim's terminal so Yazi can use Ghostty's graphics protocol.
  local cmd = {
    "tmux",
    "display-popup",
    "-E",
    "-w",
    "90%",
    "-h",
    "90%",
    "-d",
    vim.fn.getcwd(),
    yazi,
    "--chooser-file",
    choices,
    "--cwd-file",
    cwd,
    start_path(mode),
  }
  vim.system(
    cmd,
    { text = true },
    vim.schedule_wrap(function(result)
      local files = read_result(choices)
      local dir = read_result(cwd)[1]
      last_dir = dir or last_dir
      -- Yazi can exit nonzero when the chooser is dismissed with q.
      if dir and not files[1] then
        return
      end
      if result.code ~= 0 then
        local message = vim.trim(result.stderr or "")
        vim.notify(
          "Yazi popup failed: " .. (message ~= "" and message or "exit " .. result.code),
          vim.log.levels.ERROR
        )
        return
      end
      if not files[1] or not vim.api.nvim_win_is_valid(win) then
        return
      end

      -- Keep additional selections available through the buffer picker.
      for i = 2, #files do
        vim.bo[vim.fn.bufadd(files[i])].buflisted = true
      end
      vim.api.nvim_win_call(win, function()
        vim.cmd.edit(vim.fn.fnameescape(files[1]))
      end)
    end)
  )
end

if vim.env.TMUX and vim.fn.executable("tmux") == 1 then
  vim.api.nvim_create_user_command("Yazi", function(opts)
    popup(opts.args)
  end, {
    nargs = "?",
    complete = function()
      return { "cwd", "toggle" }
    end,
    desc = "Open Yazi in a tmux popup",
  })
else
  vim.pack.add({
    gh("nvim-lua/plenary.nvim"),
    gh("mikavilpas/yazi.nvim"),
  })
  require("yazi").setup({ open_for_directories = false })
end

vim.keymap.set("n", "<leader>py", "<cmd>Yazi<cr>", { desc = "Yazi at current file" })
vim.keymap.set(
  "n",
  "<leader>pY",
  "<cmd>Yazi cwd<cr>",
  { desc = "Yazi in working directory" }
)
vim.keymap.set("n", "<leader>pr", "<cmd>Yazi toggle<cr>", { desc = "Resume Yazi" })
