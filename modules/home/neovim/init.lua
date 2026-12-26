-- Adapted from https://github.com/nvim-lua/kickstart.nvim (see LICENSE.kickstart).
-- Edit default.nix to change the plugins, language tools or Tree-sitter parsers.
vim.loader.enable()

require("config.options")
require("config.keymaps")
require("config.autocmds")
require("config.theme")
require("config.plugins")
require("config.completion")
require("config.lsp")
