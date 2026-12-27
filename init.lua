vim.g.mapleader = " "
vim.g.maplocalleader = " "
pcall(require, "local-config")
local uri_helpers = require("util.uri_helpers")
_G.gh = uri_helpers.gh
_G.cb = uri_helpers.cb
require("config.options")
require("config.globalKeymaps")
require("config.autoCmds")
require("config.lemonade")
