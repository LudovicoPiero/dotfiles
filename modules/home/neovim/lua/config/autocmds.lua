local M = {}

local group = vim.api.nvim_create_augroup("kickstart", { clear = true })
M.group = group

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

return M
