local map = require("config.keymaps").map
local group = require("config.autocmds").group
local pick = require("telescope.builtin")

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
