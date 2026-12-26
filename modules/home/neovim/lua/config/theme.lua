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
