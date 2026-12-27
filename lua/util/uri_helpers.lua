return {
  ---@param repo string
  ---@return string
  gh = function(repo)
    return "https://github.com/" .. repo
  end,

  ---@param repo string
  ---@return string
  cb = function(repo)
    return "https://codeberg.org/" .. repo
  end,
}
