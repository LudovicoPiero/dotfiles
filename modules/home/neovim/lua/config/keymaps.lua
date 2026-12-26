local M = {}

function M.map(keys, action, desc, modes, buf)
	vim.keymap.set(modes or "n", keys, action, { desc = desc, buffer = buf, silent = true })
end

local map = M.map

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

return M
