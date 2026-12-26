-- Adapted from https://github.com/nvim-lua/kickstart.nvim (see LICENSE.kickstart).
-- Edit default.nix to change the plugins, language tools or Tree-sitter parsers.
vim.loader.enable()
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Editing and navigation
vim.o.number = true
vim.o.relativenumber = true
vim.o.mouse = "a"
vim.o.showmode = false
vim.o.breakindent = true
vim.o.undofile = true
vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.signcolumn = "yes"
vim.o.updatetime = 250
vim.o.timeoutlen = 300
vim.o.splitright = true
vim.o.splitbelow = true
vim.o.list = true
vim.opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }
vim.o.inccommand = "split"
vim.o.cursorline = true
vim.o.scrolloff = 10
vim.o.confirm = true
vim.o.expandtab = true
vim.o.shiftwidth = 2
vim.o.tabstop = 2
vim.o.laststatus = 3
vim.schedule(function()
	vim.o.clipboard = "unnamedplus"
end)

-- Most shortcuts use normal mode. Plugin-specific bindings can be buffer-local.
local function map(keys, action, desc, modes, buf)
	vim.keymap.set(modes or "n", keys, action, { desc = desc, buffer = buf, silent = true })
end

map("<Esc>", "<cmd>nohlsearch<CR>", "Clear search highlighting")
map("<leader>q", vim.diagnostic.setloclist, "List buffer diagnostics")
map("<Esc><Esc>", [[<C-\><C-n>]], "Exit terminal mode", "t")
map("<C-h>", "<C-w>h", "Focus left window")
map("<C-j>", "<C-w>j", "Focus lower window")
map("<C-k>", "<C-w>k", "Focus upper window")
map("<C-l>", "<C-w>l", "Focus right window")
map("<Tab>", "<cmd>bnext<CR>", "Next buffer")
map("<S-Tab>", "<cmd>bprevious<CR>", "Previous buffer")
map("<leader>m", "<cmd>make<CR>", "Run make")
map("<leader>l", "<cmd>cnext<CR>", "Next quickfix entry")
vim.keymap.set({ "n", "x", "o" }, ";", ":")
vim.keymap.set("n", "j", "v:count == 0 ? 'gj' : 'j'", { expr = true })
vim.keymap.set("n", "k", "v:count == 0 ? 'gk' : 'k'", { expr = true })

local group = vim.api.nvim_create_augroup("kickstart", { clear = true })
vim.api.nvim_create_autocmd("TextYankPost", {
	group = group,
	callback = function()
		vim.hl.on_yank()
	end,
})
vim.api.nvim_create_autocmd("BufWritePre", {
	group = group,
	callback = function(event)
		if vim.bo[event.buf].buftype == "" and not event.match:match("^%w+://") then
			vim.fn.mkdir(vim.fs.dirname(event.match), "p")
		end
	end,
})

vim.diagnostic.config({
	severity_sort = true,
	float = { border = "rounded", source = "if_many" },
	underline = { severity = { min = vim.diagnostic.severity.WARN } },
	virtual_text = true,
	jump = {
		on_jump = function(_, buf)
			vim.diagnostic.open_float({ bufnr = buf, scope = "cursor", focus = false })
		end,
	},
})

require("mini.icons").setup()
MiniIcons.mock_nvim_web_devicons()
_G.reload_theme = function()
	local config_home = vim.env.XDG_CONFIG_HOME or (vim.env.HOME .. "/.config")
	local live_theme = config_home .. "/themes/current/neovim.lua"
	if vim.uv.fs_stat(live_theme) then
		local ok = pcall(dofile, live_theme)
		if ok then
			return
		end
	end
	if vim.g.colorscheme then
		vim.cmd.colorscheme(vim.g.colorscheme)
	elseif vim.g.theme_base16 then
		require("mini.base16").setup({ palette = vim.g.theme_base16 })
	end
end
_G.reload_theme()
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

-- Completions and snippets
require("luasnip").setup({})
require("luasnip.loaders.from_vscode").lazy_load()
-- Start the desktop integrations only for interactive sessions.
vim.api.nvim_create_autocmd("UIEnter", {
	group = group,
	once = true,
	callback = function()
		require("copilot").setup({
			filetypes = { gitcommit = true },
			suggestion = { enabled = false },
			panel = { enabled = false },
		})
		-- Neocord uses Neovim's listening socket to identify this instance.
		if vim.v.servername ~= "" then
			require("neocord").setup({ enable_line_number = true, file_explorer_text = "Browsing %s" })
		end
	end,
})
-- Shared insert and command-line bindings from nvf's blink-cmp module.
local completion_keys = {
	preset = "none",
	["<C-Space>"] = { "show", "fallback" },
	["<C-e>"] = { "hide", "fallback" },
	["<C-d>"] = { "scroll_documentation_up", "fallback" },
	["<C-f>"] = { "scroll_documentation_down", "fallback" },
}

