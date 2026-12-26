local group = require("config.autocmds").group

require("luasnip").setup({})
require("luasnip.loaders.from_vscode").lazy_load()

-- Start desktop integrations only for interactive sessions.
vim.api.nvim_create_autocmd("UIEnter", {
	group = group,
	once = true,
	callback = function()
		require("copilot").setup({
			filetypes = { gitcommit = true },
			suggestion = { enabled = false },
			panel = { enabled = false },
		})
		if vim.v.servername ~= "" then
			require("neocord").setup({ enable_line_number = true, file_explorer_text = "Browsing %s" })
		end
	end,
})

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
