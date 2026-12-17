{ theme, ... }: {
  programs.nvf.settings.vim.theme = {
    enable = true;
    name = "catppuccin";
    style = theme.flavor;
    transparent = false;
  };
}