local function complete_after_text(cmp)
	local col = vim.api.nvim_win_get_cursor(0)[2]
	if col > 0 and vim.api.nvim_get_current_line():sub(col, col):match("%S") then
		return cmp.show()
	end
end

require("blink.cmp").setup({
	keymap = vim.tbl_extend("force", completion_keys, {
		["<Tab>"] = { "select_next", "snippet_forward", complete_after_text, "fallback" },
		["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
		["<CR>"] = { "accept", "fallback" },
	}),
	cmdline = {
		-- Leave Enter free to execute the command.
		keymap = vim.tbl_extend("force", completion_keys, {
			["<Tab>"] = { "select_next", "show", "fallback" },
			["<S-Tab>"] = { "select_prev", "fallback" },
		}),
	},
	appearance = { nerd_font_variant = "mono" },
	completion = {
		list = { selection = { auto_insert = false } },
		documentation = { auto_show = true, auto_show_delay_ms = 200 },
	},
	sources = {
		default = { "lsp", "path", "snippets", "buffer", "copilot" },
		providers = {
			copilot = { name = "Copilot", module = "blink-cmp-copilot", async = true },
		},
	},
	snippets = { preset = "luasnip" },
	signature = { enabled = true },
})

-- LSP mappings are local to buffers with a language server.
require("fidget").setup({})
local highlights = vim.api.nvim_create_augroup("kickstart-lsp-highlight", { clear = true })
vim.api.nvim_create_autocmd("LspAttach", {
	group = group,
	callback = function(event)
		local buf = event.buf
		local client = vim.lsp.get_client_by_id(event.data.client_id)
		if not client or client.name == "copilot" then
			return
		end

		local function bind(keys, action, desc, modes)
			map(keys, action, desc, modes, buf)
		end
		bind("grn", vim.lsp.buf.rename, "Rename symbol")
		bind("gra", vim.lsp.buf.code_action, "Code action", { "n", "x" })
		bind("grD", vim.lsp.buf.declaration, "Go to declaration")
		bind("grr", pick.lsp_references, "Find references")
		bind("gri", pick.lsp_implementations, "Go to implementation")
		bind("grd", pick.lsp_definitions, "Go to definition")
		bind("gd", pick.lsp_definitions, "Go to definition")
		bind("grt", pick.lsp_type_definitions, "Go to type definition")
		bind("gO", pick.lsp_document_symbols, "Document symbols")
		bind("gW", pick.lsp_dynamic_workspace_symbols, "Workspace symbols")

		if client:supports_method("textDocument/inlayHint", buf) then
			local filter = { bufnr = buf }
			bind("<leader>th", function()
				vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled(filter), filter)
			end, "Toggle inlay hints")
		end

		if client:supports_method("textDocument/documentHighlight", buf) then
			vim.api.nvim_clear_autocmds({ group = highlights, buffer = buf })
			vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
				group = highlights,
				buffer = buf,
				callback = vim.lsp.buf.document_highlight,
			})
			vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
				group = highlights,
				buffer = buf,
				callback = vim.lsp.buf.clear_references,
			})
		end
	end,
})
vim.api.nvim_create_autocmd("LspDetach", {
	group = group,
	callback = function(event)
		local clients = vim.lsp.get_clients({ bufnr = event.buf, method = "textDocument/documentHighlight" })
		for _, client in ipairs(clients) do
			if client.id ~= event.data.client_id then
				return
			end
		end
		vim.api.nvim_clear_autocmds({ group = highlights, buffer = event.buf })
		vim.lsp.util.buf_clear_references(event.buf)
	end,
})

-- Keep project-specific Lua settings when a repository provides them.
vim.lsp.config("lua_ls", {
	on_init = function(client)
		local root = client.root_dir
		if root and (vim.uv.fs_stat(root .. "/.luarc.json") or vim.uv.fs_stat(root .. "/.luarc.jsonc")) then
			return
		end
		client.config.settings.Lua = vim.tbl_deep_extend("force", client.config.settings.Lua, {
			runtime = { version = "LuaJIT", path = { "lua/?.lua", "lua/?/init.lua" } },
			workspace = { checkThirdParty = false, library = { vim.env.VIMRUNTIME } },
			format = { enable = false },
		})
	end,
})
vim.lsp.config("nib", {
	cmd = { "nib", "lsp" },
	filetypes = { "nix" },
	root_markers = { ".nib.toml", "flake.nix", ".git" },
})
vim.lsp.enable({ "lua_ls", "nib", "zls" })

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

-- Use the parsers and queries on the runtime path, including those bundled with Neovim.
vim.api.nvim_create_autocmd("FileType", {
	group = group,
	callback = function(event)
		local lang = vim.treesitter.language.get_lang(event.match)
		if not lang or not vim.treesitter.language.add(lang) then
			return
		end
		vim.treesitter.start(event.buf, lang)
		if vim.treesitter.query.get(lang, "indents") then
			vim.bo[event.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
		end
	end,
})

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
