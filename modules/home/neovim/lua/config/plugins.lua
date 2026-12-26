local map = require("config.keymaps").map

require("guess-indent").setup({})
require("todo-comments").setup({ signs = false })
require("which-key").setup({
	delay = 0,
	spec = {
		{ "<leader>s", group = "Search", mode = { "n", "x" } },
		{ "<leader>t", group = "Toggle" },
		{ "<leader>h", group = "Git hunks", mode = { "n", "x" } },
		{ "<leader>g", group = "Git" },
		{ "<leader>x", group = "Diagnostics" },
		{ "gr", group = "LSP actions" },
	},
})

require("mini.ai").setup({ mappings = { around_next = "aa", inside_next = "ii" }, n_lines = 500 })
require("mini.surround").setup()
require("mini.splitjoin").setup()
require("mini.misc").setup_restore_cursor()

local statusline = require("mini.statusline")
statusline.setup({ use_icons = true })
statusline.section_location = function()
	return "%2l:%-2v"
end

-- Git changes. Keep Vim's built-in change navigation in diff windows.
local git = require("gitsigns")
git.setup({
	signs = {
		add = { text = "+" },
		change = { text = "~" },
		delete = { text = "_" },
		topdelete = { text = "‾" },
		changedelete = { text = "~" },
	},
	on_attach = function(buf)
		local function bind(keys, action, desc, modes)
			map(keys, action, desc, modes, buf)
		end
		local function jump(keys, direction)
			bind(keys, function()
				if vim.wo.diff then
					vim.cmd.normal({ keys, bang = true })
				else
					git.nav_hunk(direction)
				end
			end, "Jump to " .. direction .. " change")
		end
		jump("]c", "next")
		jump("[c", "prev")
		bind("]h", function()
			git.nav_hunk("next")
		end, "Next hunk")
		bind("[h", function()
			git.nav_hunk("prev")
		end, "Previous hunk")
		bind("<leader>hs", git.stage_hunk, "Stage hunk")
		bind("<leader>hr", git.reset_hunk, "Reset hunk")
		bind("<leader>hs", function()
			git.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
		end, "Stage selection", "x")
		bind("<leader>hr", function()
			git.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
		end, "Reset selection", "x")
		bind("<leader>hS", git.stage_buffer, "Stage buffer")
		bind("<leader>hR", git.reset_buffer, "Reset buffer")
		bind("<leader>hp", git.preview_hunk, "Preview hunk")
		bind("<leader>hi", git.preview_hunk_inline, "Preview hunk inline")
		bind("<leader>hb", function()
			git.blame_line({ full = true })
		end, "Blame line")
		bind("<leader>hd", git.diffthis, "Diff against index")
		bind("<leader>hD", function()
			git.diffthis("~")
		end, "Diff against previous commit")
		bind("<leader>hq", git.setqflist, "List changes in this file")
		bind("<leader>hQ", function()
			git.setqflist("all")
		end, "List repository changes")
		bind("<leader>tb", git.toggle_current_line_blame, "Toggle line blame")
		bind("<leader>tw", git.toggle_word_diff, "Toggle word diff")
		bind("ih", git.select_hunk, "Inside hunk", { "o", "x" })
	end,
})

-- Telescope handles searches and vim.ui.select, including LSP code actions.
local telescope = require("telescope")
local dropdown = require("telescope.themes").get_dropdown
telescope.setup({ extensions = { ["ui-select"] = { dropdown() } } })
telescope.load_extension("fzf")
telescope.load_extension("ui-select")

local pick = require("telescope.builtin")
map("<leader>sh", pick.help_tags, "Search help")
map("<leader>sk", pick.keymaps, "Search keymaps")
map("<leader>sf", pick.find_files, "Search files")
map("<leader>ss", pick.builtin, "Select Telescope picker")
map("<leader>sw", pick.grep_string, "Search word or selection", { "n", "x" })
map("<leader>sg", pick.live_grep, "Search by grep")
map("<leader>sd", pick.diagnostics, "Search diagnostics")
map("<leader>sr", pick.resume, "Resume search")
map("<leader>s.", pick.oldfiles, "Recent files")
map("<leader>sc", pick.commands, "Search commands")
map("<leader>sq", pick.quickfix, "Search quickfix")
map("<leader>gc", pick.git_commits, "Search Git commits")
map("<leader><leader>", pick.buffers, "Find buffers")
map("<leader>/", function()
	pick.current_buffer_fuzzy_find(dropdown({ winblend = 10, previewer = false }))
end, "Search current buffer")
map("<leader>s/", function()
	pick.live_grep({ grep_open_files = true, prompt_title = "Search open files" })
end, "Search open files")
map("<leader>sn", function()
	pick.find_files({ cwd = vim.g.neovim_config })
end, "Search Neovim configuration")

-- Keep formatting explicit. Space f also works on a visual selection.
local conform = require("conform")
conform.setup({
	default_format_opts = { lsp_format = "fallback" },
	formatters_by_ft = {
		lua = { "stylua" },
		nix = { "nixfmt" },
		zig = { "zigfmt" },
	},
})
map("<leader>f", function()
	conform.format({ async = true })
end, "Format", { "n", "x" })

-- Local tools
require("nvim-autopairs").setup({})
require("oil").setup({ view_options = { show_hidden = true }, columns = { "permissions", "mtime", "size", "icon" } })
require("toggleterm").setup({ open_mapping = [[<C-\>]] })
require("neogit").setup({ integrations = { diffview = true } })
require("trouble").setup({ focus = true })
map("<leader>e", "<cmd>Oil<CR>", "Browse files")
map("<leader>gl", "<cmd>Neogit<CR>", "Open Neogit")
map("<leader>xx", "<cmd>Trouble diagnostics toggle<CR>", "Workspace diagnostics")
map("<leader>xX", "<cmd>Trouble diagnostics toggle filter.buf=0<CR>", "Buffer diagnostics")
