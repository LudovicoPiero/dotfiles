{
  lib,
  pkgs,
  theme,
  themes,
  ...
}:
{
  programs.dconf.enable = true;

  hm = {
    home.packages = lib.unique (map (t: t.gtk.package) (builtins.attrValues themes));

    home.pointerCursor = theme.cursor // {
      enable = true;
      gtk.enable = true;
      hyprcursor.enable = true;
    };

    gtk = {
      enable = true;
      colorScheme = "dark";
      gtk2.theme = theme.basixTheme;
      theme = theme.gtk;
      gtk4.theme = theme.gtk;

      font = {
        name = "Inter";
        package = pkgs.inter;
      };

      iconTheme = theme.icons;
    };
  };
}
