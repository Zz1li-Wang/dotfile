require("core.options")
require("core.lazy")
require("core.keymaps")
require("core.autocmds")
require("core.commands")

local local_config = vim.fn.stdpath("config") .. "/local.lua"
if vim.uv.fs_stat(local_config) then dofile(local_config) end
