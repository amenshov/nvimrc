-- Leader must be set before any mappings (including plugin ones) are defined.
vim.g.mapleader = "\\"
vim.g.maplocalleader = "\\"

require("config.options")
require("config.commands")
require("config.keymaps")
require("config.lazy")
